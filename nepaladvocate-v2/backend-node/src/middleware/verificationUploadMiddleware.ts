import multer from 'multer';
import path from 'path';
import fs from 'fs';

const uploadDir = process.env.VERCEL
  ? '/tmp/nepaladvocate-uploads/verification'
  : path.resolve(__dirname, '../../uploads/verification');
try {
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }
} catch {}

const ALLOWED_MIME_TYPES = [
  'application/pdf',
  'image/jpeg',
  'image/png',
  'image/jpg',
  'image/webp',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
];

const fileFilter = (req: Express.Request, file: Express.Multer.File, cb: multer.FileFilterCallback) => {
  if (!ALLOWED_MIME_TYPES.includes(file.mimetype)) {
    return cb(new Error('Invalid file type. Only PDF, JPG, PNG, WEBP, DOC, and DOCX files are allowed.'));
  }
  cb(null, true);
};

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = `${Date.now()}_${Math.round(Math.random() * 1e9)}`;
    const ext = path.extname(file.originalname);
    cb(null, `cred_${uniqueSuffix}${ext}`);
  },
});

export const verificationDocumentUpload = multer({
  storage,
  limits: {
    fileSize: 10 * 1024 * 1024, // 10 MB per document
  },
  fileFilter,
});

export default verificationDocumentUpload;
