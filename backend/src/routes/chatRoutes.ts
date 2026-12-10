import { Router } from 'express';
import {
  getConversations,
  createConversation,
  getMessages,
  sendMessage,
} from '../controllers/chatController';
import { authenticateToken, requireRole } from '../middleware/authMiddleware';

const router = Router();

router.use(authenticateToken);

router.get('/', getConversations);
router.post('/', authenticateToken, requireRole(['CLIENT', 'LAWYER', 'ADMIN']), createConversation);
router.get('/:conversationId/messages', getMessages);
router.post('/:conversationId/messages', sendMessage);

export default router;
