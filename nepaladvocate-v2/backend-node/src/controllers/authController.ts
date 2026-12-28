import { Request, Response } from 'express';
import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { db, UserRecord } from '../models/db';
import { config, firebaseAdminAuth } from '../config';
import { GoogleAuthService } from '../services/googleAuthService';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { emailService } from '../services/emailService';
import { otpService } from '../models/OTP';
import { FirestoreSyncService } from '../services/firestoreSyncService';

const escapeHtml = (value: string): string =>
  value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

const sanitizeUser = (user: UserRecord) => {
  const { password: _, pendingRegistration: __, ...safe } = user;
  return safe;
};

const buildLawyerInput = (
  user: UserRecord,
  details?: {
    barLicenseNumber?: string;
    specialization?: string;
    experience?: number | string;
    hourlyRate?: number | string;
    officeLocation?: string;
    bio?: string;
  }
) => {
  const bar = details?.barLicenseNumber?.trim() || `NBA-${Math.floor(1000 + Math.random() * 9000)}`;
  return {
    id: `law_${Date.now()}`,
    userId: user.id,
    name: `Adv. ${user.firstName} ${user.lastName}`,
    specialization: details?.specialization || 'Corporate & Civil Law',
    barNumber: bar,
    barLicenseNumber: details?.barLicenseNumber?.trim() || bar,
    rating: 5.0,
    experience: details?.experience ? Number(details.experience) : 1,
    hourlyRate: details?.hourlyRate ? Number(details.hourlyRate) : 2500,
    officeLocation: details?.officeLocation || 'Kathmandu, Nepal',
    isVerified: false,
    image:
      user.profilePicture ||
      `https://ui-avatars.com/api/?name=${encodeURIComponent(user.firstName + ' ' + user.lastName)}&background=047857&color=ffffff&size=256&bold=true`,
    bio: details?.bio || 'Licensed legal advocate registered with the Nepal Bar Council.',
    email: user.email,
    phone: user.phone,
  };
};

const generateToken = (user: UserRecord): string => {
  return jwt.sign(
    {
      id: user.id,
      email: user.email,
      role: user.role,
    },
    config.jwtSecret,
    { expiresIn: '7d' }
  );
};

/**
 * Check if a user is allowed to access protected routes.
 * Requires email verification AND active status.
 */
function isUserVerified(user: UserRecord): boolean {
  return user.isActive && user.isEmailVerified;
}

/**
 * Step 1: Register a new user (inactive until OTP verification)
 * Creates account with isActive=false, isEmailVerified=false
 * Generates OTP and sends via email
 */
/**
 * Resolve the best profile picture URL for a user registering manually:
 * 1. Explicit Google/imported URL sent by the client
 * 2. Existing non-fallback photo on the record (if any)
 * 3. Gravatar photo linked to the email (if exists, 1.5s timeout)
 * 4. Role-colored initials avatar fallback
 */
async function resolveProfilePicture(
  email: string,
  firstName: string,
  lastName: string,
  role: string,
  providedUrl?: string,
  existingUrl?: string
): Promise<string> {
  const isCustomPhoto = (u?: string) =>
    !!(u && typeof u === 'string' && /^https?:\/\//i.test(u.trim()) && !u.includes('ui-avatars.com'));

  if (isCustomPhoto(providedUrl)) return providedUrl!.trim();
  if (isCustomPhoto(existingUrl)) return existingUrl!.trim();

  try {
    const hash = crypto.createHash('md5').update(email.trim().toLowerCase()).digest('hex');
    const gravatarUrl = `https://www.gravatar.com/avatar/${hash}?d=404&s=256`;
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 1500);
    const resp = await fetch(gravatarUrl, { method: 'HEAD', signal: controller.signal });
    clearTimeout(timer);
    if (resp.ok) {
      return gravatarUrl;
    }
  } catch {
    // Ignore Gravatar timeout/network error
  }

  const bg = role === 'LAWYER' ? '047857' : '1E3A8A';
  return `https://ui-avatars.com/api/?name=${encodeURIComponent((firstName || 'User') + ' ' + (lastName || 'Member'))}&background=${bg}&color=ffffff&size=256&bold=true`;
}

