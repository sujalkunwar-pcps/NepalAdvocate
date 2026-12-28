import multer from 'multer';
import path from 'path';
import fs from 'fs';

const uploadDir = process.env.VERCEL
  ? '/tmp/nepaladvocate-uploads'
  : path.resolve(__dirname, '../../uploads');
try {
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }
} catch {}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = `${Date.now()}_${Math.round(Math.random() * 1e9)}`;
    const ext = path.extname(file.originalname);
    cb(null, `vault_${uniqueSuffix}${ext}`);
  },
});

export const documentUpload = multer({
  storage,
  limits: {
    fileSize: 25 * 1024 * 1024, // 25 MB free upload allowance
  },
});

export default documentUpload;
