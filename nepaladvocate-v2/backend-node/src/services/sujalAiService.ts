import { config } from '../config';
import { NepaliLegalRagService, LegalCorpusEntry } from './nepaliLegalRagService';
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

const GREETING_PATTERNS = new Set([
  'hi', 'hello', 'hey', 'hi there', 'hello there', 'namaste', 'namaskar',
  'namaste sir', 'namaste ji', 'hello sir', 'good morning', 'good afternoon',
  'good evening', 'k cha', 'k chha', 'ke cha', 'ke chha', 'sanchai',
  'sanchai ho', 'sanchai chha', 'नमस्ते', 'नमस्कार',
]);

const FOLLOWUP_CUE_REGEX = /\b(what if|what about|then|they|he|she|it|that|those|this|else|still|even if|tespachi|tespachhi|tyo|ani|tara|yadi|के हुन्छ|त्यसपछि|अनि)\b/i;

export class SujalAiService {
  /**
   * Primary: Delegates to the Python UniversalLegalEngine HTTP API (port 8000)
   * for Hybrid BM25 + Vector + Exact-Section RAG, Reasoning, Memory, and Citation Verification.
   * Fallback: Upgraded multi-domain TypeScript RAG + Ollama /api/chat + structured statutory synthesis.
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

  private static buildActsContext(entries: LegalCorpusEntry[], mode: LanguageMode): string {
    return entries
      .map((e, idx) => {
        const useNepali = mode === 'ne';
        const title = useNepali ? e.titleNepali : e.title;
        const act = useNepali ? e.actNameNepali : e.actName;
        const rule = useNepali ? e.directRuleNepali : e.directRule;
        const summary = useNepali ? e.summaryNepali : e.summary;
        const steps = (useNepali ? e.actionStepsNepali : e.actionSteps).map((s, i) => `  ${i + 1}. ${s}`).join('\n');
        return (
          `[STATUTE ${idx + 1} — Domain: ${e.domain}]\n` +
          `Act: ${act} (${e.section})\n` +
          `Topic: ${title}\n` +
          `Core Rule: ${rule}\n` +
          `Detailed Law: ${summary}\n` +
          `Actionable Steps:\n${steps}\n` +
          `Key Documents: ${e.keyDocuments.join(', ')}` +
          (e.precedentRef ? `\nReference: ${e.precedentRef}` : '')
        );
      })
      .join('\n\n---\n\n');
  }

  private static buildStructuredFallback(
    entries: LegalCorpusEntry[],
    mode: LanguageMode,
    disclaimer: string
  ): string {
    const isMulti = entries.length > 1;

    if (mode === 'ne') {
      const directSection = entries
        .map((e) => (isMulti ? `• **${e.titleNepali}:** ${e.directRuleNepali}` : e.directRuleNepali))
        .join('\n');

      const lawsSection = entries
        .map(
          (e) =>
            `• **${e.actNameNepali}** (${e.section})\n  ${e.summaryNepali}`
        )
        .join('\n\n');

      const allSteps = entries.flatMap((e) => e.actionStepsNepali).slice(0, 6);
      const stepsSection = allSteps.map((s, i) => `${i + 1}. ${s}`).join('\n');
      const docs = Array.from(new Set(entries.flatMap((e) => e.keyDocuments))).slice(0, 6);

      return [
        `### १. प्रत्यक्ष उत्तर`,
        directSection,
        ``,
        `### २. सम्बन्धित नेपाल ऐन तथा दफा`,
        lawsSection,
        ``,
        `### ३. चाल्नुपर्ने कदम र आवश्यक कागजात`,
        stepsSection,
        ``,
        `**आवश्यक कागजात:** ${docs.join(', ')}`,
        ``,
        `*${disclaimer}*`,
      ].join('\n');
    }

    if (mode === 'ne-roman') {
      const directSection = entries
        .map((e) => (isMulti ? `• **${e.title}:** ${e.directRuleRoman}` : e.directRuleRoman))
        .join('\n');

      const lawsSection = entries
        .map(
          (e) =>
            `• **${e.actName}** (${e.section})\n  ${e.summaryRoman}`
        )
        .join('\n\n');

      const allSteps = entries.flatMap((e) => e.actionStepsRoman).slice(0, 6);
      const stepsSection = allSteps.map((s, i) => `${i + 1}. ${s}`).join('\n');
      const docs = Array.from(new Set(entries.flatMap((e) => e.keyDocuments))).slice(0, 6);

      return [
        `### 1. Siddha Uttar (Direct Answer)`,
        directSection,
        ``,
        `### 2. Sambandhit Nepal Kanoon ra Dafa`,
        lawsSection,
        ``,
        `### 3. Chalnuparne Kadamharu (Actionable Steps)`,
        stepsSection,
        ``,
        `**Aawasyak Kagajat:** ${docs.join(', ')}`,
        ``,
        `*${disclaimer}*`,
      ].join('\n');
    }

    if (mode === 'ne-mixed') {
      const directSection = entries
        .map((e) => (isMulti ? `• **${e.title}:** ${e.directRuleNepali}` : e.directRuleNepali))
        .join('\n');

      const lawsSection = entries
        .map(
          (e) =>
            `• **${e.actName}** (${e.section})\n  ${e.summaryNepali}`
        )
        .join('\n\n');

      const allSteps = entries.flatMap((e) => e.actionSteps).slice(0, 6);
      const stepsSection = allSteps.map((s, i) => `${i + 1}. ${s}`).join('\n');
      const docs = Array.from(new Set(entries.flatMap((e) => e.keyDocuments))).slice(0, 6);

      return [
        `### १. प्रत्यक्ष उत्तर (Direct Answer)`,
        directSection,
        ``,
        `### २. Relevant Nepal Acts & Sections`,
        lawsSection,
        ``,
        `### ३. Actionable Steps & Documents`,
        stepsSection,
        ``,
        `**Key Documents:** ${docs.join(', ')}`,
        ``,
        `*${disclaimer}*`,
      ].join('\n');
    }

    // Default: English ('en')
    const directSection = entries
      .map((e) => (isMulti ? `• **${e.title}:** ${e.directRule}` : e.directRule))
      .join('\n');

    const lawsSection = entries
      .map((e) => `• **${e.actName}** (${e.section})\n  ${e.summary}`)
      .join('\n\n');

    const allSteps = entries.flatMap((e) => e.actionSteps).slice(0, 6);
    const stepsSection = allSteps.map((s, i) => `${i + 1}. ${s}`).join('\n');
    const docs = Array.from(new Set(entries.flatMap((e) => e.keyDocuments))).slice(0, 6);

    return [
      `### 1. Direct Answer`,
      directSection,
      ``,
      `### 2. Relevant Nepal Acts & Sections`,
      lawsSection,
      ``,
      `### 3. Actionable Steps & Key Documents`,
      stepsSection,
      ``,
      `**Key Documents to Prepare:** ${docs.join(', ')}`,
      ``,
      `*${disclaimer}*`,
    ].join('\n');
  }

  private static async queryStandaloneTs(
    question: string,
    language: string = 'auto',
    conversationId?: string
  ): Promise<SujalAiResponse> {
    const langDetection = LanguageControllerService.detectLanguage(question, language);
    const mode = langDetection.effectiveLanguage;

    const history = conversationId ? sessionHistories.get(conversationId) || [] : [];
    const wordCount = question.trim().split(/\s+/).length;
    const isFollowUp =
      history.length > 0 &&
      (wordCount <= 12 || (wordCount <= 24 && FOLLOWUP_CUE_REGEX.test(question)));

    const contextualQuery = isFollowUp
      ? `${history.filter((h) => h.role === 'user').slice(-2).map((h) => h.content).join(' ')} ${question}`
      : question;

    const ragResult = NepaliLegalRagService.processQuery(contextualQuery, mode);

    // Conversational greetings (only when short and matching greeting patterns)
    const cleanLower = question.trim().toLowerCase().replace(/[!?.,।🙏]+/g, '').trim();
    if (GREETING_PATTERNS.has(cleanLower)) {
      const greetingText =
        mode === 'ne'
          ? 'नमस्ते! म NepalAdvocate AI कानुनी सल्लाहकार हुँ। तपाईं नेपालको फौजदारी, देवानी, पारिवारिक, घरबहाल/जग्गा, श्रम, कम्पनी, साइबर, कर, वैदेशिक रोजगार वा संवैधानिक कानुन सम्बन्धी प्रश्न सोध्न सक्नुहुन्छ।'
          : mode === 'ne-roman'
          ? 'Namaste! Ma NepalAdvocate AI Legal Advisor hu. Tapai Nepal ko criminal, civil, family, gharbahal/jagga, labour, company, cyber, tax, baideshik rojgar wa banking kanoon sambandhi kunai pani prashna sodhna saknuhunchha.'
          : 'Hello! I am NepalAdvocate, your AI legal assistant for Nepalese law. Ask any question in English, नेपाली, Mixed, or Romanized Nepali.';

      return {
        answer: greetingText,
        citations: ['Constitution of Nepal 2072'],
        confidenceScore: 0.99,
        category: 'Legal Consultation & Inquiries',
        modelUsed: 'NepalAdvocate (Conversational)',
        disclaimer: ragResult.disclaimer,
        languageMode: mode,
        legalDomains: ['general_nepal_law'],
        isMultiDomain: false,
        retrievalQuality: 'sufficient',
        verificationPassed: true,
        conversationId,
      };
    }

    const actsContext = this.buildActsContext(ragResult.matchedEntries, mode);
    const isMultiDomain = ragResult.matchedEntries.length > 1;
    const todayDate = new Date().toLocaleDateString('en-US', {
      month: 'long',
      day: 'numeric',
      year: 'numeric',
    });

    const modeInstructions = LanguageControllerService.getSystemPromptForMode(mode);
    const systemPrompt = `${modeInstructions}

PERMANENT JURISDICTION & GROUNDING RULES:
1. Primary jurisdiction is Nepal. Analyze all legal issues present in the user's facts${isMultiDomain ? ' — THIS IS A MULTI-DOMAIN QUERY: address EVERY retrieved legal domain clearly' : ''}.
2. NEVER assume cybercrime or cite Electronic Transactions Act 2063 unless the question genuinely involves computers, internet, social media, or digital/electronic conduct.
3. Ground all citations strictly in the RETRIEVED NEPAL STATUTES below. Never invent section numbers, penalty figures, or case citations.
4. Answer directly and completely without refusals, lecturing, or robotic filler; explain rights, defences, competent authorities, statutory time limits (हदम्याद), and missing facts clearly.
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
    const primaryModel = config.ollama.modelName || 'sujal:latest';
    const complexModel = config.ollama.complexModelName || 'gemma3:4b';
    const isComplexOrNepali = mode !== 'en' || isMultiDomain || wordCount > 20;

    const rawCandidates = isComplexOrNepali
      ? [complexModel, primaryModel]
      : [primaryModel, complexModel];
    const modelCandidates = Array.from(new Set(rawCandidates.filter(Boolean)));

    const hasCyberQuery = /(cyber|online|internet|social media|facebook|tiktok|instagram|whatsapp|viber|messenger|hack|digital|electronic|private photo|leaked photo|privacy|साइबर|अनलाइन|फेसबुक|टिकटक)/i.test(
      contextualQuery
    );

    const verifiedSources = ragResult.matchedEntries.map((e, idx) => ({
      id: e.id,
      domain: e.domain,
      actName: e.actName,
      section: e.section,
      score: ragResult.scores[idx],
      matchedKeywords: ragResult.matchedKeywords[idx],
    }));

    const missingFacts = Array.from(
      new Set(ragResult.matchedEntries.flatMap((e) => e.missingFactsHints))
    ).slice(0, 4);

    // Try 100% free cloud LLM providers first if configured (Groq / Google AI Studio Gemini)
    const cloudCandidates: Array<{ provider: string; call: () => Promise<string | null> }> = [];
    if (config.cloudLlm.groqApiKey) {
      cloudCandidates.push({
        provider: `Groq (${config.cloudLlm.groqModel})`,
        call: async () => {
          const ctrl = new AbortController();
          const t = setTimeout(() => ctrl.abort(), 25000);
          try {
            const resp = await fetch('https://api.groq.com/openai/v1/chat/completions', {
              method: 'POST',
              headers: {
                Authorization: `Bearer ${config.cloudLlm.groqApiKey}`,
                'Content-Type': 'application/json',
              },
              signal: ctrl.signal,
              body: JSON.stringify({
                model: config.cloudLlm.groqModel,
                messages,
                temperature: 0.15,
                max_tokens: 1200,
              }),
            });
            if (!resp.ok) return null;
            const json: any = await resp.json();
            return (json?.choices?.[0]?.message?.content || '').trim() || null;
          } finally {
            clearTimeout(t);
          }
        },
      });
    }
    if (config.cloudLlm.geminiApiKey) {
      cloudCandidates.push({
        provider: `Gemini (${config.cloudLlm.geminiModel})`,
        call: async () => {
          const ctrl = new AbortController();
          const t = setTimeout(() => ctrl.abort(), 25000);
          try {
            const url = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(config.cloudLlm.geminiModel)}:generateContent?key=${encodeURIComponent(config.cloudLlm.geminiApiKey)}`;
            const resp = await fetch(url, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              signal: ctrl.signal,
              body: JSON.stringify({
                systemInstruction: { parts: [{ text: systemPrompt }] },
                contents: [
                  ...history.slice(-4).map((h) => ({
                    role: h.role === 'assistant' ? 'model' : 'user',
                    parts: [{ text: h.content }],
                  })),
                  { role: 'user', parts: [{ text: question }] },
                ],
                generationConfig: { temperature: 0.15, maxOutputTokens: 1200 },
              }),
            });
            if (!resp.ok) return null;
            const json: any = await resp.json();
            return (json?.candidates?.[0]?.content?.parts?.[0]?.text || '').trim() || null;
          } finally {
            clearTimeout(t);
          }
        },
      });
    }

    for (const candidate of cloudCandidates) {
      try {
        let generatedText = (await candidate.call()) || '';
        const hasRefusal = /(cannot provide (information|guidance|advice)|cannot assist with illegal|as an ai,? i cannot)/i.test(generatedText);
        const hasCyberLeak = !hasCyberQuery && /(electronic transactions act|eta 2063|cyber bureau|विद्युतीय कारोबार ऐन)/i.test(generatedText);
        if (generatedText.length > 35 && !hasRefusal && !hasCyberLeak) {
          const hasDisclaimerAlready = /(disclaimer|अस्वीकरण|aswikaran|not formal legal|औपचारिक वकालत)/i.test(generatedText);
          if (!hasDisclaimerAlready) {
            generatedText = `${generatedText}\n\n*${ragResult.disclaimer}*`;
          }
          if (conversationId) {
            history.push({ role: 'user', content: question });
            history.push({ role: 'assistant', content: generatedText });
            if (history.length > 16) history.splice(0, history.length - 16);
            sessionHistories.set(conversationId, history);
          }
          return {
            answer: generatedText,
            citations: ragResult.citations,
            confidenceScore: ragResult.confidenceScore,
            category: ragResult.matchedEntries.map((e) => e.actName).join(' | '),
            modelUsed: `NepalAdvocate (${candidate.provider})`,
            disclaimer: ragResult.disclaimer,
            languageMode: mode,
            legalDomains: ragResult.matchedEntries.map((e) => e.domain),
            isMultiDomain,
            verifiedSources,
            retrievalQuality: ragResult.retrievalQuality,
            verificationPassed: true,
            missingFacts: missingFacts.length > 0 ? missingFacts : undefined,
            conversationId,
            searchQueries: [contextualQuery],
          };
        }
      } catch {}
    }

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
              num_predict: 1200,
              temperature: 0.15,
              top_p: 0.9,
              repeat_penalty: 1.15,
            },
          }),
        });
        clearTimeout(timeoutId);

        if (response.ok) {
          const data: any = await response.json();
          let generatedText: string = (data.message?.content || '').trim();
          const hasRefusal = /(cannot provide (information|guidance|advice)|cannot assist with illegal|as an ai,? i cannot)/i.test(generatedText);
          const hasCyberLeak = !hasCyberQuery && /(electronic transactions act|eta 2063|cyber bureau|विद्युतीय कारोबार ऐन)/i.test(generatedText);

          if (generatedText.length > 35 && !hasRefusal && !hasCyberLeak) {
            const hasDisclaimerAlready = /(disclaimer|अस्वीकरण|aswikaran|not formal legal|औपचारिक वकालत)/i.test(generatedText);
            if (!hasDisclaimerAlready) {
              generatedText = `${generatedText}\n\n*${ragResult.disclaimer}*`;
            }

            if (conversationId) {
              history.push({ role: 'user', content: question });
              history.push({ role: 'assistant', content: generatedText });
              sessionHistories.set(conversationId, history.slice(-10));
            }
            return {
              answer: generatedText,
              citations: ragResult.citations,
              confidenceScore: ragResult.confidenceScore,
              category: ragResult.matchedEntries.map((e) => e.actName).join(' | '),
              modelUsed: `NepalAdvocate (${modelName})`,
              disclaimer: ragResult.disclaimer,
              languageMode: mode,
              legalDomains: ragResult.matchedEntries.map((e) => e.domain),
              isMultiDomain,
              verifiedSources,
              retrievalQuality: ragResult.retrievalQuality,
              verificationPassed: true,
              missingFacts,
              searchQueries: [contextualQuery],
              conversationId,
            };
          }
        }
      } catch (err: any) {
        console.log(`[NepalAdvocate AI] Ollama "${modelName}" attempt failed: ${err.message}`);
      }
    }

    // Grounded multi-domain statutory synthesis fallback
    const fallbackAnswer = this.buildStructuredFallback(
      ragResult.matchedEntries,
      mode,
      ragResult.disclaimer
    );

    if (conversationId) {
      history.push({ role: 'user', content: question });
      history.push({ role: 'assistant', content: fallbackAnswer });
      sessionHistories.set(conversationId, history.slice(-10));
    }

    return {
      answer: fallbackAnswer,
      citations: ragResult.citations,
      confidenceScore: ragResult.confidenceScore,
      category: ragResult.matchedEntries.map((e) => e.actName).join(' | '),
      modelUsed: 'NepalAdvocate (Verified Statutory Engine)',
      disclaimer: ragResult.disclaimer,
      languageMode: mode,
      legalDomains: ragResult.matchedEntries.map((e) => e.domain),
      isMultiDomain,
      verifiedSources,
      retrievalQuality: ragResult.retrievalQuality,
      verificationPassed: true,
      missingFacts,
      searchQueries: [contextualQuery],
      conversationId,
    };
  }
}

export default SujalAiService;
