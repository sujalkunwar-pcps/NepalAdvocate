import fs from 'fs';
import path from 'path';
import bcrypt from 'bcryptjs';

export interface PendingRegistrationData {
  password: string;
  firstName: string;
  lastName: string;
  role: 'CLIENT' | 'LAWYER';
  phone?: string;
  profilePicture?: string;
  lawyerData?: {
    barLicenseNumber: string;
    specialization?: string;
    experience?: number;
    hourlyRate?: number;
    officeLocation?: string;
    bio?: string;
  };
}

export interface UserRecord {
  id: string;
  email: string;
  password?: string;
  firstName: string;
  lastName: string;
  role: 'CLIENT' | 'LAWYER' | 'ADMIN';
  phone?: string;
  profilePicture?: string;
  googleId?: string;
  isActive: boolean;
  isEmailVerified: boolean;
  createdAt: string;
  pendingRegistration?: PendingRegistrationData;
}

export interface LawyerRecord {
  id: string;
  userId?: string;
  name: string;
  specialization: string;
  barNumber: string;
  barLicenseNumber?: string;
  rating: number;
  experience: number;
  hourlyRate: number;
  officeLocation: string;
  isVerified: boolean;
  image: string;
  bio?: string;
  phone?: string;
  email?: string;
}

export interface AppointmentRecord {
  id: string;
  clientId: string;
  clientName: string;
  clientEmail?: string;
  lawyerId: string;
  lawyerName: string;
  lawyerEmail?: string;
  specialization: string;
  date: string;
  timeSlot: string;
  uptoDate?: string;
  uptoDays?: number;
  targetDeadline?: string;
  status: 'PENDING' | 'UPCOMING' | 'CONFIRMED' | 'COMPLETED' | 'CANCELLED' | 'REJECTED';
  fee: number;
  notes?: string;
  paymentMethod: 'KHALTI' | 'ESEWA' | 'CASH';
  paymentStatus: 'PAID' | 'PENDING';
  transactionUuid?: string;
  zoomMeetingUrl?: string;
  zoomMeetingId?: string;
  zoomPasscode?: string;
  scheduledDateTime?: string;
  completedAt?: string;
  completionNotes?: string;
  createdAt: string;
}

export interface DocumentRecord {
  id: string;
  userId: string;
  title: string;
  titleNepali?: string;
  category: 'Contracts' | 'Identity' | 'Court Forms' | 'Tax Docs' | 'Statutes';
  fileSize: string;
  status: 'VERIFIED' | 'ENCRYPTED' | 'DRAFT';
  updatedAt: string;
  contentSnippet?: string;
  downloadUrl?: string;
  folderType?: 'MY_VAULT' | 'SHARED' | 'TEMPLATES';
  sharedWith?: string[];
  isTemplate?: boolean;
  mimeType?: string;
  fileName?: string;
  textContent?: string;
}

export interface AiQueryRecord {
  id: string;
  userId?: string;
  question: string;
  response: string;
  citations: string[];
  confidenceScore: number;
  category: string;
  timestamp: string;
}

export interface ConversationRecord {
  id: string;
  clientId: string;
  lawyerId: string;
  clientName: string;
  lawyerName: string;
  appointmentId?: string;
  lastMessage?: string;
  lastMessageAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface MessageRecord {
  id: string;
  conversationId: string;
  senderId: string;
  senderName: string;
  senderRole: 'CLIENT' | 'LAWYER' | 'ADMIN';
  message: string;
  messageType: 'text' | 'image' | 'file';
  read: boolean;
  createdAt: string;
}

export interface NotificationRecord {
  id: string;
  userId: string;
  title: string;
  body: string;
  type: 'appointment' | 'message' | 'verification' | 'system';
  read: boolean;
  data?: Record<string, any>;
  createdAt: string;
}

export interface VerificationRequestRecord {
  id: string;
  lawyerId: string;
  lawyerName?: string;
  lawyerEmail?: string;
  status: 'PENDING' | 'APPROVED' | 'REJECTED';
  submittedAt: string;
  reviewedAt?: string;
  reviewedBy?: string;
  rejectionReason?: string;
  notes?: string;
  documents: VerificationDocument[];
}

export interface VerificationDocument {
  id: string;
  type: 'bar-license' | 'law-degree' | 'graduation-certificate' | 'other';
  title: string;
  filename: string;
  originalName: string;
  mimeType: string;
  size: number;
  url: string;
  storagePath: string;
  uploadedAt: string;
}

interface DatabaseSchema {
  users: UserRecord[];
  lawyers: LawyerRecord[];
  appointments: AppointmentRecord[];
  documents: DocumentRecord[];
  aiQueries: AiQueryRecord[];
  conversations: ConversationRecord[];
  messages: MessageRecord[];
  notifications: NotificationRecord[];
  verificationRequests: VerificationRequestRecord[];
}

const IS_VERCEL = Boolean(process.env.VERCEL);
const SEED_DB_FILE =
  [
    path.resolve(__dirname, '../../data/database.json'),
    path.resolve(__dirname, '../data/database.json'),
    path.resolve(process.cwd(), 'data/database.json'),
  ].find((p) => fs.existsSync(p)) || path.resolve(__dirname, '../../data/database.json');
const DB_DIR = IS_VERCEL ? '/tmp/nepaladvocate-data' : path.resolve(__dirname, '../../data');
const DB_FILE = path.join(DB_DIR, 'database.json');

const defaultHashedPassword = bcrypt.hashSync('password123', 10);

const SEED_DATA: DatabaseSchema = {
  users: [],
  lawyers: [],
  appointments: [],
  documents: [],
  aiQueries: [],
  conversations: [],
  messages: [],
  notifications: [],
  verificationRequests: [],
};

class Database {
  private data: DatabaseSchema;

