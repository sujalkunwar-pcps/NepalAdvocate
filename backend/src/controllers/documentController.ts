import { Response } from 'express';
import { db, DocumentRecord } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { config } from '../config';

export const getMyDocuments = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const user = req.user!;
    const { folder } = req.query;

    let userDocs = db.documents.filter(
      (d) => d.userId === user.id || (d.sharedWith && d.sharedWith.includes(user.id)) || d.isTemplate || d.folderType === 'TEMPLATES'
    );

    if (folder) {
      userDocs = userDocs.filter((d) => d.folderType === folder);
    }

    return res.json({
      success: true,
      data: userDocs,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve documents.',
    });
  }
};

export const getTemplates = async (_req: AuthenticatedRequest, res: Response) => {
  try {
    const templates = db.documents.filter((d) => d.isTemplate || d.folderType === 'TEMPLATES');
    return res.json({
      success: true,
      data: templates,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve templates.',
    });
  }
};

export const createDocument = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const { title, titleNepali, category, contentSnippet, fileSize, downloadUrl, folderType, sharedWith, isTemplate, mimeType, fileName, textContent } = req.body;
    const user = req.user!;

    if (!title) {
      return res.status(400).json({
        success: false,
        message: 'Document title is required.',
      });
    }

    const determinedFolder = folderType || (isTemplate ? 'TEMPLATES' : 'MY_VAULT');

    const newDoc: DocumentRecord = {
      id: `doc_${Date.now()}`,
      userId: user.id,
      title,
      titleNepali,
      category: category || 'Contracts',
      fileSize: fileSize || '1.2 MB',
      status: 'VERIFIED',
      updatedAt: 'Today',
      contentSnippet: contentSnippet || 'Secure client uploaded document stored in Legal Vault.',
      downloadUrl: downloadUrl || '',
      folderType: determinedFolder,
      sharedWith: Array.isArray(sharedWith) ? sharedWith : undefined,
      isTemplate: !!isTemplate || determinedFolder === 'TEMPLATES',
      mimeType,
      fileName,
      textContent,
    };

    db.createDocument(newDoc);

    return res.status(201).json({
      success: true,
      message: 'Document successfully saved to Legal Vault.',
      data: newDoc,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to save document.',
    });
  }
};

export const uploadDocumentFile = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const file = req.file;
    const { title, category, contentSnippet, folderType, sharedWith, isTemplate, textContent } = req.body;
    const user = req.user!;

    if (!file) {
      return res.status(400).json({
        success: false,
        message: 'No file received for upload.',
      });
    }

    const sizeInMb = (file.size / (1024 * 1024)).toFixed(1);
    const fileSizeFormatted = parseFloat(sizeInMb) < 0.1 ? `${Math.max(1, Math.round(file.size / 1024))} KB` : `${sizeInMb} MB`;
    const baseUrl = `${req.protocol}://${req.get('host') || `localhost:${config.port}`}`;
    const downloadUrl = `${baseUrl}/uploads/${file.filename}`;
    const determinedFolder = folderType || (isTemplate ? 'TEMPLATES' : 'MY_VAULT');

    const newDoc: DocumentRecord = {
      id: `doc_${Date.now()}`,
      userId: user.id,
      title: title || file.originalname,
      category: category || 'Contracts',
      fileSize: fileSizeFormatted,
      status: 'VERIFIED',
      updatedAt: 'Today',
      contentSnippet: contentSnippet || `Offline file "${file.originalname}" backed up online in Legal Vault.`,
      downloadUrl,
      folderType: determinedFolder,
      sharedWith: sharedWith ? (Array.isArray(sharedWith) ? sharedWith : [sharedWith]) : undefined,
      isTemplate: isTemplate === 'true' || isTemplate === true || determinedFolder === 'TEMPLATES',
      mimeType: file.mimetype,
      fileName: file.originalname,
      textContent: typeof textContent === 'string' ? textContent : undefined,
    };

    db.createDocument(newDoc);

    return res.status(201).json({
      success: true,
      message: 'Document uploaded online successfully to Legal Vault.',
      data: newDoc,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to upload document.',
    });
  }
};
