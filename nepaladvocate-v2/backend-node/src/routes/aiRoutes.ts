import { Router } from 'express';
import { askLegalAi, streamLegalAi, resetLegalAiSession } from '../controllers/aiController';

const router = Router();

router.post('/query', askLegalAi);
router.post('/query/stream', streamLegalAi);
router.post('/reset', resetLegalAiSession);

export default router;
