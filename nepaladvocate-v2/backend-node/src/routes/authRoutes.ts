import { Router } from 'express';
import {
  register,
  verifyOTP,
  resendOTP,
  forgotPassword,
  resetPassword,
  login,
  googleAuth,
  getMe,
  updateProfile,
  uploadProfileAvatar,
  initiateGoogleOAuth,
  handleGoogleOAuthCallback,
  pollGoogleOAuthSession,
  completeGoogleOAuthSession,
  serveOAuthRedirectPage,
  serveFirebaseOAuthPage,
} from '../controllers/authController';
import { authenticateToken } from '../middleware/authMiddleware';
import { documentUpload } from '../middleware/uploadMiddleware';

const router = Router();

router.post('/register', register);
router.post('/verify-otp', verifyOTP);
router.post('/resend-otp', resendOTP);
router.post('/forgot-password', forgotPassword);
router.post('/reset-password', resetPassword);
router.post('/login', login);
router.post('/google', googleAuth);
router.get('/firebase-oauth', serveFirebaseOAuthPage);
router.get('/google/initiate', initiateGoogleOAuth);
router.get('/google/callback', handleGoogleOAuthCallback);
router.get('/google/redirect', serveOAuthRedirectPage);
router.get('/google/poll/:state', pollGoogleOAuthSession);
router.post('/google/complete-session', completeGoogleOAuthSession);
router.get('/me', authenticateToken, getMe);
router.patch('/profile', authenticateToken, updateProfile);
router.post('/profile/avatar', authenticateToken, documentUpload.single('avatar'), uploadProfileAvatar);

export default router;