  constructor() {
    this.ensureDirectory();
    this.data = this.loadDatabase();
  }

  private ensureDirectory() {
    try {
      if (!fs.existsSync(DB_DIR)) {
        fs.mkdirSync(DB_DIR, { recursive: true });
      }
      if (IS_VERCEL && !fs.existsSync(DB_FILE) && fs.existsSync(SEED_DB_FILE)) {
        fs.copyFileSync(SEED_DB_FILE, DB_FILE);
      }
    } catch (e) {
      console.error('Error initializing database directory:', e);
    }
  }

  private loadDatabase(): DatabaseSchema {
    try {
      if (fs.existsSync(DB_FILE)) {
        const raw = fs.readFileSync(DB_FILE, 'utf-8');
        const parsed = JSON.parse(raw);
        return {
          users: Array.isArray(parsed.users) ? parsed.users : [],
          lawyers: Array.isArray(parsed.lawyers) ? parsed.lawyers : [],
          appointments: Array.isArray(parsed.appointments) ? parsed.appointments : [],
          documents: Array.isArray(parsed.documents) ? parsed.documents : [],
          aiQueries: Array.isArray(parsed.aiQueries) ? parsed.aiQueries : [],
          conversations: Array.isArray(parsed.conversations) ? parsed.conversations : [],
          messages: Array.isArray(parsed.messages) ? parsed.messages : [],
          notifications: Array.isArray(parsed.notifications) ? parsed.notifications : [],
          verificationRequests: Array.isArray(parsed.verificationRequests) ? parsed.verificationRequests : [],
        };
      }
    } catch (e) {
      console.error('Error reading database file, resetting to seed data:', e);
    }
    const freshSeed: DatabaseSchema = JSON.parse(JSON.stringify(SEED_DATA));
    this.persist(freshSeed);
    return freshSeed;
  }

