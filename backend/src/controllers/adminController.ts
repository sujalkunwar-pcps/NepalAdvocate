import { Response } from 'express';
import { db, UserRecord } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const checkAdmin = (req: AuthenticatedRequest, res: Response): boolean => {
  if (!req.user) {
    res.status(401).json({ success: false, message: 'Authentication required.' });
    return false;
  }
  const isSuperAdmin = req.user.email.toLowerCase() === 'sujalkunwar22@gmail.com';
  if (req.user.role !== 'ADMIN' && !isSuperAdmin) {
    res.status(403).json({ success: false, message: 'Forbidden. Admin privileges required.' });
    return false;
  }
  return true;
};

export const getAdminStats = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const totalUsers = db.users.length;
  const totalLawyers = db.lawyers.length;
  const verifiedLawyers = db.lawyers.filter((l) => l.isVerified).length;
  const totalAppointments = db.appointments.length;
  const completedAppointments = db.appointments.filter((a) => a.status === 'COMPLETED').length;
  const confirmedAppointments = db.appointments.filter((a) => a.status === 'CONFIRMED' || a.status === 'UPCOMING').length;
  const pendingAppointments = db.appointments.filter((a) => a.status === 'PENDING').length;
  const totalRevenue = db.appointments
    .filter((a) => a.paymentStatus === 'PAID')
    .reduce((sum, a) => sum + (a.fee || 0), 0);
  const totalDocuments = db.documents.length;
  const totalTemplates = db.documents.filter((d) => d.isTemplate || d.folderType === 'TEMPLATES').length;

  return res.json({
    success: true,
    data: {
      totalUsers,
      totalLawyers,
      verifiedLawyers,
      totalAppointments,
      completedAppointments,
      confirmedAppointments,
      pendingAppointments,
      totalRevenue,
      totalDocuments,
      totalTemplates,
    },
  });
};

export const getAllUsers = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const sanitizedUsers = db.users.map(({ password, ...u }) => u);
  return res.json({
    success: true,
    data: sanitizedUsers,
  });
};

export const updateUserRole = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const { id } = req.params;
  const { role } = req.body;

  if (!['CLIENT', 'LAWYER', 'ADMIN'].includes(role)) {
    return res.status(400).json({ success: false, message: 'Invalid role provided.' });
  }

  const updated = db.updateUser(id, { role });
  if (!updated) {
    return res.status(404).json({ success: false, message: 'User not found.' });
  }
  if (role !== 'LAWYER') {
    db.removeLawyerByUserId(id);
  }

  const { password: _, ...sanitized } = updated;
  return res.json({
    success: true,
    message: `User role updated to ${role}.`,
    data: sanitized,
  });
};

export const toggleUserStatus = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const { id } = req.params;
  const { isActive } = req.body;

  const updated = db.updateUser(id, { isActive: typeof isActive === 'boolean' ? isActive : true });
  if (!updated) {
    return res.status(404).json({ success: false, message: 'User not found.' });
  }

  const { password: _, ...sanitized } = updated;
  return res.json({
    success: true,
    message: `User active status updated.`,
    data: sanitized,
  });
};

export const getAllLawyers = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  return res.json({
    success: true,
    data: db.lawyers,
  });
};

export const toggleLawyerVerification = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const { id } = req.params;
  const { isVerified } = req.body;

  const lawyer = db.findLawyerById(id);
  if (!lawyer) {
    return res.status(404).json({ success: false, message: 'Advocate profile not found.' });
  }

  const newStatus = typeof isVerified === 'boolean' ? isVerified : !lawyer.isVerified;
  const updated = db.updateLawyer(id, { isVerified: newStatus });

  return res.json({
    success: true,
    message: `Advocate verification status set to ${newStatus}.`,
    data: updated,
  });
};

export const getAllAppointments = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  return res.json({
    success: true,
    data: db.appointments,
  });
};

export const createAdminTemplate = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;

  const { title, titleNepali, category, contentSnippet, fileSize, downloadUrl } = req.body;
  if (!title) {
    return res.status(400).json({ success: false, message: 'Template title is required.' });
  }

  const newDoc = {
    id: `template_${Date.now()}`,
    userId: req.user!.id,
    title,
    titleNepali,
    category: category || 'Contracts',
    fileSize: fileSize || '1.8 MB',
    status: 'VERIFIED' as const,
    updatedAt: 'Official Template',
    contentSnippet: contentSnippet || 'Official legal template verified by NepalAdvocate Administration.',
    downloadUrl: downloadUrl || '',
    folderType: 'TEMPLATES' as const,
    isTemplate: true,
  };

  db.createDocument(newDoc);

  return res.status(201).json({
    success: true,
    message: 'Official legal template uploaded successfully.',
    data: newDoc,
  });
};