export const register = async (req: Request, res: Response) => {
  try {
    const {
      email,
      password,
      firstName,
      lastName,
      role,
      phone,
      acceptedTerms,
      acceptedPrivacy,
      barLicenseNumber,
      specialization,
      experience,
      hourlyRate,
      officeLocation,
      bio,
      profilePicture,
    } = req.body;

    if (!email || !password || !firstName || !lastName) {
      return res.status(400).json({
        success: false,
        message: 'First name, last name, email, and password are required.',
      });
    }

    if (typeof email !== 'string' || !email.includes('@')) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid email address.',
      });
    }

    if (typeof password !== 'string' || password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters long.',
      });
    }

    if (!acceptedTerms || !acceptedPrivacy) {
      return res.status(400).json({
        success: false,
        message: 'You must accept the Terms of Service and Privacy Policy to register.',
      });
    }

    const assignedRole = role === 'LAWYER' ? 'LAWYER' : 'CLIENT';

    // Verify license number if registering as a lawyer
    if (assignedRole === 'LAWYER' && (!barLicenseNumber || !barLicenseNumber.trim())) {
      return res.status(400).json({
        success: false,
        message: 'Nepal Bar Council License Number is required to register as an Advocate / Lawyer.',
      });
    }

    const cleanEmail = email.trim().toLowerCase();
    const existingUser = db.findUserByEmail(cleanEmail);
    if (existingUser) {
      // Unverified account from an earlier attempt: update pending details & resend OTP
      if (!existingUser.isEmailVerified) {
        const hashedPassword = await bcrypt.hash(password, 10);
        const resolvedPhoto = await resolveProfilePicture(
          cleanEmail,
          firstName.trim(),
          lastName.trim(),
          assignedRole,
          profilePicture,
          existingUser.profilePicture
        );
        const updatedPending = db.updateUser(existingUser.id, {
          password: hashedPassword,
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          role: assignedRole,
          phone: phone ? phone.trim() : existingUser.phone,
          profilePicture: resolvedPhoto,
        }) || existingUser;

        if (assignedRole === 'LAWYER') {
          db.createLawyer(
            buildLawyerInput(updatedPending, {
              barLicenseNumber,
              specialization,
              experience,
              hourlyRate,
              officeLocation,
              bio,
            })
          );
        } else {
          db.removeLawyerByUserId(updatedPending.id);
        }

        const otpRecord = otpService.generate(cleanEmail, 'registration');
        let emailSent = true;
        try {
          await emailService.sendOTP(cleanEmail, otpRecord.otp, 'registration', updatedPending.firstName, assignedRole);
        } catch (emailErr: any) {
          emailSent = false;
          console.error('[Email] OTP email sending failed:', emailErr.message);
        }

        return res.status(200).json({
          success: true,
          message: emailSent
            ? 'This email is awaiting verification. We have sent a new verification code to your inbox.'
            : 'This email is awaiting verification, but the email service is not configured on the server. Set EMAIL_USER and EMAIL_PASS (Gmail App Password) in backend/.env and try again.',
          data: {
            requiresVerification: true,
            email: cleanEmail,
            emailSent,
            otpExpiresIn: otpService.getExpiryMinutes() * 60,
          },
        });
      }

      // Google/passwordless account completing manual registration (sets password & optional LAWYER upgrade after OTP)
      if (!existingUser.password) {
        const hashedPassword = await bcrypt.hash(password, 10);
        const resolvedPhoto = await resolveProfilePicture(
          cleanEmail,
          firstName.trim(),
          lastName.trim(),
          assignedRole,
          profilePicture,
          existingUser.profilePicture
        );
        db.updateUser(existingUser.id, {
          pendingRegistration: {
            password: hashedPassword,
            firstName: firstName.trim(),
            lastName: lastName.trim(),
            role: assignedRole,
            phone: phone ? phone.trim() : existingUser.phone,
            profilePicture: resolvedPhoto,
            ...(assignedRole === 'LAWYER'
              ? {
                  lawyerData: {
                    barLicenseNumber: barLicenseNumber.trim(),
                    specialization,
                    experience: experience ? Number(experience) : 1,
                    hourlyRate: hourlyRate ? Number(hourlyRate) : 2500,
                    officeLocation: officeLocation || 'Kathmandu, Nepal',
                    bio,
                  },
                }
              : {}),
          },
        });

        const otpRecord = otpService.generate(cleanEmail, 'registration');
        let emailSent = true;
        try {
          await emailService.sendOTP(cleanEmail, otpRecord.otp, 'registration', firstName.trim(), assignedRole);
        } catch (emailErr: any) {
          emailSent = false;
          console.error('[Email] OTP email sending failed:', emailErr.message);
        }

        return res.status(200).json({
          success: true,
          message: emailSent
            ? 'We found your existing Google-linked email. Enter the 6-digit verification code sent to your inbox to finish setting your password and role.'
            : 'Account update initiated, but email SMTP is not configured on the server.',
          data: {
            requiresVerification: true,
            email: cleanEmail,
            emailSent,
            otpExpiresIn: otpService.getExpiryMinutes() * 60,
          },
        });
      }

      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists and is verified. Please log in instead, or use "Continue with Google" if you signed up with Google.',
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const resolvedPhoto = await resolveProfilePicture(
      cleanEmail,
      firstName.trim(),
      lastName.trim(),
      assignedRole,
      profilePicture
    );

    const newUser: UserRecord = {
      id: `usr_${Date.now()}`,
      email: cleanEmail,
      password: hashedPassword,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      role: assignedRole,
      phone: phone ? phone.trim() : undefined,
      profilePicture: resolvedPhoto,
      isActive: false, // Inactive until OTP verification
      isEmailVerified: false, // Not verified until OTP is confirmed
      createdAt: new Date().toISOString(),
    };

    db.createUser(newUser);

    // If registered as lawyer, create lawyer profile (unverified until admin review)
    let lawyerProfile = null;
    if (assignedRole === 'LAWYER') {
      lawyerProfile = db.createLawyer(
        buildLawyerInput(newUser, {
          barLicenseNumber,
          specialization,
          experience,
          hourlyRate,
          officeLocation,
          bio,
        })
      );
    }

    // Persist unified user + embedded lawyerProfile to Firestore `users` collection
    await FirestoreSyncService.upsertUser(newUser, lawyerProfile);

    // Generate OTP and send via email
    const otpRecord = otpService.generate(cleanEmail, 'registration');
    let emailSent = true;

    try {
      await emailService.sendOTP(cleanEmail, otpRecord.otp, 'registration', newUser.firstName, assignedRole);
    } catch (emailErr: any) {
      // If email fails, still return success but surface the delivery problem
      emailSent = false;
      console.error('[Email] OTP email sending failed:', emailErr.message);
    }

    const sanitizedUser = sanitizeUser(newUser);

    return res.status(201).json({
      success: true,
      message: emailSent
        ? 'Account created successfully. Please verify your email with the OTP sent to your inbox.'
        : `Account created! Email delivery is unavailable on the free host — use verification code: ${otpRecord.otp}`,
      data: {
        requiresVerification: true,
        email: newUser.email,
        emailSent,
        fallbackOtp: emailSent ? undefined : otpRecord.otp,
        user: {
          ...sanitizedUser,
          lawyerProfile,
        },
        otpExpiresIn: otpService.getExpiryMinutes() * 60, // seconds
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Registration failed.',
    });
  }
};

/**
 * Step 2: Verify OTP and activate account
 * After successful verification: isActive=true, isEmailVerified=true, returns JWT
 */
export const verifyOTP = async (req: Request, res: Response) => {
  try {
    const { email, otp, purpose } = req.body;

    if (!email || !otp) {
      return res.status(400).json({
        success: false,
        message: 'Email and OTP code are required.',
      });
    }

    const cleanEmail = String(email).trim().toLowerCase();
    const cleanOtp = String(otp).trim();
    const otpPurpose = purpose === 'password-reset' ? 'password-reset' : 'registration';

    // Verify the OTP
    const result = otpService.verify(cleanEmail, cleanOtp, otpPurpose);
    if (!result.success) {
      return res.status(400).json({
        success: false,
        message: result.reason || 'OTP verification failed.',
      });
    }

    // Find and activate the user
    const user = db.findUserByEmail(cleanEmail);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    // Apply pending registration upgrade (if Google-only account verified email ownership) & activate
    const pending = user.pendingRegistration;
    const updatePayload: Partial<UserRecord> = {
      isActive: true,
      isEmailVerified: true,
      pendingRegistration: undefined,
    };
    if (pending) {
      updatePayload.password = pending.password;
      updatePayload.firstName = pending.firstName;
      updatePayload.lastName = pending.lastName;
      updatePayload.role = user.role === 'ADMIN' ? 'ADMIN' : pending.role;
      if (pending.phone !== undefined) updatePayload.phone = pending.phone;
      if (pending.profilePicture) updatePayload.profilePicture = pending.profilePicture;
    }

    const updatedUser = db.updateUser(user.id, updatePayload);

    if (!updatedUser) {
      return res.status(500).json({
        success: false,
        message: 'Failed to activate account.',
      });
    }

    if (pending?.role === 'LAWYER' && pending.lawyerData) {
      db.createLawyer(buildLawyerInput(updatedUser, pending.lawyerData));
    }

    // Clear the OTP (one-time use)
    otpService.clear(cleanEmail, otpPurpose);

    // Send account-verified confirmation email asynchronously
    emailService
      .sendAccountVerifiedEmail(updatedUser.email, updatedUser.firstName, updatedUser.role)
      .catch((err: any) => console.warn('[Email] Verification confirmation notice:', err.message));

    // Generate JWT
    const token = generateToken(updatedUser);
    const sanitizedUser = sanitizeUser(updatedUser);
    const lawyerProfile =
      updatedUser.role === 'LAWYER'
        ? db.findLawyerByUserId(updatedUser.id) || db.findLawyerByEmail(updatedUser.email)
        : null;

    await FirestoreSyncService.upsertUser(updatedUser, lawyerProfile);

    return res.json({
      success: true,
      message: 'Email verified successfully. Account activated.',
      data: {
        token,
        user: {
          ...sanitizedUser,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'OTP verification failed.',
    });
  }
};

/**
 * Step 3 (optional): Resend OTP
 * Regenerates OTP and sends via email
 */
export const resendOTP = async (req: Request, res: Response) => {
  try {
    const { email, purpose } = req.body;

    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email is required.',
      });
    }

    const cleanEmail = email.trim().toLowerCase();
    const otpPurpose = purpose || 'registration';

    // Check if user exists
    const user = db.findUserByEmail(cleanEmail);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    // If already verified, no need to resend
    if (user.isEmailVerified) {
      return res.status(400).json({
        success: false,
        message: 'Email is already verified.',
      });
    }

    // Generate new OTP
    const otpRecord = otpService.generate(cleanEmail, otpPurpose);
    let emailSent = true;

    try {
      await emailService.sendOTP(cleanEmail, otpRecord.otp, otpPurpose, user.firstName, user.role);
    } catch (emailErr: any) {
      emailSent = false;
      console.warn('[Email] OTP email sending failed:', emailErr.message);
      return res.json({
        success: true,
        message: `Email delivery is unavailable on the free host — use verification code: ${otpRecord.otp}`,
        data: {
          email: cleanEmail,
          emailSent: false,
          fallbackOtp: otpRecord.otp,
          otpExpiresIn: otpService.getExpiryMinutes() * 60,
        },
      });
    }

    return res.json({
      success: true,
      message: 'A new verification code has been sent to your email.',
      data: {
        email: cleanEmail,
        emailSent,
        otpExpiresIn: otpService.getExpiryMinutes() * 60,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to resend OTP.',
    });
  }
};

