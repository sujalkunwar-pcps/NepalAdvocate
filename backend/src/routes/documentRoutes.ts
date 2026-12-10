import { Router } from 'express';
import { getMyDocuments, getTemplates, createDocument, uploadDocumentFile } from '../controllers/documentController';
import { authenticateToken } from '../middleware/authMiddleware';
import { documentUpload } from '../middleware/uploadMiddleware';

const router = Router();

router.get('/', authenticateToken, getMyDocuments);
router.get('/templates', authenticateToken, getTemplates);
router.post('/', authenticateToken, createDocument);
router.post('/upload', authenticateToken, documentUpload.single('file'), uploadDocumentFile);

export default router;