  private persist(dataToSave?: DatabaseSchema) {
    try {
      const data = dataToSave || this.data;
      fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2), 'utf-8');
    } catch (e) {
      console.error('Error writing to database file:', e);
    }
  }

  // Users
  get users(): UserRecord[] {
    this.data = this.loadDatabase();
    return this.data.users;
  }

  findUserByEmail(email: string): UserRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.users.find((u) => u.email.toLowerCase() === email.toLowerCase());
  }

  findUserById(id: string): UserRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.users.find((u) => u.id === id);
  }

  findUserByGoogleId(googleId: string): UserRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.users.find((u) => u.googleId === googleId);
  }

  createUser(user: UserRecord): UserRecord {
    this.data = this.loadDatabase();
    this.data.users.push(user);
    this.persist();
    return user;
  }

  updateUser(id: string, updates: Partial<UserRecord>): UserRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.users.findIndex((u) => u.id === id);
    if (idx === -1) return undefined;
    this.data.users[idx] = { ...this.data.users[idx], ...updates };
    this.persist();
    return this.data.users[idx];
  }

  // Lawyers
  get lawyers(): LawyerRecord[] {
    this.data = this.loadDatabase();
    return this.deduplicateLawyersList(this.data.lawyers);
  }

  private deduplicateLawyersList(list: LawyerRecord[]): LawyerRecord[] {
    const seen = new Map<string, LawyerRecord>();
    for (const lawyer of list) {
      if (!lawyer) continue;
      const key =
        (lawyer.userId && `uid:${lawyer.userId}`) ||
        (lawyer.email && `email:${lawyer.email.trim().toLowerCase()}`) ||
        `id:${lawyer.id}`;
      const existing = seen.get(key);
      if (!existing) {
        seen.set(key, lawyer);
      } else {
        seen.set(key, {
          ...existing,
          ...lawyer,
          isVerified: existing.isVerified || lawyer.isVerified,
          image:
            lawyer.image && !lawyer.image.includes('ui-avatars.com')
              ? lawyer.image
              : existing.image || lawyer.image,
        });
      }
    }
    return Array.from(seen.values());
  }

  findLawyerById(id: string): LawyerRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.lawyers.find((l) => l.id === id);
  }

  findLawyerByEmail(email: string): LawyerRecord | undefined {
    this.data = this.loadDatabase();
    const clean = email.trim().toLowerCase();
    return this.data.lawyers.find((l) => l.email?.trim().toLowerCase() === clean);
  }

  updateLawyer(id: string, updates: Partial<LawyerRecord>): LawyerRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.lawyers.findIndex((l) => l.id === id);
    if (idx === -1) return undefined;
    this.data.lawyers[idx] = { ...this.data.lawyers[idx], ...updates };
    this.persist();
    return this.data.lawyers[idx];
  }

  findLawyerByUserId(userId: string): LawyerRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.lawyers.find((l) => l.userId === userId || l.id === userId || l.id === `law_${userId}`);
  }

  removeLawyerByUserId(userId: string): void {
    this.data = this.loadDatabase();
    const before = this.data.lawyers.length;
    this.data.lawyers = this.data.lawyers.filter(
      (l) => l.userId !== userId && l.id !== userId && l.id !== `law_${userId}`
    );
    if (this.data.lawyers.length !== before) {
      this.persist();
    }
  }

  createLawyer(lawyer: LawyerRecord): LawyerRecord {
    this.data = this.loadDatabase();
    const cleanEmail = lawyer.email?.trim().toLowerCase();
    const existingIdx = this.data.lawyers.findIndex(
      (l) =>
        l.id === lawyer.id ||
        (lawyer.userId && (l.userId === lawyer.userId || l.id === `law_${lawyer.userId}`)) ||
        (cleanEmail && l.email?.trim().toLowerCase() === cleanEmail)
    );
    if (existingIdx !== -1) {
      const existing = this.data.lawyers[existingIdx];
      const merged: LawyerRecord = {
        ...existing,
        ...lawyer,
        id: existing.id || lawyer.id,
        isVerified: existing.isVerified || lawyer.isVerified,
      };
      this.data.lawyers[existingIdx] = merged;
      this.persist();
      return merged;
    }
    this.data.lawyers.push(lawyer);
    this.persist();
    return lawyer;
  }

  // Appointments
  get appointments(): AppointmentRecord[] {
    this.data = this.loadDatabase();
    return this.data.appointments;
  }

  findAppointmentsByUserId(userId: string): AppointmentRecord[] {
    this.data = this.loadDatabase();
    const user = this.findUserById(userId);
    const lawyer = this.findLawyerByUserId(userId);
    const lawyerId = lawyer?.id;

    return this.data.appointments.filter((a) => a.clientId === userId || a.lawyerId === userId || (lawyerId && a.lawyerId === lawyerId));
  }

  createAppointment(apt: AppointmentRecord): AppointmentRecord {
    this.data = this.loadDatabase();
    this.data.appointments.unshift(apt);
    this.persist();
    return apt;
  }

  findAppointmentById(id: string): AppointmentRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.appointments.find((a) => a.id === id);
  }

  updateAppointment(id: string, updates: Partial<AppointmentRecord>): AppointmentRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.appointments.findIndex((a) => a.id === id);
    if (idx === -1) return undefined;
    this.data.appointments[idx] = { ...this.data.appointments[idx], ...updates };
    this.persist();
    return this.data.appointments[idx];
  }

  deleteAppointment(id: string): boolean {
    this.data = this.loadDatabase();
    const prevLen = this.data.appointments.length;
    this.data.appointments = this.data.appointments.filter((a) => a.id !== id);
    if (this.data.appointments.length !== prevLen) {
      this.persist();
      return true;
    }
    return false;
  }

  // Verification Requests
  get verificationRequests(): VerificationRequestRecord[] {
    this.data = this.loadDatabase();
    return this.data.verificationRequests;
  }

  findVerificationRequestById(id: string): VerificationRequestRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.verificationRequests.find((v) => v.id === id);
  }

  findVerificationRequestsByLawyerId(lawyerId: string): VerificationRequestRecord[] {
    this.data = this.loadDatabase();
    return this.data.verificationRequests.filter((v) => v.lawyerId === lawyerId);
  }

  createVerificationRequest(req: VerificationRequestRecord): VerificationRequestRecord {
    this.data = this.loadDatabase();
    this.data.verificationRequests.push(req);
    this.persist();
    return req;
  }

  updateVerificationRequest(id: string, updates: Partial<VerificationRequestRecord>): VerificationRequestRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.verificationRequests.findIndex((v) => v.id === id);
    if (idx === -1) return undefined;
    this.data.verificationRequests[idx] = { ...this.data.verificationRequests[idx], ...updates };
    this.persist();
    return this.data.verificationRequests[idx];
  }

  // Conversations
  get conversations(): ConversationRecord[] {
    this.data = this.loadDatabase();
    return this.data.conversations;
  }

  findConversationById(id: string): ConversationRecord | undefined {
    this.data = this.loadDatabase();
    return this.data.conversations.find((c) => c.id === id);
  }

  findConversationsByUserId(userId: string): ConversationRecord[] {
    this.data = this.loadDatabase();
    const lawyer = this.findLawyerByUserId(userId);
    const lawyerId = lawyer?.id;
    return this.data.conversations.filter(
      (c) => c.clientId === userId || c.lawyerId === userId || (lawyerId && c.lawyerId === lawyerId)
    );
  }

  createConversation(conv: ConversationRecord): ConversationRecord {
    this.data = this.loadDatabase();
    this.data.conversations.unshift(conv);
    this.persist();
    return conv;
  }

  updateConversation(id: string, updates: Partial<ConversationRecord>): ConversationRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.conversations.findIndex((c) => c.id === id);
    if (idx === -1) return undefined;
    this.data.conversations[idx] = { ...this.data.conversations[idx], ...updates };
    this.persist();
    return this.data.conversations[idx];
  }

  // Messages
  get messages(): MessageRecord[] {
    this.data = this.loadDatabase();
    return this.data.messages;
  }

  findMessagesByConversationId(conversationId: string): MessageRecord[] {
    this.data = this.loadDatabase();
    return this.data.messages
      .filter((m) => m.conversationId === conversationId)
      .sort((a, b) => new Date(a.createdAt).getTime() - new Date(b.createdAt).getTime());
  }

  addMessage(msg: MessageRecord): MessageRecord {
    this.data = this.loadDatabase();
    this.data.messages.unshift(msg);
    this.persist();
    // Update conversation last message
    const convIdx = this.data.conversations.findIndex((c) => c.id === msg.conversationId);
    if (convIdx !== -1) {
      this.data.conversations[convIdx].lastMessage = msg.message;
      this.data.conversations[convIdx].lastMessageAt = msg.createdAt;
      this.persist();
    }
    return msg;
  }

  markMessagesRead(conversationId: string, readerId: string): void {
    this.data = this.loadDatabase();
    this.data.messages
      .filter((m) => m.conversationId === conversationId && m.senderId !== readerId && !m.read)
      .forEach((m) => {
        m.read = true;
      });
    this.persist();
  }

  // Notifications
  get notifications(): NotificationRecord[] {
    this.data = this.loadDatabase();
    return this.data.notifications;
  }

  findNotificationsByUserId(userId: string): NotificationRecord[] {
    this.data = this.loadDatabase();
    return this.data.notifications
      .filter((n) => n.userId === userId)
      .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());
  }

  createNotification(notif: NotificationRecord): NotificationRecord {
    this.data = this.loadDatabase();
    this.data.notifications.unshift(notif);
    this.persist();
    return notif;
  }

  markNotificationRead(id: string): NotificationRecord | undefined {
    this.data = this.loadDatabase();
    const idx = this.data.notifications.findIndex((n) => n.id === id);
    if (idx === -1) return undefined;
    this.data.notifications[idx].read = true;
    this.persist();
    return this.data.notifications[idx];
  }

  markAllNotificationsRead(userId: string): void {
    this.data = this.loadDatabase();
    this.data.notifications
      .filter((n) => n.userId === userId && !n.read)
      .forEach((n) => {
        n.read = true;
      });
    this.persist();
  }

  // Documents
  get documents(): DocumentRecord[] {
    this.data = this.loadDatabase();
    return this.data.documents;
  }

  findDocumentsByUserId(userId: string): DocumentRecord[] {
    this.data = this.loadDatabase();
    const user = this.findUserById(userId);
    return this.data.documents.filter(
      (d) =>
        d.userId === userId ||
        (user?.email && (d as any).userEmail === user.email)
    );
  }

  createDocument(doc: DocumentRecord): DocumentRecord {
    this.data = this.loadDatabase();
    this.data.documents.unshift(doc);
    this.persist();
    return doc;
  }

  // AI Queries
  get aiQueries(): AiQueryRecord[] {
    this.data = this.loadDatabase();
    return this.data.aiQueries;
  }

  logAiQuery(q: AiQueryRecord): AiQueryRecord {
    this.data = this.loadDatabase();
    this.data.aiQueries.unshift(q);
    this.persist();
    return q;
  }
}

export const db = new Database();