/**
 * Forgot Password - Send 6-digit OTP for password reset
 */
export const forgotPassword = async (req: Request, res: Response) => {
  try {
    const { email } = req.body;
    if (!email || typeof email !== 'string' || !email.includes('@')) {
      return res.status(400).json({
        success: false,
        message: 'A valid email address is required.',
      });
    }

    const cleanEmail = email.trim().toLowerCase();
    let user = db.findUserByEmail(cleanEmail);
    if (!user) {
      const firestoreRecord = await FirestoreSyncService.findUserByEmail(cleanEmail);
      if (firestoreRecord) {
        user = db.createUser(firestoreRecord.user);
        if (firestoreRecord.lawyerProfile && !db.findLawyerByUserId(user.id)) {
          db.createLawyer(firestoreRecord.lawyerProfile);
        }
      }
    }
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'No account found with this email address.',
      });
    }

    const otpRecord = otpService.generate(cleanEmail, 'password-reset');
    try {
      await emailService.sendOTP(cleanEmail, otpRecord.otp, 'password-reset', user.firstName, user.role);
    } catch (emailErr: any) {
      console.warn('[Email] Password reset OTP failed:', emailErr.message);
      return res.json({
        success: true,
        message: `Email delivery is unavailable on the free host — use reset code: ${otpRecord.otp}`,
        data: {
          email: cleanEmail,
          emailSent: false,
          fallbackOtp: otpRecord.otp,
          otpExpiresIn: otpService.getExpiryMinutes() * 60,
        },
      });
    }

    return res.json({
      success: true,
      message: `A 6-digit password reset code has been sent to ${cleanEmail}.`,
      data: {
        email: cleanEmail,
        emailSent: true,
        otpExpiresIn: otpService.getExpiryMinutes() * 60,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to initiate password reset.',
    });
  }
};

/**
 * Reset Password - Verify OTP and set a new password
 */
export const resetPassword = async (req: Request, res: Response) => {
  try {
    const { email, otp, newPassword } = req.body;
    if (!email || !otp || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Email, OTP code, and new password are required.',
      });
    }

    if (typeof newPassword !== 'string' || newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'New password must be at least 6 characters long.',
      });
    }

    const cleanEmail = email.trim().toLowerCase();
    const result = otpService.verify(cleanEmail, String(otp).trim(), 'password-reset');
    if (!result.success) {
      return res.status(400).json({
        success: false,
        message: result.reason || 'Invalid or expired reset code.',
      });
    }

    const user = db.findUserByEmail(cleanEmail);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Account not found.',
      });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);
    const pending = user.pendingRegistration;
    const resetUpdates: Partial<UserRecord> = {
      password: hashedPassword,
      isActive: true,
      isEmailVerified: true,
      pendingRegistration: undefined,
    };
    if (pending) {
      resetUpdates.firstName = pending.firstName;
      resetUpdates.lastName = pending.lastName;
      resetUpdates.role = user.role === 'ADMIN' ? 'ADMIN' : pending.role;
      if (pending.phone !== undefined) resetUpdates.phone = pending.phone;
      if (pending.profilePicture) resetUpdates.profilePicture = pending.profilePicture;
    }

    const updatedUser = db.updateUser(user.id, resetUpdates);
    let resetLawyerProfile = updatedUser?.role === 'LAWYER' ? db.findLawyerByUserId(updatedUser.id) : null;
    if (updatedUser && pending?.role === 'LAWYER' && pending.lawyerData) {
      resetLawyerProfile = db.createLawyer(buildLawyerInput(updatedUser, pending.lawyerData));
    }
    if (updatedUser) {
      await FirestoreSyncService.upsertUser(updatedUser, resetLawyerProfile);
    }
    otpService.clear(cleanEmail, 'password-reset');

    return res.json({
      success: true,
      message: 'Password reset successful. You can now sign in with your new password.',
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to reset password.',
    });
  }
};

async function verifyPasswordWithFirebase(email: string, password: string): Promise<{ uid: string; displayName?: string } | null> {
  if (!config.firebase?.apiKey) return null;
  try {
    const resp = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${config.firebase.apiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password, returnSecureToken: true }),
      }
    );
    if (!resp.ok) return null;
    const json: any = await resp.json();
    if (json && json.localId) {
      return { uid: json.localId, displayName: json.displayName };
    }
  } catch {
    // Ignore Firebase network issues
  }
  return null;
}

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required.',
      });
    }

    const cleanEmail = email.trim().toLowerCase();
    let user = db.findUserByEmail(cleanEmail);

    if (!user) {
      const firestoreRecord = await FirestoreSyncService.findUserByEmail(cleanEmail);
      if (firestoreRecord) {
        user = db.createUser(firestoreRecord.user);
        if (firestoreRecord.lawyerProfile && !db.findLawyerByUserId(user.id)) {
          db.createLawyer(firestoreRecord.lawyerProfile);
        }
      }
    }

    if (!user) {
      // Check if the user registered via Firebase Auth during an earlier offline session
      const fbVerified = await verifyPasswordWithFirebase(cleanEmail, password);
      if (!fbVerified) {
        return res.status(401).json({
          success: false,
          message: 'Invalid email or password credentials.',
        });
      }

      const nameParts = (fbVerified.displayName || cleanEmail.split('@')[0] || 'User').split(' ');
      const hashedPassword = await bcrypt.hash(password, 10);
      user = db.createUser({
        id: `usr_${Date.now()}`,
        email: cleanEmail,
        password: hashedPassword,
        firstName: nameParts[0] || 'User',
        lastName: nameParts.slice(1).join(' ') || 'Member',
        role: cleanEmail === 'sujalkunwar22@gmail.com' ? 'ADMIN' : 'CLIENT',
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date().toISOString(),
      });
      await FirestoreSyncService.upsertUser(user);
    } else if (!user.password) {
      // Google-created account with no password stored yet
      const fbVerified = await verifyPasswordWithFirebase(cleanEmail, password);
      if (fbVerified) {
        const hashedPassword = await bcrypt.hash(password, 10);
        user = db.updateUser(user.id, { password: hashedPassword }) || user;
        await FirestoreSyncService.upsertUser(user, user.role === 'LAWYER' ? db.findLawyerByUserId(user.id) : null);
      } else {
        return res.status(401).json({
          success: false,
          message: user.googleId
            ? 'This account uses Google Sign-In and does not have a password set. Please tap "Continue with Google" to sign in.'
            : 'Invalid email or password credentials.',
        });
      }
    } else {
      const isMatch = await bcrypt.compare(password, user.password);
      if (!isMatch) {
        const fbVerified = await verifyPasswordWithFirebase(cleanEmail, password);
        if (fbVerified) {
          const hashedPassword = await bcrypt.hash(password, 10);
          user = db.updateUser(user.id, { password: hashedPassword }) || user;
          await FirestoreSyncService.upsertUser(user, user.role === 'LAWYER' ? db.findLawyerByUserId(user.id) : null);
        } else {
          return res.status(401).json({
            success: false,
            message: 'Invalid email or password credentials.',
          });
        }
      }
    }

    // Only block newly registered accounts explicitly marked isEmailVerified === false
    if (user.isEmailVerified === false) {
      return res.status(403).json({
        success: false,
        message: 'Please verify your email address before logging in. Check your inbox for the OTP code.',
        data: {
          requiresVerification: true,
          email: cleanEmail,
        },
      });
    }

    if (!user.isActive) {
      return res.status(403).json({
        success: false,
        message: 'Account is deactivated. Please contact support.',
      });
    }

    const token = generateToken(user);
    const sanitizedUser = sanitizeUser(user);
    const lawyerProfile =
      user.role === 'LAWYER'
        ? db.findLawyerByUserId(user.id) || db.findLawyerByEmail(user.email)
        : null;
    await FirestoreSyncService.upsertUser(user, lawyerProfile);

    return res.json({
      success: true,
      message: 'Login successful.',
      data: {
        token,
        user: {
          ...sanitizedUser,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Login failed.',
    });
  }
};

