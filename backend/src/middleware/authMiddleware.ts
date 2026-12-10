import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { config } from '../config';
import { db, UserRecord } from '../models/db';

export interface AuthenticatedRequest extends Request {
  user?: UserRecord;
}

export const authenticateToken = (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No authentication token provided.',
    });
  }

  try {
    const decoded = jwt.verify(token, config.jwtSecret) as { id: string; email: string; role: string };
    const user = db.findUserById(decoded.id);
    if (user) {
      req.user = user;
      return next();
    }

    return res.status(401).json({
      success: false,
      message: 'Invalid token: User no longer exists.',
    });
  } catch (error) {
    // Invalid token — do NOT grant access via weak token prefixes
    return res.status(403).json({
      success: false,
      message: 'Invalid or expired authentication token.',
    });
  }
};

export const requireRole = (roles: Array<'CLIENT' | 'LAWYER' | 'ADMIN'>) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: 'Forbidden. You do not have permissions for this action.',
      });
    }
    next();
  };
};
