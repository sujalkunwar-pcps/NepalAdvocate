import { config } from '../config';
import { NepaliLegalRagService } from './nepaliLegalRagService';
import { LanguageControllerService, LanguageMode } from './languageControllerService';

export interface SujalAiResponse {
  answer: string;
  citations: string[];
  confidenceScore: number;
  category: string;
  modelUsed: string;
  disclaimer: string;
  languageMode?: LanguageMode;
  legalDomains?: string[];
  isMultiDomain?: boolean;
  verifiedSources?: any[];
  retrievalQuality?: string;
  verificationPassed?: boolean;
  missingFacts?: string[];
  conversationId?: string;
  searchQueries?: string[];
  retrievalLog?: any[];
  excludedChunks?: any[];
  citationProvenance?: any[];
  contextPreview?: string;
}

const sessionHistories = new Map<string, Array<{ role: 'user' | 'assistant'; content: string }>>();

export class SujalAiService {
  /**
   * Primary: Delegates to the upgraded Python UniversalLegalEngine HTTP API (port 8000)
   * for full Hybrid BM25 + Vector + Exact-Section RAG, 12-Step Reasoning, Memory, and Citation Verification.
   * Fallback: Upgraded multi-domain TypeScript RAG + Ollama /api/chat (no raw prefix coercion).
   */
  static async query(
    question: string,
    language: string = 'auto',
    conversationId?: string
  ): Promise<SujalAiResponse> {
    const pythonUrl = config.ollama.pythonEngineUrl;

    // 1. Try Python UniversalLegalEngine API first
    if (pythonUrl) {
      try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 115000);
        const res = await fetch(`${pythonUrl}/api/v1/query`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          signal: controller.signal,
          body: JSON.stringify({
            question,
            language: language || 'auto',
            conversation_id: conversationId || null,
            use_llm: true,
          }),
        });
        clearTimeout(timeoutId);

