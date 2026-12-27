import { Request, Response } from 'express';
import {
  db,
  UserRecord,
  VerificationRequestRecord,
  VerificationDocument,
} from '../models/db';
import { verificationStore, VerificationStatus } from '../models/VerificationRequest';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { config } from '../config';

const MAX_DOCUMENTS = 5;

const isAdminUser = (user: UserRecord): boolean =>
  user.role === 'ADMIN' || user.email.toLowerCase() === 'sujalkunwar22@gmail.com';

/**
 * Lawyer submits verification request with professional credentials
 */
export const submitVerificationRequest = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user || req.user.role !== 'LAWYER') {
      return res.status(403).json({
        success: false,
        message: 'Only lawyers can submit verification requests.',
      });
    }

    const lawyerId = req.user.id;

    // Check if lawyer is email verified
    if (!req.user.isEmailVerified) {
      return res.status(403).json({
        success: false,
        message: 'Please verify your email address before requesting lawyer verification.',
      });
    }

    // Check for existing pending request
    const existing = verificationStore.findByLawyerId(lawyerId);
    if (existing && existing.status === 'PENDING') {
      return res.status(400).json({
        success: false,
        message: 'You already have a pending verification request.',
      });
    }

    if (existing && existing.status === 'APPROVED') {
      return res.status(400).json({
        success: false,
        message: 'Your account is already verified.',
      });
    }

    // Create verification request
    const request = verificationStore.create(lawyerId);

    return res.json({
      success: true,
      message: 'Verification request submitted successfully. An admin will review your credentials.',
      data: {
        id: request.id,
        status: request.status,
        submittedAt: request.submittedAt,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to submit verification request.',
    });
  }
};

/**
 * Lawyer uploads a credential document to their verification request
 */
export const uploadCredentialDocument = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user || req.user.role !== 'LAWYER') {
      return res.status(403).json({
        success: false,
        message: 'Only lawyers can upload credential documents.',
      });
    }

    const lawyerId = req.user.id;
    const file = req.file;

    if (!file) {
      return res.status(400).json({
        success: false,
        message: 'No file uploaded.',
      });
    }

    const { type, title } = req.body;

    if (!type || !title) {
      return res.status(400).json({
        success: false,
        message: 'Document type and title are required.',
      });
    }

    // Find or create verification request
    let request = verificationStore.findByLawyerId(lawyerId);
    if (!request) {
      request = verificationStore.create(lawyerId);
    }

    if (request.status === 'APPROVED') {
      return res.status(400).json({
        success: false,
        message: 'Your account is already verified. No further documents needed.',
      });
    }

    // Check document count
    const docCount = request.documents?.length || 0;
    if (docCount >= MAX_DOCUMENTS) {
      return res.status(400).json({
        success: false,
        message: `Maximum ${MAX_DOCUMENTS} documents allowed.`,
      });
    }

    const baseUrl = `${req.protocol}://${req.get('host') || `localhost:${config.port}`}`;
    const docId = `doc_${Date.now()}`;
    const document: VerificationDocument = {
      id: docId,
      type: type as VerificationDocument['type'],
      title: String(title).trim(),
      filename: file.filename,
      originalName: file.originalname,
      mimeType: file.mimetype,
      size: file.size,
      url: `${baseUrl}/uploads/verification/${file.filename}`,
      storagePath: file.path,
      uploadedAt: new Date().toISOString(),
    };

    verificationStore.addDocument(lawyerId, document);

    return res.json({
      success: true,
      message: 'Credential document uploaded successfully.',
      data: {
        document,
        requestId: request.id,
        status: request.status,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to upload document.',
    });
  }
};

/**
 * Lawyer checks their verification request status
 */
export const getVerificationStatus = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user || req.user.role !== 'LAWYER') {
      return res.status(403).json({
        success: false,
        message: 'Only lawyers can check verification status.',
      });
    }

    const lawyerId = req.user.id;
    const request = verificationStore.findByLawyerId(lawyerId);
    const user = db.findUserById(lawyerId);

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    const lawyerProfile = user.role === 'LAWYER' ? db.findLawyerByUserId(lawyerId) : null;

    return res.json({
      success: true,
      data: {
        isVerified: lawyerProfile?.isVerified || false,
        verificationRequest: request || null,
        lawyerProfile,
        emailVerified: user.isEmailVerified,
        isActive: user.isActive,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to get verification status.',
    });
  }
};

/**
 * Admin: Get all verification requests
 */
export const getVerificationRequests = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Authentication required.' });
    }

    // Admin check
    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: 'Forbidden. Admin privileges required.',
      });
    }

    const { status } = req.query;
    let requests = verificationStore.findAll();

    if (status) {
      requests = verificationStore.findByStatus(status as VerificationStatus);
    }

    // Enrich with lawyer user info
    const enriched = requests.map((r) => {
      const lawyerUser = db.findUserById(r.lawyerId);
      const lawyerProfile = r.lawyerId ? db.findLawyerByUserId(r.lawyerId) : null;
      return {
        ...r,
        lawyer: lawyerUser ? {
          id: lawyerUser.id,
          email: lawyerUser.email,
          firstName: lawyerUser.firstName,
          lastName: lawyerUser.lastName,
          phone: lawyerUser.phone,
          profilePicture: lawyerUser.profilePicture,
          isEmailVerified: lawyerUser.isEmailVerified,
          isActive: lawyerUser.isActive,
          createdAt: lawyerUser.createdAt,
        } : null,
        lawyerProfile,
      };
    });

    return res.json({
      success: true,
      data: {
        requests: enriched,
        total: enriched.length,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to get verification requests.',
    });
  }
};

