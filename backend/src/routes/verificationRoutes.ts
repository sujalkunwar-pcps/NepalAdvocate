import { Router } from 'express';
import {
  submitVerificationRequest,
  uploadCredentialDocument,
  getVerificationStatus,
  getVerificationRequests,
  approveVerification,
  rejectVerification,
  getVerificationRequestById,
} from '../controllers/verificationController';
import { authenticateToken } from '../middleware/authMiddleware';
import { verificationDocumentUpload } from '../middleware/verificationUploadMiddleware';

const router = Router();

// All routes require authentication
router.use(authenticateToken);

// Lawyer: submit verification request
router.post('/request', submitVerificationRequest);

// Lawyer: upload credential document
router.post(
  '/documents',
  verificationDocumentUpload.single('document'),
  uploadCredentialDocument
);

// Lawyer: check verification status
router.get('/status', getVerificationStatus);

// Admin: get all verification requests
router.get('/requests', getVerificationRequests);

// Admin: get specific verification request with documents
router.get('/requests/:id', getVerificationRequestById);

// Admin: approve verification
router.patch('/requests/:id/approve', approveVerification);

// Admin: reject verification
router.patch('/requests/:id/reject', rejectVerification);

export default router;