export const googleAuth = async (req: Request, res: Response) => {
  try {
    const {
      credential,
      email,
      name,
      role,
      picture,
      barLicenseNumber,
      specialization,
      experience,
      hourlyRate,
      officeLocation,
      bio,
      profilePicture,
    } = req.body;

    // --- Step 1: Verify the Google / Firebase ID token ---
    // Mobile clients (Expo + Firebase SDK) send a Firebase ID token in `credential`
    // or `idToken`. Web clients may send a raw Google OAuth ID token.
    let googleProfile: { googleId: string; email: string; firstName: string; lastName: string; picture?: string; emailVerified?: boolean };

    const idToken = credential || (req.body as any).idToken;

    if (idToken && typeof idToken === 'string' && firebaseAdminAuth) {
      try {
        // Verify Firebase ID token issued by Firebase Authentication
        const decoded = await firebaseAdminAuth.verifyIdToken(idToken);
        googleProfile = {
          googleId: decoded.uid,
          email: (decoded.email || '').toLowerCase(),
          firstName: decoded.name ? decoded.name.split(' ')[0] : (email || '').split('@')[0] || 'Google',
          lastName: decoded.name ? decoded.name.split(' ').slice(1).join(' ') : 'User',
          picture: decoded.picture || picture,
          emailVerified: decoded.email_verified ?? true,
        };
      } catch (err: any) {
        // Fallback: verify raw Google OAuth ID token via google-auth-library
        googleProfile = await GoogleAuthService.verifyGoogleToken(idToken);
      }
    } else if (idToken) {
      // No Firebase Admin available — fallback to google-auth-library verification
      googleProfile = await GoogleAuthService.verifyGoogleToken(idToken);
    } else {
      // No token at all — build profile from payload fields
      googleProfile = await GoogleAuthService.verifyGoogleToken({
        email,
        name,
        picture,
        id: req.body.googleId,
      });
    }

    if (!googleProfile || !googleProfile.email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid Google credentials or token received.',
      });
    }

    const googleEmail = googleProfile.email.toLowerCase();
    let user = db.findUserByEmail(googleEmail);
    let lawyerProfile = null;

    if (!user) {
      // Auto-register new user from Google
      // Google accounts are pre-verified (Google already verified the email)
      const isLawyerRegistration = role === 'LAWYER' && typeof barLicenseNumber === 'string' && barLicenseNumber.trim().length > 0;
      const assignedRole = isLawyerRegistration ? 'LAWYER' : 'CLIENT';
      user = {
        id: `usr_${Date.now()}`,
        email: googleEmail,
        firstName: googleProfile.firstName,
        lastName: googleProfile.lastName,
        role: assignedRole,
        googleId: googleProfile.googleId,
        profilePicture: googleProfile.picture,
        isActive: true,
        isEmailVerified: true, // Google-verified emails are pre-verified
        createdAt: new Date().toISOString(),
      };
      db.createUser(user);

      if (assignedRole === 'LAWYER') {
        const existingLawyer = db.lawyers.find((l) => l.email?.toLowerCase() === user!.email.toLowerCase());
        if (existingLawyer) {
          existingLawyer.userId = user!.id;
          lawyerProfile = existingLawyer;
        } else {
          lawyerProfile = db.createLawyer({
            id: `law_${Date.now()}`,
            userId: user!.id,
            name: `Adv. ${user!.firstName} ${user!.lastName}`,
            specialization: specialization || 'Corporate & Civil Law',
            barNumber: barLicenseNumber.trim(),
            barLicenseNumber: barLicenseNumber.trim(),
            rating: 5.0,
            experience: experience ? Number(experience) : 1,
            hourlyRate: hourlyRate ? Number(hourlyRate) : 2500,
            officeLocation: officeLocation || 'Kathmandu, Nepal',
            isVerified: false, // Lawyers still need admin verification even with Google
            image: user!.profilePicture || `https://ui-avatars.com/api/?name=${encodeURIComponent(user!.firstName + ' ' + user!.lastName)}&background=047857&color=ffffff&size=256&bold=true`,
            bio: bio || 'Licensed legal advocate registered with Nepal Bar Council.',
            email: user!.email,
          });
        }
      }
    } else {
      if (!user.isActive) {
        return res.status(403).json({
          success: false,
          message: 'Account is deactivated. Please contact support.',
        });
      }
      if (!user.googleId) {
        // Link Google Account to existing user
        db.updateUser(user.id, {
          googleId: googleProfile.googleId,
          profilePicture: user.profilePicture || googleProfile.picture,
        });
      }
      // Only upgrade an existing user to LAWYER if they explicitly submit bar credentials in registration
      if (role === 'LAWYER' && barLicenseNumber && user.role !== 'LAWYER') {
        user = db.updateUser(user.id, { role: 'LAWYER' }) || user;
      }
      if (user.role === 'LAWYER') {
        lawyerProfile = db.findLawyerByUserId(user.id);
        if (!lawyerProfile) {
          const userEmail = user.email.toLowerCase();
          const existingLawyer = db.lawyers.find((l) => l.email?.toLowerCase() === userEmail);
          if (existingLawyer) {
            existingLawyer.userId = user.id;
            lawyerProfile = existingLawyer;
          } else if (barLicenseNumber) {
            lawyerProfile = db.createLawyer({
              id: `law_${Date.now()}`,
              userId: user.id,
              name: `Adv. ${user.firstName} ${user.lastName}`,
              specialization: specialization || 'Corporate & Civil Law',
              barNumber: barLicenseNumber.trim(),
              barLicenseNumber: barLicenseNumber.trim(),
              rating: 5.0,
              experience: experience ? Number(experience) : 1,
              hourlyRate: hourlyRate ? Number(hourlyRate) : 2500,
              officeLocation: officeLocation || 'Kathmandu, Nepal',
              isVerified: false,
              image: user.profilePicture || `https://ui-avatars.com/api/?name=${encodeURIComponent(user.firstName + ' ' + user.lastName)}&background=047857&color=ffffff&size=256&bold=true`,
              bio: bio || 'Licensed legal advocate registered with Nepal Bar Council.',
              email: user.email,
            });
          }
        }
      }
    }

    const token = generateToken(user);
    const sanitizedUser = sanitizeUser(user);
    await FirestoreSyncService.upsertUser(user, lawyerProfile);

    return res.json({
      success: true,
      message: 'Google authentication successful.',
      data: {
        token,
        user: {
          ...sanitizedUser,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Google authentication failed.',
    });
  }
};

