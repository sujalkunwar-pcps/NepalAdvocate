// NepalAdvocate Backend API Server
import express from 'express';
import cors from 'cors';
import fs from 'fs';
import path from 'path';
import { config } from './config';
import authRoutes from './routes/authRoutes';
import lawyerRoutes from './routes/lawyerRoutes';
import appointmentRoutes from './routes/appointmentRoutes';
import documentRoutes from './routes/documentRoutes';
import aiRoutes from './routes/aiRoutes';
import dashboardRoutes from './routes/dashboardRoutes';
import verificationRoutes from './routes/verificationRoutes';
import chatRoutes from './routes/chatRoutes';
import messageRoutes from './routes/messageRoutes';
import notificationRoutes from './routes/notificationRoutes';
import { errorHandler } from './middleware/errorHandler';

const app = express();

// Middleware
app.use(cors({ origin: config.corsOrigin, credentials: true }));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));
const uploadsRoot = process.env.VERCEL
  ? '/tmp/nepaladvocate-uploads'
  : path.resolve(__dirname, '../uploads');
app.use('/uploads', express.static(uploadsRoot));
app.use('/uploads/verification', express.static(path.join(uploadsRoot, 'verification')));
const publicDir =
  [path.resolve(__dirname, '../public'), path.resolve(process.cwd(), 'public')].find((p) =>
    fs.existsSync(p)
  ) || path.resolve(__dirname, '../public');
if (fs.existsSync(publicDir)) {
  app.use(express.static(publicDir));
}

// OAuth Redirection Routes - Complete HTML document delivery
app.get(['/oauth-callback', '/oauth-redirect', '/redirect.html'], (req, res) => {
  res.sendFile(path.join(publicDir, 'oauth-redirect.html'));
});

// Request Logging
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    console.log(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl} ${res.statusCode} - ${duration}ms`);
  });
  next();
});

// Root status endpoint
app.get('/', (_req, res) => {
  res.json({
    status: 'online',
    system: 'NepalAdvocate REST API',
    version: '1.0.0',
    health: '/api/health',
  });
});

// Health Check
app.get('/api/health', (req, res) => {
  res.json({
    status: 'online',
    system: 'NepalAdvocate REST API',
    version: '1.0.0',
    timestamp: new Date().toISOString(),
  });
});

import paymentRoutes from './routes/paymentRoutes';
import adminRoutes from './routes/adminRoutes';

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/verification', verificationRoutes);
app.use('/api/lawyers', lawyerRoutes);
app.use('/api/appointments', appointmentRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/messages', messageRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/documents', documentRoutes);
app.use('/api/ai', aiRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/profile/dashboard', dashboardRoutes);

// Fallback 404
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: `API Route not found: ${req.method} ${req.originalUrl}`,
  });
});

// Global Error Handler
app.use(errorHandler);

const PORT = config.port;

if (!process.env.VERCEL && require.main === module) {
  app.listen(PORT, () => {
    console.log(`=======================================================`);
    console.log(`🇳🇵 NepalAdvocate Backend Server Online`);
    console.log(`🚀 Port: ${PORT}`);
    console.log(`📡 URL: http://localhost:${PORT}`);
    console.log(`🩺 Health: http://localhost:${PORT}/api/health`);
    console.log(`🔑 Auth Endpoints:`);
    console.log(`   POST /api/auth/register`);
    console.log(`   POST /api/auth/login`);
    console.log(`   POST /api/auth/google`);
    console.log(`   GET  /api/auth/me`);
    console.log(`⚖️ Core Services:`);
    console.log(`   GET  /api/lawyers`);
    console.log(`   POST /api/appointments`);
    console.log(`   GET  /api/documents`);
    console.log(`   POST /api/ai/query`);
    console.log(`   GET  /api/profile/dashboard`);
    console.log(`=======================================================`);
  });
}

export default app;
