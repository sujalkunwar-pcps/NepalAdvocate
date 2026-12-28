import { Response } from 'express';
import { db, UserRecord } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { FirestoreSyncService } from '../services/firestoreSyncService';

const sanitizeUser = ({ password: _, pendingRegistration: __, ...u }: UserRecord) => u;

async function syncFirestoreUsersToDb(): Promise<void> {
  const remoteUsers = await FirestoreSyncService.listAllUsers();
  for (const { user, lawyerProfile } of remoteUsers) {
    const existing = db.findUserByEmail(user.email) || db.findUserById(user.id);
    if (!existing) {
      db.createUser(user);
    }
    const localUser = db.findUserByEmail(user.email) || db.findUserById(user.id);
    if (localUser && lawyerProfile && !db.findLawyerByUserId(localUser.id)) {
      db.createLawyer({ ...lawyerProfile, userId: localUser.id });
    }
  }
}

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
  try {
    await syncFirestoreUsersToDb();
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
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to load admin stats.' });
  }
};

export const getAllUsers = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    await syncFirestoreUsersToDb();
    const sanitizedUsers = db.users.map(sanitizeUser);
    return res.json({
      success: true,
      data: sanitizedUsers,
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to load users.' });
  }
};

export const updateUserRole = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    const { id } = req.params;
    const { role } = req.body;

    if (!['CLIENT', 'LAWYER', 'ADMIN'].includes(role)) {
      return res.status(400).json({ success: false, message: 'Invalid role provided.' });
    }

    if (id === req.user!.id && role !== 'ADMIN') {
      return res.status(400).json({ success: false, message: 'You cannot demote your own admin account.' });
    }

    const updated = db.updateUser(id, { role });
    if (!updated) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }
    if (role !== 'LAWYER') {
      db.removeLawyerByUserId(id);
    }
    await FirestoreSyncService.upsertUser(updated, role === 'LAWYER' ? db.findLawyerByUserId(id) : null);

    return res.json({
      success: true,
      message: `User role updated to ${role}.`,
      data: sanitizeUser(updated),
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to update user role.' });
  }
};

export const toggleUserStatus = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    const { id } = req.params;
    const { isActive } = req.body;

    const existing = db.findUserById(id);
    if (!existing) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    const nextStatus = typeof isActive === 'boolean' ? isActive : !existing.isActive;
    if (id === req.user!.id && !nextStatus) {
      return res.status(400).json({ success: false, message: 'You cannot deactivate your own admin account.' });
    }

    const updated = db.updateUser(id, { isActive: nextStatus });
    if (!updated) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }
    await FirestoreSyncService.upsertUser(updated, updated.role === 'LAWYER' ? db.findLawyerByUserId(id) : null);

    return res.json({
      success: true,
      message: `User active status updated.`,
      data: sanitizeUser(updated),
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to update user status.' });
  }
};

export const getAllLawyers = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    await syncFirestoreUsersToDb();
    return res.json({
      success: true,
      data: db.lawyers,
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to load lawyers.' });
  }
};

export const toggleLawyerVerification = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    const { id } = req.params;
    const { isVerified } = req.body;

    const lawyer = db.findLawyerById(id);
    if (!lawyer) {
      return res.status(404).json({ success: false, message: 'Advocate profile not found.' });
    }

    const newStatus = typeof isVerified === 'boolean' ? isVerified : !lawyer.isVerified;
    const updated = db.updateLawyer(id, { isVerified: newStatus });
    if (updated?.userId) {
      const owner = db.findUserById(updated.userId);
      if (owner) {
        await FirestoreSyncService.upsertUser(owner, updated);
      }
    }

    return res.json({
      success: true,
      message: `Advocate verification status set to ${newStatus}.`,
      data: updated,
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to update lawyer verification.' });
  }
};

export const getAllAppointments = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    return res.json({
      success: true,
      data: db.appointments,
    });
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to load appointments.' });
  }
};

export const createAdminTemplate = async (req: AuthenticatedRequest, res: Response) => {
  if (!checkAdmin(req, res)) return;
  try {
    const { title, titleNepali, category, contentSnippet, fileSize, downloadUrl } = req.body;
    if (typeof title !== 'string' || !title.trim()) {
      return res.status(400).json({ success: false, message: 'Template title is required.' });
    }

    const newDoc = {
      id: `template_${Date.now()}`,
      userId: req.user!.id,
      title: title.trim(),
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
  } catch (error: any) {
    return res.status(500).json({ success: false, message: error.message || 'Failed to create template.' });
  }
};
