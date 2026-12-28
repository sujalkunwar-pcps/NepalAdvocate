import { Response } from 'express';
import { db, AppointmentRecord } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

export const createAppointment = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { lawyerId, date, timeSlot, uptoDate, uptoDays, targetDeadline, notes, paymentMethod } = req.body;

    if (!lawyerId) {
      return res.status(400).json({
        success: false,
        message: 'Lawyer is required to book an appointment.',
      });
    }

    const lawyer = db.findLawyerById(lawyerId);
    if (!lawyer) {
      return res.status(404).json({
        success: false,
        message: 'Selected lawyer not found.',
      });
    }

    const allowedPaymentMethods = ['KHALTI', 'ESEWA', 'CASH'] as const;
    const validPaymentMethod = allowedPaymentMethods.includes(paymentMethod)
      ? paymentMethod
      : 'ESEWA';

    const client = req.user!;
    const calculatedUpto = uptoDate || date || 'Nov 25, 2026';
    const newAppointment: AppointmentRecord = {
      id: `apt_${Date.now()}`,
      clientId: client.id,
      clientName: `${client.firstName} ${client.lastName}`,
      clientEmail: client.email,
      lawyerId: lawyer.id,
      lawyerName: lawyer.name,
      lawyerEmail: lawyer.email,
      specialization: lawyer.specialization,
      date: date || `Consultation Needed Upto ${calculatedUpto}`,
      timeSlot: timeSlot || 'To Be Scheduled by Advocate',
      uptoDate: calculatedUpto,
      uptoDays: uptoDays || 3,
      targetDeadline: targetDeadline || new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
      status: 'PENDING',
      fee: lawyer.hourlyRate,
      notes: notes || 'Legal consultation session',
      paymentMethod: validPaymentMethod,
      paymentStatus: 'PAID',
      createdAt: new Date().toISOString(),
    };

    db.createAppointment(newAppointment);

    return res.status(201).json({
      success: true,
      message: 'Consultation appointment booked successfully.',
      data: newAppointment,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to book appointment.',
    });
  }
};

export const getMyAppointments = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const user = req.user!;
    const appointments = db.findAppointmentsByUserId(user.id);
    return res.json({
      success: true,
      data: appointments,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve appointments.',
    });
  }
};

export const updateAppointmentStatus = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { id } = req.params;
    const { status, date, timeSlot, notes, lawyerId } = req.body;

    let apt = db.findAppointmentById(id);
    if (!apt) {
      return res.status(404).json({
        success: false,
        message: 'Appointment not found.',
      });
    }

    const user = req.user!;
    const lawyerProfile = user.role === 'LAWYER' ? db.findLawyerByUserId(user.id) : undefined;
    const isAdmin = user.role === 'ADMIN';
    const isAssignedLawyer =
      user.role === 'LAWYER' &&
      (apt.lawyerId === user.id ||
        (lawyerProfile && apt.lawyerId === lawyerProfile.id) ||
        (apt.lawyerEmail && apt.lawyerEmail.toLowerCase() === user.email.toLowerCase()));
    const isOwnerClient = apt.clientId === user.id;

    if (!isAdmin && !isAssignedLawyer && !isOwnerClient) {
      return res.status(403).json({
        success: false,
        message: 'You do not have permission to modify this appointment.',
      });
    }

    const canActAsLawyer = isAdmin || isAssignedLawyer;

    if (status === 'CONFIRMED' && !canActAsLawyer) {
      return res.status(403).json({
        success: false,
        message: 'Only the assigned lawyer can confirm consultations.',
      });
    }

    if (status === 'REJECTED' && !canActAsLawyer) {
      return res.status(403).json({
        success: false,
        message: 'Only the assigned lawyer can reject consultations.',
      });
    }

    if (status === 'CANCELLED' && !isOwnerClient && !isAdmin) {
      return res.status(403).json({
        success: false,
        message: 'Only the client who owns this appointment can cancel it.',
      });
    }

    if (status === 'COMPLETED' && !canActAsLawyer) {
      return res.status(403).json({
        success: false,
        message: 'Only the assigned lawyer can complete consultations.',
      });
    }

    if (status === 'UPCOMING' && !canActAsLawyer) {
      return res.status(403).json({
        success: false,
        message: 'Only the assigned lawyer can mark consultations as upcoming.',
      });
    }

    // State-transition validation when status is provided
    if (status !== undefined) {
      const currentStatus = apt.status;
      const allowedTransitions: Record<string, string[]> = {
        PENDING: ['CONFIRMED', 'REJECTED', 'CANCELLED'],
        UPCOMING: ['CONFIRMED', 'REJECTED', 'CANCELLED'],
        CONFIRMED: ['COMPLETED', 'CANCELLED'],
        COMPLETED: [],
        CANCELLED: [],
        REJECTED: [],
      };

      const allowed = allowedTransitions[currentStatus] || [];
      if (!allowed.includes(status)) {
        return res.status(409).json({
          success: false,
          message: `Cannot transition appointment from '${currentStatus}' to '${status}'.`,
        });
      }
    }

    const updates: Partial<AppointmentRecord> = {};
    if (status) updates.status = status;
    if (date) updates.date = date;
    if (timeSlot) updates.timeSlot = timeSlot;
    if (notes) updates.notes = notes;
    if (isAdmin && lawyerId) updates.lawyerId = lawyerId;
    if (isAdmin && req.body.lawyerName) updates.lawyerName = req.body.lawyerName;
    if (isAdmin && req.body.lawyerEmail) updates.lawyerEmail = req.body.lawyerEmail;

    // Generate meeting link when lawyer confirms
    if (status === 'CONFIRMED') {
      const meetingSlug = `NepalAdvocate-${id.replace('apt_', '')}`;
      updates.zoomMeetingUrl = `https://meet.jit.si/${meetingSlug}`;
      updates.zoomMeetingId = meetingSlug;
      updates.zoomPasscode = Math.floor(100000 + Math.random() * 900000).toString();
      const parsedDate = date ? new Date(date) : new Date();
      updates.scheduledDateTime = !isNaN(parsedDate.getTime())
        ? parsedDate.toISOString()
        : new Date().toISOString();
      updates.completedAt = undefined;
      updates.completionNotes = undefined;
    }

    // Clear meeting resources when cancelled
    if (status === 'CANCELLED') {
      updates.zoomMeetingUrl = undefined;
      updates.zoomMeetingId = undefined;
      updates.zoomPasscode = undefined;
      updates.scheduledDateTime = undefined;
      updates.completedAt = undefined;
      updates.completionNotes = undefined;
    }

    if (status === 'COMPLETED') {
      updates.completedAt = new Date().toISOString();
      updates.completionNotes = notes || 'Legal consultation completed.';
    }

    const updated = db.updateAppointment(id, updates);

    return res.json({
      success: true,
      message: status === 'CONFIRMED'
        ? 'Consultation confirmed. Meeting link generated.'
        : status === 'REJECTED'
        ? 'Consultation rejected.'
        : status === 'COMPLETED'
        ? 'Consultation completed.'
        : 'Appointment updated successfully.',
      data: updated,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to update appointment.',
    });
  }
};

