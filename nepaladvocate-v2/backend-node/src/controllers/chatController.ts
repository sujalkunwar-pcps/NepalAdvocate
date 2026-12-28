import { Response } from 'express';
import { db } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

export const getConversations = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const user = req.user!;
    const conversations = db.findConversationsByUserId(user.id);
    return res.json({
      success: true,
      data: conversations,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve conversations.',
    });
  }
};

export const createConversation = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { lawyerId, clientId, appointmentId } = req.body;
    const user = req.user!;

    let resolvedClientId = user.id;
    let resolvedClientName = `${user.firstName} ${user.lastName}`.trim();
    let lawyer = lawyerId ? db.findLawyerById(lawyerId) : undefined;

    if (user.role === 'LAWYER' && !lawyer) {
      lawyer = db.findLawyerByUserId(user.id);
      if (clientId) {
        const clientUser = db.findUserById(clientId);
        resolvedClientId = clientId;
        resolvedClientName = clientUser
          ? `${clientUser.firstName} ${clientUser.lastName}`.trim()
          : 'Client';
      } else if (appointmentId) {
        const apt = db.findAppointmentById(appointmentId);
        if (apt) {
          resolvedClientId = apt.clientId;
          resolvedClientName = apt.clientName;
        }
      }
    }

    if (!lawyer) {
      return res.status(400).json({
        success: false,
        message: 'Lawyer profile is required to start a conversation.',
      });
    }

    if (user.role === 'LAWYER' && resolvedClientId === user.id) {
      return res.status(400).json({
        success: false,
        message: 'Client ID or appointment ID is required to message a client.',
      });
    }

    // Reuse existing conversation if one exists for this client-lawyer pair
    const existing = db
      .findConversationsByUserId(user.id)
      .find((c) => c.clientId === resolvedClientId && c.lawyerId === lawyer!.id);

    if (existing) {
      return res.json({
        success: true,
        message: 'Conversation already exists.',
        data: existing,
      });
    }

    const conversationId = `conv_${Date.now()}`;
    const conversation = {
      id: conversationId,
      clientId: resolvedClientId,
      lawyerId: lawyer.id,
      clientName: resolvedClientName,
      lawyerName: lawyer.name,
      appointmentId,
      lastMessage: undefined,
      lastMessageAt: undefined,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    const created = db.createConversation(conversation as any);

    return res.status(201).json({
      success: true,
      message: 'Conversation created.',
      data: created,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to create conversation.',
    });
  }
};

export const getMessages = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { conversationId } = req.params;
    const conversation = db.findConversationById(conversationId);
    if (!conversation) {
      return res.status(404).json({
        success: false,
        message: 'Conversation not found.',
      });
    }

    const user = req.user!;
    const lawyerProfile = user.role === 'LAWYER' ? db.findLawyerByUserId(user.id) : undefined;
    const isParticipant =
      conversation.clientId === user.id ||
      conversation.lawyerId === user.id ||
      (lawyerProfile && conversation.lawyerId === lawyerProfile.id);

    if (!isParticipant) {
      return res.status(403).json({
        success: false,
        message: 'You are not a participant in this conversation.',
      });
    }

    db.markMessagesRead(conversationId, user.id);
    const messages = db.findMessagesByConversationId(conversationId);
    return res.json({
      success: true,
      data: messages,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve messages.',
    });
  }
};

export const sendMessage = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { conversationId } = req.params;
    const { message, messageType = 'text' } = req.body;
    const user = req.user!;

    if (typeof message !== 'string' || !message.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Message content is required.',
      });
    }

    const validMessageType = ['text', 'image', 'file'].includes(messageType) ? messageType : 'text';

    const conversation = db.findConversationById(conversationId);
    if (!conversation) {
      return res.status(404).json({
        success: false,
        message: 'Conversation not found.',
      });
    }

    const lawyerProfile = user.role === 'LAWYER' ? db.findLawyerByUserId(user.id) : undefined;
    const isParticipant =
      conversation.clientId === user.id ||
      conversation.lawyerId === user.id ||
      (lawyerProfile && conversation.lawyerId === lawyerProfile.id);

    if (!isParticipant) {
      return res.status(403).json({
        success: false,
        message: 'You are not a participant in this conversation.',
      });
    }

    const newMessage = {
      id: `msg_${Date.now()}`,
      conversationId,
      senderId: user.id,
      senderName: `${user.firstName} ${user.lastName}`,
      senderRole: user.role,
      message: message.trim(),
      messageType: validMessageType,
      read: false,
      createdAt: new Date().toISOString(),
    };

    const created = db.addMessage(newMessage as any);

    return res.status(201).json({
      success: true,
      message: 'Message sent.',
      data: created,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to send message.',
    });
  }
};