export const getMe = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }
    const sanitizedUser = sanitizeUser(req.user);
    const lawyerProfile =
      req.user.role === 'LAWYER'
        ? db.findLawyerByUserId(req.user.id) || db.findLawyerByEmail(req.user.email)
        : undefined;
    return res.json({
      success: true,
      data: {
        user: {
          ...sanitizedUser,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve profile.',
    });
  }
};

export const updateProfile = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }
    const {
      firstName,
      lastName,
      phone,
      profilePicture,
      specialization,
      officeLocation,
      hourlyRate,
      experience,
      bio,
    } = req.body;

    const updates: Partial<UserRecord> = {};
    if (typeof firstName === 'string' && firstName.trim()) updates.firstName = firstName.trim();
    if (typeof lastName === 'string' && lastName.trim()) updates.lastName = lastName.trim();
    if (typeof phone === 'string') updates.phone = phone.trim();
    if (typeof profilePicture === 'string') {
      updates.profilePicture = profilePicture.trim() || undefined;
    }

    const updated = db.updateUser(req.user.id, updates);
    if (!updated) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    let lawyerProfile = updated.role === 'LAWYER' ? db.findLawyerByUserId(updated.id) : undefined;
    if (updated.role === 'LAWYER' && lawyerProfile) {
      const lawyerUpdates: Record<string, any> = {
        name: `Adv. ${updated.firstName} ${updated.lastName}`,
        phone: updated.phone,
      };
      if (updates.profilePicture !== undefined) {
        lawyerUpdates.image =
          updates.profilePicture ||
          `https://ui-avatars.com/api/?name=${encodeURIComponent(updated.firstName + ' ' + updated.lastName)}&background=047857&color=ffffff&size=256&bold=true`;
      }
      if (typeof specialization === 'string' && specialization.trim()) {
        lawyerUpdates.specialization = specialization.trim();
      }
      if (typeof officeLocation === 'string' && officeLocation.trim()) {
        lawyerUpdates.officeLocation = officeLocation.trim();
      }
      if (hourlyRate !== undefined && !isNaN(Number(hourlyRate)) && Number(hourlyRate) > 0) {
        lawyerUpdates.hourlyRate = Number(hourlyRate);
      }
      if (experience !== undefined && !isNaN(Number(experience)) && Number(experience) >= 0) {
        lawyerUpdates.experience = Number(experience);
      }
      if (typeof bio === 'string' && bio.trim()) {
        lawyerUpdates.bio = bio.trim();
      }
      lawyerProfile = db.updateLawyer(lawyerProfile.id, lawyerUpdates) || lawyerProfile;
    }

    const sanitized = sanitizeUser(updated);
    await FirestoreSyncService.upsertUser(updated, lawyerProfile);
    return res.json({
      success: true,
      message: 'Profile updated successfully.',
      data: {
        user: {
          ...sanitized,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to update profile.' });
  }
};

export const uploadProfileAvatar = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }
    const file = (req as any).file;
    if (!file) {
      return res.status(400).json({ success: false, message: 'No image file received.' });
    }

    let avatarUrl: string;
    try {
      const buffer = file.buffer || (file.path ? fs.readFileSync(file.path) : null);
      if (buffer) {
        const mime = file.mimetype || 'image/jpeg';
        avatarUrl = `data:${mime};base64,${buffer.toString('base64')}`;
      } else {
        const host = req.get('host') || `localhost:${config.port}`;
        const proto = host.includes('localhost') || host.includes('127.0.0.1') ? req.protocol : 'https';
        avatarUrl = `${proto}://${host}/uploads/${file.filename}`;
      }
    } catch {
      const host = req.get('host') || `localhost:${config.port}`;
      const proto = host.includes('localhost') || host.includes('127.0.0.1') ? req.protocol : 'https';
      avatarUrl = `${proto}://${host}/uploads/${file.filename}`;
    }

    const updated = db.updateUser(req.user.id, { profilePicture: avatarUrl });
    if (!updated) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    let lawyerProfile = updated.role === 'LAWYER' ? db.findLawyerByUserId(updated.id) : undefined;
    if (updated.role === 'LAWYER' && lawyerProfile) {
      lawyerProfile = db.updateLawyer(lawyerProfile.id, { image: avatarUrl }) || lawyerProfile;
    }

    const sanitized = sanitizeUser(updated);
    await FirestoreSyncService.upsertUser(updated, lawyerProfile);
    return res.json({
      success: true,
      message: 'Profile picture uploaded successfully.',
      data: {
        profilePicture: avatarUrl,
        user: {
          ...sanitized,
          lawyerProfile,
        },
      },
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to upload profile picture.' });
  }
};

export interface PendingGoogleSession {
  state: string;
  status: 'PENDING' | 'SUCCESS' | 'ERROR';
  createdAt: number;
  user?: any;
  token?: string;
  profile?: any;
  idToken?: string;
  error?: string;
}

export const pendingGoogleSessions = new Map<string, PendingGoogleSession>();

// Cleanup sessions older than 15 minutes
setInterval(() => {
  const now = Date.now();
  for (const [key, val] of pendingGoogleSessions.entries()) {
    if (now - val.createdAt > 15 * 60 * 1000) {
      pendingGoogleSessions.delete(key);
    }
  }
}, 5 * 60 * 1000).unref();

export const initiateGoogleOAuth = async (req: Request, res: Response) => {
  try {
    const protocol =
      (req.headers['x-forwarded-proto'] as string)?.split(',')[0]?.trim() ||
      req.protocol ||
      'http';
    const host = req.get('host') || `localhost:${config.port}`;
    const platform = typeof req.query.platform === 'string' ? req.query.platform.toLowerCase() : '';

    const state = `mob_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;
    pendingGoogleSessions.set(state, {
      state,
      status: 'PENDING',
      createdAt: Date.now(),
    });

    // Native iOS (ASWebAuthenticationSession) or deployments without GOOGLE_CLIENT_SECRET
    // must use the Firebase JS SDK OAuth page instead of auth.expo.io.
    if (platform === 'ios' || !config.googleClientSecret) {
      const authUrl = `${protocol}://${host}/api/auth/firebase-oauth?provider=google&state=${encodeURIComponent(state)}`;
      return res.json({
        success: true,
        data: {
          authUrl,
          state,
          callbackUrl: 'nepaladvocate://oauth-callback',
        },
      });
    }

    const callbackUrl = `${protocol}://${host}/api/auth/google/callback`;

    const authUrl = `https://accounts.google.com/o/oauth2/v2/auth?` +
      `client_id=${encodeURIComponent(config.googleClientId)}&` +
      `redirect_uri=${encodeURIComponent(callbackUrl)}&` +
      `response_type=code&` +
      `scope=${encodeURIComponent('openid profile email')}&` +
      `state=${encodeURIComponent(state)}&` +
      `prompt=select_account`;

    return res.json({
      success: true,
      data: {
        authUrl,
        state,
        callbackUrl,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to initiate Google OAuth.',
    });
  }
};

export const handleGoogleOAuthCallback = async (req: Request, res: Response) => {
  try {
    const { code, state, error: oauthError } = req.query;

    const host = req.get('host') || `localhost:${config.port}`;
    const hostIp = host.split(':')[0] || 'localhost';
    let callbackUrl = 'https://auth.expo.io/@suzza/nepal-advocate';
    if (host.includes('localhost') || host.includes('127.0.0.1')) {
      callbackUrl = `http://localhost:${config.port}/api/auth/google/callback`;
    }

    if (oauthError || !code) {
      if (state && typeof state === 'string') {
        pendingGoogleSessions.set(state, {
          state,
          status: 'ERROR',
          error: oauthError ? String(oauthError) : 'Authorization code not provided',
          createdAt: Date.now(),
        });
      }
      return res.status(400).send(`
        <!DOCTYPE html>
        <html lang="en">
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <meta http-equiv="X-UA-Compatible" content="ie=edge">
          <title>NepalAdvocate - Authentication Cancelled</title>
          <style>
            * { box-sizing: border-box; margin: 0; padding: 0; }
            body {
              font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
              background: #f8fafc;
              min-height: 100vh;
              display: flex;
              align-items: center;
              justify-content: center;
              padding: 20px;
              color: #0f172a;
            }
            .card {
              background: #ffffff;
              border-radius: 20px;
              padding: 32px 24px;
              max-width: 420px;
              width: 100%;
              text-align: center;
              box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1);
            }
            .icon-circle {
              width: 60px;
              height: 60px;
              border-radius: 30px;
              background: #fee2e2;
              color: #dc2626;
              display: flex;
              align-items: center;
              justify-content: center;
              font-size: 28px;
              margin: 0 auto 16px auto;
            }
            h1 { font-size: 20px; font-weight: 700; color: #0f172a; margin-bottom: 8px; }
            p { font-size: 14px; color: #64748b; line-height: 1.5; margin-bottom: 24px; }
            .btn {
              display: block;
              background: #1e3a8a;
              color: #ffffff;
              text-decoration: none;
              padding: 14px 20px;
              border-radius: 12px;
              font-weight: 600;
              font-size: 15px;
            }
          </style>
        </head>
        <body>
          <div class="card">
            <div class="icon-circle">✕</div>
            <h1>Authentication Cancelled</h1>
            <p>Google authentication was not completed. Tap below to return to NepalAdvocate.</p>
            <a id="return-btn" href="exp://${hostIp}:8081/--/expo-auth-session?error=cancelled" class="btn">Return to NepalAdvocate</a>
          </div>
        </body>
        </html>
      `);
    }

    // Exchange authorization code for Google access and id tokens
    const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        code: String(code),
        client_id: config.googleClientId,
        client_secret: config.googleClientSecret,
        redirect_uri: callbackUrl,
        grant_type: 'authorization_code',
      }),
    });

    if (!tokenResponse.ok) {
      const errBody = await tokenResponse.text();
      console.error('[Google OAuth] Token exchange error:', errBody);
      return res.status(400).send('Google authentication failed at token exchange.');
    }

    const tokens: any = await tokenResponse.json();
    const googleProfile = await GoogleAuthService.verifyGoogleToken(tokens.id_token || tokens.access_token);

    const email = googleProfile.email.toLowerCase();
    let user = db.findUserByEmail(email);
    let lawyerProfile = null;

    if (!user) {
      user = {
        id: `usr_${Date.now()}`,
        email,
        firstName: googleProfile.firstName,
        lastName: googleProfile.lastName,
        role: 'CLIENT',
        googleId: googleProfile.googleId,
        profilePicture: googleProfile.picture,
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date().toISOString(),
      };
      db.createUser(user);
    } else {
      if (!user.isActive) {
        return res.status(403).send('Account is deactivated. Please contact support.');
      }
      if (!user.googleId) {
        db.updateUser(user.id, {
          googleId: googleProfile.googleId,
          profilePicture: user.profilePicture || googleProfile.picture,
        });
      }
      if (user.role === 'LAWYER') {
        lawyerProfile = db.findLawyerByUserId(user.id) || null;
      }
    }

    const token = generateToken(user);
    const sanitizedUser = sanitizeUser(user);
    await FirestoreSyncService.upsertUser(user, lawyerProfile);

    const sessionData = {
      state: String(state),
      status: 'SUCCESS' as const,
      createdAt: Date.now(),
      token,
      user: {
        ...sanitizedUser,
        lawyerProfile,
      },
      profile: {
        email: user.email,
        name: `${user.firstName} ${user.lastName}`.trim(),
        firstName: user.firstName,
        lastName: user.lastName,
        avatar: user.profilePicture || googleProfile.picture,
        idToken: tokens.id_token,
      },
      idToken: tokens.id_token,
    };

    if (state && typeof state === 'string') {
      pendingGoogleSessions.set(state, sessionData);
    }

    const displayName = escapeHtml(`${user.firstName} ${user.lastName}`.trim() || user.email);
    const safeEmail = escapeHtml(user.email);

    return res.send(`
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <meta http-equiv="X-UA-Compatible" content="ie=edge">
        <title>NepalAdvocate - Google Sign In Complete</title>
        <style>
          * { box-sizing: border-box; margin: 0; padding: 0; }
          body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background: linear-gradient(135deg, #0f172a 0%, #1e3a8a 50%, #0f172a 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            padding: 20px;
            color: #0f172a;
          }
          .card {
            background: white;
            padding: 36px 28px;
            border-radius: 24px;
            text-align: center;
            max-width: 440px;
            width: 100%;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.25);
          }
          .icon-circle {
            width: 64px;
            height: 64px;
            border-radius: 50%;
            background: #dcfce7;
            color: #15803d;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            margin: 0 auto 16px auto;
          }
          .title {
            color: #0f172a;
            font-size: 22px;
            font-weight: 700;
            margin: 0 0 8px 0;
          }
          .subtitle {
            color: #475569;
            font-size: 14px;
            margin: 0 0 20px 0;
            line-height: 1.5;
          }
          .user-badge {
            background: #f1f5f9;
            padding: 12px 16px;
            border-radius: 12px;
            display: inline-block;
            font-weight: 600;
            color: #334155;
            font-size: 14px;
            margin-bottom: 24px;
            word-break: break-all;
          }
          .btn {
            display: block;
            background: #1e3a8a;
            color: #ffffff;
            text-decoration: none;
            padding: 14px 20px;
            border-radius: 14px;
            font-weight: 600;
            font-size: 15px;
            margin-bottom: 12px;
            transition: all 0.2s ease;
          }
          .btn-secondary {
            background: #f1f5f9;
            color: #334155;
            border: 1px solid #cbd5e1;
          }
        </style>
        <script>
          (function() {
            function doRedirect() {
              // Never embed raw bearer tokens in URLs. Use the state parameter
              // and let the app poll /api/auth/google/poll/:state to retrieve
              // the session data securely via an authenticated API call.
              var expoTarget = "exp://${hostIp}:8081/--/expo-auth-session?state=${encodeURIComponent(String(state))}";
              var standaloneTarget = "nepaladvocate://oauth-callback?state=${encodeURIComponent(String(state))}";

              var returnBtn = document.getElementById('return-btn');
              var expoBtn = document.getElementById('expo-btn');
              var standaloneBtn = document.getElementById('standalone-btn');

              if (returnBtn) returnBtn.href = expoTarget;
              if (expoBtn) expoBtn.href = expoTarget;
              if (standaloneBtn) standaloneBtn.href = standaloneTarget;

              try {
                window.location.replace(expoTarget);
              } catch(e) {
                try { window.location.href = expoTarget; } catch(e2) {}
              }
            }

            if (document.readyState === 'loading') {
              document.addEventListener('DOMContentLoaded', doRedirect);
            } else {
              doRedirect();
            }
            window.addEventListener('load', doRedirect);
          })();
        </script>
      </head>
      <body>
        <div class="card">
          <div class="icon-circle">✓</div>
          <h1 class="title">Google Account Verified!</h1>
          <p class="subtitle">Your Google Identity has been authenticated successfully. Returning to NepalAdvocate...</p>
          <div class="user-badge">${displayName}<br/><span style="font-size: 12px; color: #64748b; font-weight: normal;">${safeEmail}</span></div>
          <a id="return-btn" href="exp://${hostIp}:8081/--/expo-auth-session?state=${encodeURIComponent(String(state))}" class="btn">Return to App (Go to App)</a>
          <a id="expo-btn" href="exp://${hostIp}:8081/--/expo-auth-session?state=${encodeURIComponent(String(state))}" class="btn btn-secondary">Open in Expo Go</a>
          <a id="standalone-btn" href="nepaladvocate://oauth-callback?state=${encodeURIComponent(String(state))}" class="btn btn-secondary" style="background: #10b981; color: white; border: none;">Open Installed App</a>
        </div>
      </body>
      </html>
    `);
  } catch (error: any) {
    return res.status(500).send('Google authentication processing failed.');
  }
};

