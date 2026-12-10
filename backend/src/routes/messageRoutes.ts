import { Router } from 'express';
import { sendMessage, getMessages } from '../controllers/chatController';
import { authenticateToken } from '../middleware/authMiddleware';

const router = Router();

router.use(authenticateToken);

router.post('/:conversationId/messages', sendMessage);
router.get('/:conversationId/messages', getMessages);

export default router;
