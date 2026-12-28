import { Router } from 'express';
import { createAppointment, getMyAppointments, updateAppointmentStatus } from '../controllers/appointmentController';
import { authenticateToken, requireRole } from '../middleware/authMiddleware';

const router = Router();

router.post('/', authenticateToken, createAppointment);
router.get('/', authenticateToken, getMyAppointments);
router.get('/my', authenticateToken, getMyAppointments);
router.patch('/:id/status', authenticateToken, requireRole(['CLIENT', 'LAWYER', 'ADMIN']), updateAppointmentStatus);
router.patch('/:id', authenticateToken, requireRole(['CLIENT', 'LAWYER', 'ADMIN']), updateAppointmentStatus);

export default router;