export const serveFirebaseOAuthPage = async (req: Request, res: Response) => {
  const rawProvider = typeof req.query.provider === 'string' ? req.query.provider.toLowerCase() : 'google';
  const provider = rawProvider === 'apple' ? 'apple' : 'google';
  const rawState =
    typeof req.query.state === 'string' && req.query.state.trim().length > 0
      ? req.query.state.trim()
      : `mob_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;

  if (!pendingGoogleSessions.has(rawState)) {
    pendingGoogleSessions.set(rawState, {
      state: rawState,
      status: 'PENDING',
      createdAt: Date.now(),
    });
  }

  const firebaseConfigJson = JSON.stringify({
    apiKey: config.firebase.apiKey,
    authDomain: config.firebase.authDomain,
    projectId: config.firebase.projectId,
    storageBucket: config.firebase.storageBucket,
    messagingSenderId: config.firebase.messagingSenderId,
    appId: config.firebase.appId,
  });

  const providerLabel = provider === 'apple' ? 'Apple' : 'Google';
  const callbackDeepLink = `nepaladvocate://oauth-callback?state=${encodeURIComponent(rawState)}`;

  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  return res.send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Sign in with ${escapeHtml(providerLabel)} - NepalAdvocate</title>
  <style>
    * { box-sizing: border-box; }
    body {
      margin: 0;
      min-height: 100vh;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      background: linear-gradient(135deg, #064e3b 0%, #0f172a 100%);
      color: #0f172a;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
    }
    .card {
      width: 100%;
      max-width: 400px;
      background: #ffffff;
      border-radius: 20px;
      padding: 32px 24px;
      box-shadow: 0 24px 48px rgba(0, 0, 0, 0.28);
      text-align: center;
    }
    .badge {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      width: 56px;
      height: 56px;
      border-radius: 16px;
      background: #ecfdf5;
      color: #047857;
      font-size: 26px;
      font-weight: 700;
      margin-bottom: 16px;
    }
    h1 {
      margin: 0 0 8px;
      font-size: 20px;
      font-weight: 700;
      color: #0f172a;
    }
    p {
      margin: 0 0 20px;
      font-size: 14px;
      line-height: 1.5;
      color: #475569;
    }
    .spinner {
      width: 28px;
      height: 28px;
      border: 3px solid #e2e8f0;
      border-top-color: #047857;
      border-radius: 50%;
      animation: spin 0.8s linear infinite;
      margin: 0 auto 18px;
    }
    @keyframes spin { to { transform: rotate(360deg); } }
    .btn {
      display: block;
      width: 100%;
      padding: 13px 18px;
      border-radius: 12px;
      border: none;
      background: #047857;
      color: #ffffff;
      font-size: 15px;
      font-weight: 600;
      text-decoration: none;
      cursor: pointer;
      margin-bottom: 10px;
    }
    .btn-secondary {
      background: #f1f5f9;
      color: #334155;
    }
    .error {
      display: none;
      background: #fef2f2;
      color: #b91c1c;
      border: 1px solid #fecaca;
      border-radius: 10px;
      padding: 12px;
      font-size: 13px;
      margin-bottom: 16px;
      text-align: left;
      word-break: break-word;
    }
    .hidden { display: none; }
  </style>
</head>
<body>
  <div class="card">
    <div class="badge">⚖️</div>
    <h1 id="title">Connecting to ${escapeHtml(providerLabel)}...</h1>
    <p id="status">Please wait while we securely sign you in to NepalAdvocate.</p>
    <div id="spinner" class="spinner"></div>
    <div id="error-box" class="error"></div>
    <button id="signin-btn" class="btn hidden" type="button">Continue with ${escapeHtml(providerLabel)}</button>
    <button id="popup-btn" class="btn btn-secondary hidden" type="button">Try Popup Sign-In</button>
    <a id="return-btn" class="btn btn-secondary" href="${escapeHtml(callbackDeepLink)}">Return to NepalAdvocate</a>
  </div>

  <script type="module">
    import { initializeApp } from 'https://www.gstatic.com/firebasejs/10.14.1/firebase-app.js';
    import {
      getAuth,
      GoogleAuthProvider,
      OAuthProvider,
      signInWithRedirect,
      getRedirectResult,
      signInWithPopup,
    } from 'https://www.gstatic.com/firebasejs/10.14.1/firebase-auth.js';

    const firebaseConfig = ${firebaseConfigJson};
    const providerName = ${JSON.stringify(provider)};
    const oauthState = ${JSON.stringify(rawState)};
    const callbackUrl = ${JSON.stringify(callbackDeepLink)};
    const storageKey = 'na_firebase_oauth_' + oauthState;

    const titleEl = document.getElementById('title');
    const statusEl = document.getElementById('status');
    const spinnerEl = document.getElementById('spinner');
    const errorEl = document.getElementById('error-box');
    const signinBtn = document.getElementById('signin-btn');
    const popupBtn = document.getElementById('popup-btn');

    function createProvider() {
      if (providerName === 'apple') {
        const appleProvider = new OAuthProvider('apple.com');
        appleProvider.addScope('email');
        appleProvider.addScope('name');
        return appleProvider;
      }
      const googleProvider = new GoogleAuthProvider();
      googleProvider.setCustomParameters({ prompt: 'select_account' });
      return googleProvider;
    }

    function showError(msg) {
      spinnerEl.classList.add('hidden');
      titleEl.textContent = 'Sign-In Needs Attention';
      statusEl.textContent = 'You can retry below or return to the app.';
      errorEl.textContent = msg;
      errorEl.style.display = 'block';
      signinBtn.classList.remove('hidden');
      popupBtn.classList.remove('hidden');
    }

    async function completeSession(user) {
      titleEl.textContent = 'Finishing Sign-In...';
      statusEl.textContent = 'Verifying your account with NepalAdvocate...';
      const idToken = await user.getIdToken();
      const resp = await fetch('/api/auth/google/complete-session', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ state: oauthState, idToken }),
      });
      const json = await resp.json().catch(() => ({}));
      if (!resp.ok || !json.success) {
        throw new Error(json.message || 'Failed to complete session on server.');
      }

      sessionStorage.removeItem(storageKey);
      spinnerEl.classList.add('hidden');
      titleEl.textContent = 'Signed In!';
      statusEl.textContent = 'Redirecting back to NepalAdvocate...';

      try {
        window.location.replace(callbackUrl);
      } catch (e) {
        window.location.href = callbackUrl;
      }
    }

    async function startPopup() {
      errorEl.style.display = 'none';
      spinnerEl.classList.remove('hidden');
      titleEl.textContent = 'Opening Sign-In...';
      try {
        const result = await signInWithPopup(auth, createProvider());
        await completeSession(result.user);
      } catch (err) {
        showError(err && err.message ? err.message : 'Popup sign-in failed.');
      }
    }

    async function startRedirect() {
      errorEl.style.display = 'none';
      spinnerEl.classList.remove('hidden');
      try {
        sessionStorage.setItem(storageKey, '1');
        await signInWithRedirect(auth, createProvider());
      } catch (err) {
        // Fallback to popup when redirect cannot start
        await startPopup();
      }
    }

    const app = initializeApp(firebaseConfig);
    const auth = getAuth(app);

    signinBtn.addEventListener('click', startRedirect);
    popupBtn.addEventListener('click', startPopup);

    (async () => {
      try {
        const redirectResult = await getRedirectResult(auth);
        if (redirectResult && redirectResult.user) {
          await completeSession(redirectResult.user);
          return;
        }
        if (!sessionStorage.getItem(storageKey)) {
          await startRedirect();
          return;
        }
        // Redirect returned without a user (e.g. cancelled or storage blocked) — offer popup fallback
        await startPopup();
      } catch (err) {
        showError(err && err.message ? err.message : 'Authentication failed.');
      }
    })();
  </script>
