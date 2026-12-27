import { Response } from 'express';
import { db } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

export const getNotifications = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const user = req.user!;
    const notifications = db.findNotificationsByUserId(user.id);
    return res.json({
      success: true,
      data: notifications,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve notifications.',
    });
  }
};

export const createNotification = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { userId, title, body, type = 'system', data } = req.body;
    const currentUser = req.user!;
    const targetUserId = typeof userId === 'string' && userId.trim() ? userId.trim() : currentUser.id;

    if (typeof title !== 'string' || !title.trim() || typeof body !== 'string' || !body.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Notification title and body are required.',
      });
    }

    // Only allow creating notifications for oneself, or ADMIN/LAWYER for others
    if (targetUserId !== currentUser.id && currentUser.role !== 'ADMIN' && currentUser.role !== 'LAWYER') {
      return res.status(403).json({
        success: false,
        message: 'You can only create notifications for yourself.',
      });
    }

    const validType = ['appointment', 'message', 'verification', 'system'].includes(type) ? type : 'system';

    const notification = {
      id: `notif_${Date.now()}`,
      userId: targetUserId,
      title: title.trim(),
      body: body.trim(),
      type: validType,
      read: false,
      data: data || {},
      createdAt: new Date().toISOString(),
    };

    const created = db.createNotification(notification as any);

    return res.status(201).json({
      success: true,
      message: 'Notification created.',
      data: created,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to create notification.',
    });
  }
};

export const markNotificationRead = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { id } = req.params;
    const user = req.user!;

    const notification = db.findNotificationsByUserId(user.id).find((n) => n.id === id);
    if (!notification) {
      return res.status(404).json({
        success: false,
        message: 'Notification not found.',
      });
    }

    const updated = db.markNotificationRead(id);
    return res.json({
      success: true,
      message: 'Notification marked as read.',
      data: updated,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to mark notification as read.',
    });
  }
};

export const markAllNotificationsRead = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const user = req.user!;
    db.markAllNotificationsRead(user.id);
    return res.json({
      success: true,
      message: 'All notifications marked as read.',
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to mark notifications as read.',
    });
  }
};