/**
 * Admin: Approve a lawyer verification request
 */
export const approveVerification = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Authentication required.' });
    }

    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: 'Forbidden. Admin privileges required.',
      });
    }

    const { id } = req.params;
    const { hourlyRate } = req.body;

    const request = verificationStore.findById(id);
    if (!request) {
      return res.status(404).json({
        success: false,
        message: 'Verification request not found.',
      });
    }

    if (request.status !== 'PENDING') {
      return res.status(400).json({
        success: false,
        message: `Verification request is already ${request.status.toLowerCase()}.`,
      });
    }

    if (hourlyRate !== undefined) {
      const parsedRate = Number(hourlyRate);
      if (!Number.isFinite(parsedRate) || parsedRate < 0) {
        return res.status(400).json({
          success: false,
          message: 'Hourly rate must be a valid non-negative number.',
        });
      }
    }

    // Update verification request
    verificationStore.update(id, {
      status: 'APPROVED',
      reviewedAt: new Date().toISOString(),
      reviewedBy: req.user.id,
      notes: 'Approved by admin',
    });

    // Update lawyer profile to verified
    const lawyerProfile = db.findLawyerByUserId(request.lawyerId);
    if (lawyerProfile) {
      const updateData: any = { isVerified: true };
      if (hourlyRate !== undefined) {
        updateData.hourlyRate = Number(hourlyRate);
      }
      db.updateLawyer(lawyerProfile.id, updateData);
    }

    // Update user to active (if not already)
    const lawyerUser = db.findUserById(request.lawyerId);
    if (lawyerUser && !lawyerUser.isActive) {
      db.updateUser(lawyerUser.id, { isActive: true });
    }

    return res.json({
      success: true,
      message: 'Lawyer verification approved successfully.',
      data: {
        requestId: id,
        status: 'APPROVED',
        lawyerId: request.lawyerId,
        reviewedAt: Date.now(),
        reviewedBy: req.user.id,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to approve verification.',
    });
  }
};

/**
 * Admin: Reject a lawyer verification request
 */
export const rejectVerification = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Authentication required.' });
    }

    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: 'Forbidden. Admin privileges required.',
      });
    }

    const { id } = req.params;
    const { rejectionReason } = req.body;

    const request = verificationStore.findById(id);
    if (!request) {
      return res.status(404).json({
        success: false,
        message: 'Verification request not found.',
      });
    }

    if (request.status !== 'PENDING') {
      return res.status(400).json({
        success: false,
        message: `Verification request is already ${request.status.toLowerCase()}.`,
      });
    }

    // Update verification request
    verificationStore.update(id, {
      status: 'REJECTED',
      reviewedAt: new Date().toISOString(),
      reviewedBy: req.user.id,
      rejectionReason: rejectionReason || 'Verification request rejected',
      notes: rejectionReason || 'Rejected by admin',
    });

    return res.json({
      success: true,
      message: 'Verification request rejected.',
      data: {
        requestId: id,
        status: 'REJECTED',
        lawyerId: request.lawyerId,
        rejectionReason: rejectionReason || 'Verification request rejected',
        reviewedAt: Date.now(),
        reviewedBy: req.user.id,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to reject verification.',
    });
  }
};

/**
 * Admin: Get a specific verification request with documents
 */
export const getVerificationRequestById = async (req: AuthenticatedRequest, res: Response) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Authentication required.' });
    }

    if (!isAdminUser(req.user)) {
      return res.status(403).json({
        success: false,
        message: 'Forbidden. Admin privileges required.',
      });
    }

    const { id } = req.params;
    const request = verificationStore.findById(id);
    if (!request) {
      return res.status(404).json({
        success: false,
        message: 'Verification request not found.',
      });
    }

    const lawyerUser = db.findUserById(request.lawyerId);
    const lawyerProfile = request.lawyerId ? db.findLawyerByUserId(request.lawyerId) : null;

    return res.json({
      success: true,
      data: {
        ...request,
        lawyer: lawyerUser ? {
          id: lawyerUser.id,
          email: lawyerUser.email,
          firstName: lawyerUser.firstName,
          lastName: lawyerUser.lastName,
          phone: lawyerUser.phone,
          profilePicture: lawyerUser.profilePicture,
          isEmailVerified: lawyerUser.isEmailVerified,
          isActive: lawyerUser.isActive,
          createdAt: lawyerUser.createdAt,
        } : null,
        lawyerProfile,
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to get verification request.',
    });
  }
};
