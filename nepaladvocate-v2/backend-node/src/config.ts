import dotenv from 'dotenv';
import fs from 'fs';
import path from 'path';
import { initializeApp, getApps, cert as adminCert } from 'firebase-admin/app';
import { getAuth as getAdminAuth } from 'firebase-admin/auth';
import type { App as AdminApp } from 'firebase-admin/app';
import type { Auth as AdminAuth } from 'firebase-admin/auth';

dotenv.config({ override: true });

let googleClientId = process.env.GOOGLE_CLIENT_ID || '';
let googleClientSecret = process.env.GOOGLE_CLIENT_SECRET || '';

try {
  // Check if any client_secret json file exists in backend root directory
  const backendDir = path.resolve(__dirname, '..');
  const files = fs.readdirSync(backendDir);
  const secretFile = files.find(f => f.startsWith('client_secret_') && f.endsWith('.json'));
  if (secretFile) {
    const raw = JSON.parse(fs.readFileSync(path.join(backendDir, secretFile), 'utf8'));
    if (raw.web) {
      googleClientId = raw.web.client_id || googleClientId;
      googleClientSecret = raw.web.client_secret || googleClientSecret;
    } else if (raw.installed) {
      googleClientId = raw.installed.client_id || googleClientId;
      googleClientSecret = raw.installed.client_secret || googleClientSecret;
    }
  }
} catch (e) {
  // Graceful fallback to env config
}

// Initialize Firebase Admin SDK (for verifying Firebase ID tokens from mobile clients)
let firebaseAdminApp: AdminApp | null = null;
let firebaseAdminAuth: AdminAuth | null = null;
try {
  const existingApps = getApps();
  if (existingApps.length > 0) {
    firebaseAdminApp = existingApps[0];
  } else {
    const serviceAccountPath = path.resolve(__dirname, '..', 'firebase-service-account.json');
    if (fs.existsSync(serviceAccountPath)) {
      firebaseAdminApp = initializeApp({
        credential: adminCert(serviceAccountPath),
        projectId: process.env.FIREBASE_PROJECT_ID || 'lawyer-cfee5',
      });
    } else {
      // Initialize with project ID only (token verification will use Google's public certs)
      firebaseAdminApp = initializeApp({
        projectId: process.env.FIREBASE_PROJECT_ID || 'lawyer-cfee5',
      });
    }
  }
  firebaseAdminAuth = getAdminAuth(firebaseAdminApp);
} catch (e) {
  console.warn('Firebase Admin SDK initialization skipped:', e instanceof Error ? e.message : String(e));
}

export const config = {
  port: parseInt(process.env.PORT || '3000', 10),
  nodeEnv: process.env.NODE_ENV || 'development',
  jwtSecret: process.env.JWT_SECRET || 'nepal_advocate_jwt_super_secret_key_2026',
  jwtExpiresIn: '7d',
  googleClientId,
  googleClientSecret,
  corsOrigin: process.env.CORS_ORIGIN || '*',
  // Firebase configuration
  firebase: {
    apiKey: process.env.FIREBASE_API_KEY || 'AIzaSyBxNcvk5ehXNtlbGKQLCRDTyQUic_Ielpo',
    authDomain: process.env.FIREBASE_AUTH_DOMAIN || 'lawyer-cfee5.firebaseapp.com',
    databaseURL: process.env.FIREBASE_DATABASE_URL || 'https://lawyer-cfee5-default-rtdb.asia-southeast1.firebasedatabase.app',
    projectId: process.env.FIREBASE_PROJECT_ID || 'lawyer-cfee5',
    storageBucket: process.env.FIREBASE_STORAGE_BUCKET || 'lawyer-cfee5.firebasestorage.app',
    messagingSenderId: process.env.FIREBASE_MESSAGING_SENDER_ID || '46441516715',
    appId: process.env.FIREBASE_APP_ID || '1:46441516715:web:3f4ed5dad89c7031ec31ee',
  },
  // Sujal AI / Ollama & Universal Legal Engine configuration
  ollama: {
    modelName: process.env.OLLAMA_MODEL_NAME || 'sujal:latest',
    complexModelName: process.env.OLLAMA_COMPLEX_MODEL_NAME || 'gemma3:4b',
    baseUrl: process.env.OLLAMA_URL || 'http://127.0.0.1:11434',
    pythonEngineUrl: process.env.SUJAL_AI_ENGINE_URL || 'http://127.0.0.1:8000',
  },
  // Optional 100% Free Cloud LLM Keys (no credit card required: Groq / Google AI Studio)
  cloudLlm: {
    groqApiKey: process.env.GROQ_API_KEY || '',
    groqModel: process.env.GROQ_MODEL || 'openai/gpt-oss-120b',
    geminiApiKey: process.env.GEMINI_API_KEY || '',
    geminiModel: process.env.GEMINI_MODEL || 'gemini-2.5-flash',
  },
  // eSewa Testing API configuration (Official eSewa ePay v2: https://developer.esewa.com.np/pages/Epay)
  esewa: {
    productCode: process.env.ESEWA_PRODUCT_CODE || 'EPAYTEST',
    secretKey: process.env.ESEWA_SECRET_KEY || '8gBm/:&EnhH.1/q',
    paymentUrl: process.env.ESEWA_PAYMENT_URL || 'https://rc-epay.esewa.com.np/api/epay/main/v2/form',
    verifyUrl: process.env.ESEWA_VERIFY_URL || 'https://rc-epay.esewa.com.np/api/epay/transaction/status/',
  },
  // Email configuration for OTP and notifications
  email: {
    host: process.env.EMAIL_HOST || 'smtp.gmail.com',
    port: parseInt(process.env.EMAIL_PORT || '587', 10),
    secure: process.env.EMAIL_SECURE === 'true',
    user: process.env.EMAIL_USER || '',
    pass: process.env.EMAIL_PASS || '',
    from: process.env.EMAIL_FROM || 'noreply@nepaladvocate.com',
    fromName: process.env.EMAIL_FROM_NAME || 'NepalAdvocate',
  },
};

export { firebaseAdminApp, firebaseAdminAuth };
