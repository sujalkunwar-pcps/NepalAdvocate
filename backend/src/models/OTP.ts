export interface OTPRecord {
  email: string;
  otp: string;
  purpose: 'registration' | 'password-reset';
  createdAt: number;
  expiresAt: number;
  verified: boolean;
  attempts: number;
  maxAttempts: number;
}

const OTP_STORE = new Map<string, OTPRecord[]>();

const OTP_LENGTH = 6;
const OTP_EXPIRY_MINUTES = 10;
const OTP_MAX_ATTEMPTS = 5;

function generateOTP(): string {
  let otp = '';
  for (let i = 0; i < OTP_LENGTH; i++) {
    otp += Math.floor(Math.random() * 10);
  }
  return otp;
}

function getStoreKey(email: string, purpose: string): string {
  return `${email.toLowerCase()}:${purpose}`;
}

function getRecords(email: string, purpose: string): OTPRecord[] {
  return OTP_STORE.get(getStoreKey(email, purpose)) || [];
}

function saveRecord(email: string, purpose: string, record: OTPRecord): void {
  const key = getStoreKey(email, purpose);
  const records = OTP_STORE.get(key) || [];
  records.push(record);
  OTP_STORE.set(key, records);
}

function cleanupExpiredRecords(email: string, purpose: string): void {
  const key = getStoreKey(email, purpose);
  const records = OTP_STORE.get(key) || [];
  const now = Date.now();
  const valid = records.filter((r) => r.expiresAt > now && !r.verified);
  if (valid.length === 0) {
    OTP_STORE.delete(key);
  } else {
    OTP_STORE.set(key, valid);
  }
}

export const otpService = {
  /**
   * Generate a new OTP for an email and purpose.
   * Invalidates any existing unverified OTPs for the same email/purpose.
   */
  generate(email: string, purpose: 'registration' | 'password-reset' = 'registration'): OTPRecord {
    const cleanEmail = email.trim().toLowerCase();
    const now = Date.now();

    // Invalidate existing unverified OTPs
    const existing = getRecords(cleanEmail, purpose);
    existing.forEach((r) => {
      r.verified = true; // mark as replaced
    });

    const otp = generateOTP();
    const record: OTPRecord = {
      email: cleanEmail,
      otp,
      purpose,
      createdAt: now,
      expiresAt: now + OTP_EXPIRY_MINUTES * 60 * 1000,
      verified: false,
      attempts: 0,
      maxAttempts: OTP_MAX_ATTEMPTS,
    };

    saveRecord(cleanEmail, purpose, record);
    return record;
  },

  /**
   * Verify an OTP for an email and purpose.
   * Returns { success: true } on valid OTP, or { success: false, reason } on failure.
   * Marks the OTP as verified on success.
   * Tracks failed attempts and blocks after maxAttempts.
   */
  verify(
    email: string,
    otp: string,
    purpose: 'registration' | 'password-reset' = 'registration',
  ): { success: boolean; reason?: string } {
    const cleanEmail = email.trim().toLowerCase();
    const now = Date.now();

    cleanupExpiredRecords(cleanEmail, purpose);
    const records = getRecords(cleanEmail, purpose);

    // Find the most recent unverified OTP
    const record = records
      .filter((r) => !r.verified && r.expiresAt > now)
      .sort((a, b) => b.createdAt - a.createdAt)[0];

    if (!record) {
      return { success: false, reason: 'No valid OTP found. Please request a new code.' };
    }

    // Check attempt limit
    if (record.attempts >= record.maxAttempts) {
      return { success: false, reason: 'Maximum verification attempts exceeded. Please request a new code.' };
    }

    record.attempts++;

    if (record.otp !== otp) {
      return { success: false, reason: 'Invalid verification code. Please try again.' };
    }

    // Mark as verified
    record.verified = true;
    return { success: true };
  },

  /**
   * Check if an email has a valid verified OTP for the given purpose.
   */
  isVerified(email: string, purpose: 'registration' | 'password-reset' = 'registration'): boolean {
    const cleanEmail = email.trim().toLowerCase();
    const now = Date.now();

    const records = getRecords(cleanEmail, purpose);
    return records.some((r) => r.verified && r.expiresAt > now);
  },

  /**
   * Clear all OTPs for an email/purpose (e.g. after successful registration)
   */
  clear(email: string, purpose: 'registration' | 'password-reset' = 'registration'): void {
    const key = getStoreKey(email.trim().toLowerCase(), purpose);
    OTP_STORE.delete(key);
  },

  /**
   * Get expiry minutes (for frontend reference)
   */
  getExpiryMinutes(): number {
    return OTP_EXPIRY_MINUTES;
  },
};

export default otpService;
