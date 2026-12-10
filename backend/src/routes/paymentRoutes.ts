import { Router } from 'express';
import {
  initiateEsewaPayment,
  verifyEsewaPayment,
  checkEsewaStatus,
  renderEsewaAutoPostPage,
  handleEsewaSuccess,
  handleEsewaFailure,
} from '../controllers/paymentController';

const router = Router();

router.post('/esewa/initiate', initiateEsewaPayment);
router.post('/esewa/verify', verifyEsewaPayment);
router.get('/esewa/status/:uuid', checkEsewaStatus);
router.get('/esewa/pay/:uuid', renderEsewaAutoPostPage);
router.get('/esewa/success', handleEsewaSuccess);
router.get('/esewa/failure', handleEsewaFailure);

export default router;