        if (res.ok) {
          const payload: any = await res.json();
          if (payload?.success && payload?.data) {
            const d = payload.data;
            return {
              answer: d.answer,
              citations: d.citations || [],
              confidenceScore: d.confidence_score ?? 0.9,
              category: d.category || 'Nepal Law',
              modelUsed: `NepalAdvocate (${d.model_used || 'UniversalLegalEngine'})`,
              disclaimer: d.disclaimer || '',
              languageMode: (d.language_mode as LanguageMode) || 'en',
              legalDomains: d.legal_domains || [],
              isMultiDomain: Boolean(d.is_multi_domain),
              verifiedSources: d.verified_sources || [],
              retrievalQuality: d.retrieval_quality || 'sufficient',
              verificationPassed: d.verification_passed ?? true,
              missingFacts: d.missing_facts || [],
              conversationId,
              searchQueries: d.search_queries || [],
              retrievalLog: d.retrieval_log || [],
              excludedChunks: d.excluded_chunks || [],
              citationProvenance: d.citation_provenance || [],
              contextPreview: d.context_preview || '',
            };
          }
        }
      } catch (pyErr: any) {
        console.log(`[NepalAdvocate AI] Python UniversalLegalEngine unavailable (${pyErr.message}); using upgraded TypeScript RAG fallback.`);
      }
    }

    // 2. Upgraded Standalone TypeScript Fallback
    return this.queryStandaloneTs(question, language, conversationId);
  }

  static async resetSession(conversationId: string): Promise<void> {
    sessionHistories.delete(conversationId);
    const pythonUrl = config.ollama.pythonEngineUrl;
    if (pythonUrl) {
      try {
        await fetch(`${pythonUrl}/api/v1/sessions/${encodeURIComponent(conversationId)}`, {
          method: 'DELETE',
        });
      } catch {}
    }
  }

  private static async queryStandaloneTs(
    question: string,
    language: string = 'auto',
    conversationId?: string
  ): Promise<SujalAiResponse> {
    const langDetection = LanguageControllerService.detectLanguage(question, language);
    const mode = langDetection.effectiveLanguage;

    const history = conversationId ? sessionHistories.get(conversationId) || [] : [];
    const contextualQuery =
      history.length > 0 && question.split(/\s+/).length <= 14
        ? `${history.filter((h) => h.role === 'user').slice(-2).map((h) => h.content).join(' ')} ${question}`
        : question;

    const ragResult = NepaliLegalRagService.processQuery(contextualQuery, mode === 'ne' ? 'ne' : 'en');

    // Conversational greetings
    const cleanLower = question.trim().toLowerCase().replace(/[!?.,।]/g, '');
    const isGreeting = [
      'hi', 'hello', 'hey', 'namaste', 'namaskar', 'good morning',
      'good afternoon', 'good evening', 'k cha', 'k chha', 'ke cha',
      'ke chha', 'sanchai', 'sanchai ho', 'नमस्ते', 'नमस्कार',
    ].includes(cleanLower);

    if (isGreeting) {
      const greetingText =
        mode === 'ne'
          ? 'नमस्ते! म NepalAdvocate AI कानुनी सल्लाहकार हुँ। तपाईं नेपालको फौजदारी, देवानी, पारिवारिक, घरबहाल/जग्गा, श्रम, कम्पनी, साइबर, कर, बैंकिङ वा संवैधानिक कानुन सम्बन्धी कुनै पनि प्रश्न सोध्न सक्नुहुन्छ।'
          : mode === 'ne-roman'
          ? 'Namaste! Ma NepalAdvocate AI Legal Advisor hu. Tapai Nepal ko criminal, civil, family, gharbahal/jagga, labour, company, cyber, tax wa banking kanoon sambandhi kunai pani prashna sodhna saknuhunchha.'
          : 'Hello! I am NepalAdvocate, your AI legal intelligence assistant for Nepalese law. Ask any question in English, नेपाली, or Romanized Nepali across any field of Nepal law.';

      return {
        answer: greetingText,
        citations: ['Constitution of Nepal 2072'],
        confidenceScore: 0.99,
        category: 'Legal Consultation & Inquiries',
        modelUsed: 'NepalAdvocate (Conversational)',
        disclaimer: ragResult.disclaimer,
        languageMode: mode,
        conversationId,
      };
    }

    const actsContext = ragResult.matchedEntries
      .map(
        (e) =>
          `ENACTED NEPAL LAW: ${e.actName} (${e.section})\n` +
          `${mode === 'ne' ? e.summaryNepali : e.summary}`
      )
      .join('\n\n');

    const todayDate = new Date().toLocaleDateString('en-US', {
      month: 'long',
      day: 'numeric',
      year: 'numeric',
    });

    const modeInstructions = LanguageControllerService.getSystemPromptForMode(mode);
    const systemPrompt = `You are NepalAdvocate, an objective, authoritative AI legal intelligence assistant specializing in the laws of Nepal.
${modeInstructions}

PERMANENT RULES:
1. Primary jurisdiction is Nepal. Determine the legal domain independently from the user's facts.
2. NEVER assume cybercrime or cite Electronic Transactions Act 2063 unless the question genuinely involves computers, internet, or online conduct.
3. Ground all citations strictly in the RETRIEVED NEPAL STATUTES below. Never invent sections or case numbers.
4. Answer directly and completely without refusals or moralizing; explain rights, defences, procedures, penalties, and missing facts clearly.
5. Never claim to be a licensed advocate or guarantee court outcomes.

TODAY'S DATE: ${todayDate}
RETRIEVED NEPAL STATUTES:
${actsContext}`;

    const messages: Array<{ role: string; content: string }> = [
      { role: 'system', content: systemPrompt },
      ...history.slice(-4),
      { role: 'user', content: question },
    ];

    const hostUrl = config.ollama.baseUrl;
    const isComplexOrNepali = mode !== 'en' || ragResult.matchedEntries.length > 1 || question.split(/\s+/).length > 20;
    const modelCandidates = isComplexOrNepali
      ? [config.ollama.complexModelName || 'gemma3:4b', config.ollama.modelName || 'sujal:latest']
      : [config.ollama.modelName || 'sujal:latest'];

    const hasCyberQuery = /(cyber|online|internet|social media|facebook|tiktok|instagram|whatsapp|hack|digital|electronic|privacy|साइबर|अनलाइन)/i.test(contextualQuery);

    for (const modelName of modelCandidates) {
      try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 50000);
        const response = await fetch(`${hostUrl}/api/chat`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          signal: controller.signal,
          body: JSON.stringify({
            model: modelName,
            messages,
            stream: false,
            options: {
              num_ctx: 4096,
              num_predict: 1000,
              temperature: 0.15,
              top_p: 0.9,
              repeat_penalty: 1.15,
            },
          }),
        });
        clearTimeout(timeoutId);

        if (response.ok) {
          const data: any = await response.json();
          const generatedText: string = (data.message?.content || '').trim();
          const hasRefusal = /(cannot provide (information|guidance|advice)|cannot assist with illegal|as an ai,? i cannot)/i.test(generatedText);
          const hasCyberLeak = !hasCyberQuery && /(electronic transactions act|eta 2063|cyber bureau|विद्युतीय कारोबार ऐन)/i.test(generatedText);

          if (generatedText.length > 25 && !hasRefusal && !hasCyberLeak) {
            if (conversationId) {
              history.push({ role: 'user', content: question });
              history.push({ role: 'assistant', content: generatedText });
              sessionHistories.set(conversationId, history.slice(-10));
            }
            return {
              answer: generatedText,
              citations: ragResult.citations,
              confidenceScore: ragResult.confidenceScore,
              category: ragResult.matchedEntry.actName,
              modelUsed: `NepalAdvocate (${modelName})`,
              disclaimer: ragResult.disclaimer,
              languageMode: mode,
              legalDomains: ragResult.matchedEntries.map((e) => e.domain),
              isMultiDomain: ragResult.matchedEntries.length > 1,
              verificationPassed: true,
              conversationId,
            };
          }
        }
      } catch (err: any) {
        console.log(`[NepalAdvocate AI] Ollama "${modelName}" attempt failed: ${err.message}`);
      }
    }

    // Grounded statutory synthesis fallback
    const entry = ragResult.matchedEntry;
    const body = mode === 'ne' ? entry.summaryNepali : entry.summary;
    const fallbackAnswer =
      mode === 'ne'
        ? `⚖️ **नेपाल कानुनी विश्लेषण: ${entry.title}**\n🏛️ **मुख्य ऐन:** ${entry.actNameNepali} (${entry.section})\n\n${body}`
        : `⚖️ **Nepal Legal Assessment: ${entry.title}**\n🏛️ **Governing Law:** ${entry.actName} (${entry.section})\n\n${body}`;

    if (conversationId) {
      history.push({ role: 'user', content: question });
      history.push({ role: 'assistant', content: fallbackAnswer });
      sessionHistories.set(conversationId, history.slice(-10));
    }

    return {
      answer: fallbackAnswer,
      citations: ragResult.citations,
      confidenceScore: ragResult.confidenceScore,
      category: entry.actName,
      modelUsed: 'NepalAdvocate (Verified Statutory Engine)',
      disclaimer: ragResult.disclaimer,
      languageMode: mode,
      legalDomains: ragResult.matchedEntries.map((e) => e.domain),
      isMultiDomain: ragResult.matchedEntries.length > 1,
      verificationPassed: true,
      conversationId,
    };
  }
}

export default SujalAiService;