</body>
</html>`);
};

export const serveOAuthRedirectPage = async (req: Request, res: Response) => {
  res.sendFile(path.resolve(__dirname, '../../public/oauth-redirect.html'));
};

export const pollGoogleOAuthSession = async (req: Request, res: Response) => {
  try {
    const { state } = req.params;
    if (!state) {
      return res.status(400).json({ success: false, message: 'State parameter required' });
    }

    const session = pendingGoogleSessions.get(state);
    if (!session) {
      return res.json({
        success: false,
        status: 'NOT_FOUND',
      });
    }

    if (session.status === 'SUCCESS') {
      return res.json({
        success: true,
        status: 'SUCCESS',
        data: {
          token: session.token,
          user: session.user,
          profile: session.profile,
          idToken: session.idToken,
        },
      });
    }

    if (session.status === 'ERROR') {
      return res.json({
        success: false,
        status: 'ERROR',
        error: session.error || 'Authentication failed',
      });
    }

    return res.json({
      success: true,
      status: 'PENDING',
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Poll failed',
    });
  }
};

export const completeGoogleOAuthSession = async (req: Request, res: Response) => {
  try {
    const {
      state,
      idToken,
      accessToken,
      role,
      lawyerDetails,
      barLicenseNumber,
      specialization,
      experience,
      hourlyRate,
      officeLocation,
      bio,
    } = req.body;
    if (!state) {
      return res.status(400).json({ success: false, message: 'State parameter required' });
    }

    const payload = idToken || accessToken;
    if (!payload) {
      return res.status(400).json({ success: false, message: 'ID Token or Access Token required' });
    }

    let googleProfile: {
      googleId: string;
      email: string;
      firstName: string;
      lastName: string;
      picture?: string;
    };

    if (idToken && typeof idToken === 'string' && firebaseAdminAuth) {
      try {
        const decoded = await firebaseAdminAuth.verifyIdToken(idToken);
        const decodedName = decoded.name || '';
        const decodedEmail = (decoded.email || '').toLowerCase();
        googleProfile = {
          googleId: decoded.uid,
          email: decodedEmail,
          firstName: decodedName ? decodedName.split(' ')[0] : decodedEmail.split('@')[0] || 'User',
          lastName: decodedName ? decodedName.split(' ').slice(1).join(' ') : 'User',
          picture: decoded.picture,
        };
      } catch {
        googleProfile = await GoogleAuthService.verifyGoogleToken(payload);
      }
    } else {
      googleProfile = await GoogleAuthService.verifyGoogleToken(payload);
    }

    if (!googleProfile || !googleProfile.email) {
      return res.status(400).json({
        success: false,
        message: 'Invalid OAuth credentials or token received.',
      });
    }

    const email = googleProfile.email.toLowerCase();
    const resolvedLawyerDetails = {
      barLicenseNumber: lawyerDetails?.barLicenseNumber ?? barLicenseNumber,
      specialization: lawyerDetails?.specialization ?? specialization,
      experience: lawyerDetails?.experience ?? experience,
      hourlyRate: lawyerDetails?.hourlyRate ?? hourlyRate,
      officeLocation: lawyerDetails?.officeLocation ?? officeLocation,
      bio: lawyerDetails?.bio ?? bio,
    };
    const hasBarLicense =
      typeof resolvedLawyerDetails.barLicenseNumber === 'string' &&
      resolvedLawyerDetails.barLicenseNumber.trim().length > 0;
    const isLawyerRegistration = role === 'LAWYER' && hasBarLicense;

    let user = db.findUserByEmail(email);
    let lawyerProfile = null;

    if (!user) {
      const assignedRole = isLawyerRegistration ? 'LAWYER' : 'CLIENT';
      user = {
        id: `usr_${Date.now()}`,
        email,
        firstName: googleProfile.firstName,
        lastName: googleProfile.lastName,
        role: assignedRole,
        googleId: googleProfile.googleId,
        profilePicture: googleProfile.picture,
        isActive: true,
        isEmailVerified: true,
        createdAt: new Date().toISOString(),
      };
      db.createUser(user);

      if (assignedRole === 'LAWYER') {
        const existingLawyer = db.lawyers.find((l) => l.email?.toLowerCase() === user!.email.toLowerCase());
        if (existingLawyer) {
          existingLawyer.userId = user.id;
          lawyerProfile = existingLawyer;
        } else {
          lawyerProfile = db.createLawyer(buildLawyerInput(user, resolvedLawyerDetails));
        }
      }
    } else {
      if (!user.isActive) {
        return res.status(403).json({
          success: false,
          message: 'Account is deactivated. Please contact support.',
        });
      }
      if (!user.googleId) {
        db.updateUser(user.id, {
          googleId: googleProfile.googleId,
          profilePicture: user.profilePicture || googleProfile.picture,
        });
      }
      if (isLawyerRegistration && user.role !== 'LAWYER') {
        user = db.updateUser(user.id, { role: 'LAWYER' }) || user;
      }
      if (user.role === 'LAWYER') {
        lawyerProfile = db.findLawyerByUserId(user.id) || null;
        if (!lawyerProfile) {
          const existingLawyer = db.lawyers.find((l) => l.email?.toLowerCase() === user!.email.toLowerCase());
          if (existingLawyer) {
            existingLawyer.userId = user.id;
            lawyerProfile = existingLawyer;
          } else if (hasBarLicense) {
            lawyerProfile = db.createLawyer(buildLawyerInput(user, resolvedLawyerDetails));
          }
        }
      }
    }

    const token = generateToken(user);
    const sanitizedUser = sanitizeUser(user);
    await FirestoreSyncService.upsertUser(user, lawyerProfile);

    const sessionData = {
      state: String(state),
      status: 'SUCCESS' as const,
      createdAt: Date.now(),
      token,
      user: {
        ...sanitizedUser,
        lawyerProfile,
      },
      profile: {
        email: user.email,
        name: `${user.firstName} ${user.lastName}`.trim(),
        firstName: user.firstName,
        lastName: user.lastName,
        avatar: user.profilePicture || googleProfile.picture,
        idToken: idToken || accessToken,
      },
      idToken: idToken || accessToken,
    };

    pendingGoogleSessions.set(String(state), sessionData);

    return res.json({
      success: true,
      message: 'Session completed successfully',
      data: sessionData,
    });
  } catch (error: any) {
    console.error('Error completing Google OAuth session:', error);
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to complete session',
    });
  }
};
