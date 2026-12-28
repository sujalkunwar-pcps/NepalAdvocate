import { Response } from 'express';
import { SujalAiService } from '../services/sujalAiService';
import { config } from '../config';
import { db } from '../models/db';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const MAX_QUESTION_LENGTH = 8000;

function resolveConversationId(req: AuthenticatedRequest, rawConvId: unknown): string | undefined {
  if (typeof rawConvId === 'string' && rawConvId.trim()) {
    return rawConvId.trim();
  }
  if (req.user?.id) {
    return `user_${req.user.id}`;
  }
  return undefined;
}

export const askLegalAi = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const rawQuestion = req.body.question || req.body.query;
    const { language, conversationId } = req.body;

    if (!rawQuestion || typeof rawQuestion !== 'string' || !rawQuestion.trim()) {
      return res.status(400).json({
        success: false,
        message: 'A valid question is required for legal analysis.',
      });
    }

    const question = rawQuestion.trim();
    if (question.length > MAX_QUESTION_LENGTH) {
      return res.status(400).json({
        success: false,
        message: `Question exceeds maximum length of ${MAX_QUESTION_LENGTH} characters.`,
      });
    }

    const effectiveLang = typeof language === 'string' && language.trim() ? language.trim() : 'auto';
    const effectiveConvId = resolveConversationId(req, conversationId);

    const aiResult = await SujalAiService.query(question, effectiveLang, effectiveConvId);

    // Persist query log for audits
    const logEntry = {
      id: `ai_${Date.now()}`,
      userId: req.user?.id,
      question,
      response: aiResult.answer,
      citations: aiResult.citations,
      confidenceScore: aiResult.confidenceScore,
      category: aiResult.category,
      timestamp: new Date().toISOString(),
    };
    db.logAiQuery(logEntry);

    return res.json({
      success: true,
      data: {
        id: logEntry.id,
        answer: aiResult.answer,
        citations: aiResult.citations,
        confidenceScore: aiResult.confidenceScore,
        category: aiResult.category,
        modelUsed: aiResult.modelUsed,
        disclaimer: aiResult.disclaimer,
        languageMode: aiResult.languageMode,
        legalDomains: aiResult.legalDomains,
        isMultiDomain: aiResult.isMultiDomain,
        verifiedSources: aiResult.verifiedSources,
        retrievalQuality: aiResult.retrievalQuality,
        verificationPassed: aiResult.verificationPassed,
        missingFacts: aiResult.missingFacts,
        conversationId: effectiveConvId,
        searchQueries: aiResult.searchQueries,
        retrievalLog: aiResult.retrievalLog,
        excludedChunks: aiResult.excludedChunks,
        citationProvenance: aiResult.citationProvenance,
        contextPreview: aiResult.contextPreview,
      },
    });
  } catch (error: any) {
    console.error('[NepalAdvocate AI Controller Error]:', error);
    return res.status(500).json({
      success: false,
      message: error.message || 'Error processing AI query.',
    });
  }
};

export const streamLegalAi = async (req: AuthenticatedRequest, res: Response) => {
  try {
    const rawQuestion = req.body.question || req.body.query;
    const { language, conversationId } = req.body;

    if (!rawQuestion || typeof rawQuestion !== 'string' || !rawQuestion.trim()) {
      return res.status(400).json({
        success: false,
        message: 'A valid question is required for legal analysis.',
      });
    }

    const question = rawQuestion.trim();
    if (question.length > MAX_QUESTION_LENGTH) {
      return res.status(400).json({
        success: false,
        message: `Question exceeds maximum length of ${MAX_QUESTION_LENGTH} characters.`,
      });
    }

    const effectiveLang = typeof language === 'string' && language.trim() ? language.trim() : 'auto';
    const effectiveConvId = resolveConversationId(req, conversationId);

    res.setHeader('Content-Type', 'text/event-stream');
    res.setHeader('Cache-Control', 'no-cache');
    res.setHeader('Connection', 'keep-alive');

    const pythonUrl = config.ollama.pythonEngineUrl;
    if (pythonUrl) {
      try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 15000);
        const upstream = await fetch(`${pythonUrl}/api/v1/query/stream`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          signal: controller.signal,
          body: JSON.stringify({
            question,
            language: effectiveLang,
            conversation_id: effectiveConvId || null,
          }),
        });
        clearTimeout(timeoutId);

        if (upstream.ok && upstream.body) {
          const reader = upstream.body.getReader();
          const decoder = new TextDecoder();
          while (true) {
            const { done, value } = await reader.read();
            if (done) break;
            res.write(decoder.decode(value, { stream: true }));
          }
          return res.end();
        }
      } catch {}
    }

    const aiResult = await SujalAiService.query(question, effectiveLang, effectiveConvId);
    db.logAiQuery({
      id: `ai_${Date.now()}`,
      userId: req.user?.id,
      question,
      response: aiResult.answer,
      citations: aiResult.citations,
      confidenceScore: aiResult.confidenceScore,
      category: aiResult.category,
      timestamp: new Date().toISOString(),
    });

    res.write(`data: ${JSON.stringify({ type: 'token', content: aiResult.answer })}\n\n`);
    res.write(
      `data: ${JSON.stringify({
        type: 'done',
        citations: aiResult.citations,
        category: aiResult.category,
        disclaimer: aiResult.disclaimer,
        confidenceScore: aiResult.confidenceScore,
        modelUsed: aiResult.modelUsed,
        languageMode: aiResult.languageMode,
        legalDomains: aiResult.legalDomains,
        isMultiDomain: aiResult.isMultiDomain,
        verificationPassed: aiResult.verificationPassed,
        missingFacts: aiResult.missingFacts,
        conversationId: effectiveConvId,
      })}\n\n`
    );
    return res.end();
  } catch (error: any) {
    if (!res.headersSent) {
      return res.status(500).json({
        success: false,
        message: error.message || 'Streaming error',
      });
    }
    res.write(`data: ${JSON.stringify({ type: 'error', message: error.message || 'Streaming error' })}\n\n`);
    return res.end();
  }
};

export const resetLegalAiSession = async (req: AuthenticatedRequest, res: Response) => {
  const effectiveConvId = resolveConversationId(req, req.body?.conversationId);
  if (effectiveConvId) {
    await SujalAiService.resetSession(effectiveConvId);
  }
  return res.json({ success: true, conversationId: effectiveConvId });
};
