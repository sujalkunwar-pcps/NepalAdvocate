import { Router } from 'express';
import {
  getAdminStats,
  getAllUsers,
  updateUserRole,
  toggleUserStatus,
  getAllLawyers,
  toggleLawyerVerification,
  getAllAppointments,
  createAdminTemplate,
} from '../controllers/adminController';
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

router.use(authenticateToken);

// Lawyer verification routes
router.post('/verification/request', submitVerificationRequest);
router.post('/verification/documents', verificationDocumentUpload.single('document'), uploadCredentialDocument);
router.get('/verification/status', getVerificationStatus);
router.get('/verification/requests', getVerificationRequests);
router.get('/verification/requests/:id', getVerificationRequestById);
router.patch('/verification/requests/:id/approve', approveVerification);
router.patch('/verification/requests/:id/reject', rejectVerification);

// Existing admin routes
router.get('/stats', getAdminStats);
router.get('/users', getAllUsers);
router.patch('/users/:id/role', updateUserRole);
router.patch('/users/:id/status', toggleUserStatus);
router.get('/lawyers', getAllLawyers);
router.patch('/lawyers/:id/verify', toggleLawyerVerification);
router.get('/appointments', getAllAppointments);
router.post('/templates', createAdminTemplate);

export default router;
