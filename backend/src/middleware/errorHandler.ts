import { Request, Response, NextFunction } from 'express';

export const errorHandler = (err: any, req: Request, res: Response, next: NextFunction) => {
  console.error('Unhandled Server Error:', err);

  let status = err.status || err.statusCode || 500;
  let message = err.message || 'Internal Server Error';

  if (err.name === 'MulterError') {
    status = err.code === 'LIMIT_FILE_SIZE' ? 413 : 400;
  } else if (err.type === 'entity.parse.failed') {
    status = 400;
    message = 'Invalid JSON payload.';
  } else if (typeof message === 'string' && message.startsWith('Invalid file type')) {
    status = 400;
  }

  res.status(status).json({
    success: false,
    message,
    errors: err.errors || undefined,
  });
};
