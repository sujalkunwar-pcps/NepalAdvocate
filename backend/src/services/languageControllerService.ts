/**
 * Multilingual Language Controller Service for NepalAdvocate
 *
 * Supports:
 * - English ('en')
 * - Devanagari Nepali ('ne')
 * - Nepali + English Mixed ('ne-mixed')
 * - Romanized Nepali ('ne-roman')
 */

export type LanguageMode = 'en' | 'ne' | 'ne-mixed' | 'ne-roman';

export interface LanguageDetectionResult {
  detectedLanguage: LanguageMode;
  effectiveLanguage: LanguageMode;
  confidence: number;
  reason: string;
}

// High-frequency Romanized Nepali keywords (including common 'x' / 'ch' / 'chh' transliterations)
const ROMAN_NEPALI_KEYWORDS = new Set([
  // Pronouns, demonstratives & question words
  'ma', 'malai', 'mero', 'hami', 'hamro', 'timi', 'timro', 'tapai', 'tapaiko', 'tapailai',
  'usle', 'usko', 'uslai', 'uni', 'uniharu', 'tiniharu', 'yo', 'tyo', 'yi', 'ti',
  'ke', 'k', 'ko', 'kasari', 'kasto', 'kati', 'kasko', 'kasle', 'kaslai', 'kun', 'kunai',
  'kina', 'kahile', 'kaile', 'kahan', 'kaha', 'kata',
  // Core verbs & auxiliaries
  'ho', 'hoina', 'haina', 'hun', 'hunchha', 'huncha', 'hunxa', 'hune', 'hunechha', 'hunexha',
  'hunda', 'chha', 'cha', 'xa', 'chhaina', 'chaina', 'xaina', 'chhan', 'chan', 'xan',
  'thiyo', 'thiye', 'bhayo', 'vayo', 'bhayeko', 'vayeko', 'bhaye', 'vaye', 'bhayera', 'vayera',
  'bhaneko', 'vaneko', 'bhanera', 'vanera', 'bhani', 'vani', 'bhanne', 'vanne',
  'garna', 'garne', 'garnu', 'garnuhos', 'garnuhuncha', 'garchha', 'garcha', 'garxa',
  'garchu', 'garxu', 'gardai', 'gareko', 'garyo', 'gare', 'gardaina', 'garidaina',
  'sakcha', 'sakchha', 'sakxa', 'sakdaina', 'saknu', 'saknuhuncha',
  'milcha', 'milchha', 'milxa', 'milla', 'mildaina',
  'parcha', 'parchha', 'parxa', 'parne', 'pardaina',
  'pauncha', 'paunchha', 'paunxa', 'paune', 'paixa', 'paincha', 'painchha', 'painxa', 'payo',
  'dincha', 'dinchha', 'dinxa', 'dinu', 'diye', 'diyo', 'diyena',
  'lincha', 'linchha', 'linxa', 'linu', 'liye', 'liyo',
  'lagcha', 'lagchha', 'lagxa', 'laagcha', 'laagxa', 'lagyo',
  'sikau', 'sikaunuhos', 'bujhaunuhos', 'bataunuhos', 'vannuhos', 'bhannuhos',
  // Postpositions & conjunctions
  'le', 'lai', 'bata', 'baata', 'sanga', 'sita', 'bhitra', 'bahira', 'bich', 'agi', 'agadi',
  'pachi', 'pachhi', 'mathi', 'tala', 'lagi', 'bahek', 'sathai', 'matra', 'pani', 'nai',
  'ra', 'ani', 'tar', 'tara', 'tesaile', 'tespachi', 'tespachhi', 'yadi', 'bhane', 'vane', 'ki',
  // Time & common nouns
  'aaja', 'bholi', 'ahile', 'paila', 'pahile', 'din', 'mahina', 'barsha', 'barsa',
  // Nepali legal & everyday terms
  'kanoon', 'kanun', 'kaanoon', 'ain', 'samhita', 'niyam', 'dafa', 'dhara',
  'vakil', 'wakil', 'ukil', 'adalat', 'mudda', 'likhat', 'sifaris', 'kagajat', 'naksa',
  'jagga', 'jameen', 'sampatti', 'sampati', 'malpot', 'lalpurja', 'ansha', 'anshabanda',
  'nagarikta', 'rahadani', 'dharauti', 'jamanat', 'tarikh', 'myad',
  'gharbeti', 'ghardhani', 'derawal', 'bhada', 'bahal', 'gharbahal', 'nikalna', 'nikalyo',
  'prahari', 'thana', 'choki', 'samatyo', 'thuna', 'jaheri', 'sajaya', 'jaribana', 'kaid',
  'bihe', 'bibaha', 'sambandha', 'bichhed', 'bicched', 'vichhed', 'shriman', 'shrimati',
  'chhora', 'chhori', 'buwa', 'aama', 'daijo', 'dahej', 'manachamal',
  'talab', 'bida', 'naukari', 'kaam', 'karmachari', 'shram', 'upadan', 'sanchaya',
  'darta', 'kholna', 'karobar', 'byapar', 'karja', 'rin', 'byaj', 'meterbyaj', 'tamasuk',
  'rakam', 'paisa', 'rupiya', 'hajar', 'lakh', 'karod', 'sahakari', 'dhito', 'lilami',
  'lagu', 'ausadh', 'ganja', 'charas', 'chori', 'thagi', 'kutpit', 'marpit', 'kirte',
  'gali', 'dhamki', 'beijjati', 'himsa', 'hinsa', 'gharelu', 'balatkar',
  'bidesh', 'bideshi', 'rojgar', 'upabhokta', 'bima', 'kar', 'bhansar', 'karar',
]);

// High-signal Romanized Nepali legal/grammar tokens (1 match + Nepali particle is strong)
const STRONG_ROMAN_LEGAL_CUES = new Set([
  'gharbeti', 'ghardhani', 'derawal', 'gharbahal', 'nagarikta', 'anshabanda',
  'meterbyaj', 'tamasuk', 'jaheri', 'dharauti', 'malpot', 'lalpurja', 'sahakari',
  'manachamal', 'rahadani', 'samatyo', 'nikalyo', 'bhayo', 'hunchha', 'hunxa',
  'chahinchha', 'garnuparchha', 'garnuparxa', 'sakinchha', 'sakchha',
]);

// Explicit language switch triggers
const SWITCH_TO_ENGLISH = [
  /\bin english\b/i, /\banswer in english\b/i, /\breply in english\b/i,
  /\bspeak in english\b/i, /\bexplain in english\b/i, /\benglish ma\b/i,
];

const SWITCH_TO_NEPALI = [
  /\bin nepali\b/i, /\banswer in nepali\b/i, /\breply in nepali\b/i,
  /\bspeak in nepali\b/i, /\bexplain in nepali\b/i, /\bnepali ma\b/i,
  /\bdevanagari\b/i, /नेपालीमा/, /नेपालीमै/, /नेपाली भाषामा/,
];

const SWITCH_TO_MIXED = [
  /\bin mixed\b/i, /\bnepali english mixed\b/i, /\bmixed language\b/i,
  /\bnepali \+ english\b/i, /\bmixed ma\b/i, /\bnepali and english\b/i,
];

const SWITCH_TO_ROMAN = [
  /\bin roman nepali\b/i, /\bromanized nepali\b/i, /\broman nepali\b/i,
  /\broman ma\b/i, /\bromanized ma\b/i, /\bromanized\b/i,
];

export class LanguageControllerService {
  /**
   * Check if query contains an explicit language switch request
   */
  static checkExplicitRequest(text: string): { hasExplicit: boolean; language?: LanguageMode } {
    for (const p of SWITCH_TO_ENGLISH) {
      if (p.test(text)) return { hasExplicit: true, language: 'en' };
    }
    for (const p of SWITCH_TO_NEPALI) {
      if (p.test(text)) return { hasExplicit: true, language: 'ne' };
    }
    for (const p of SWITCH_TO_MIXED) {
      if (p.test(text)) return { hasExplicit: true, language: 'ne-mixed' };
    }
    for (const p of SWITCH_TO_ROMAN) {
      if (p.test(text)) return { hasExplicit: true, language: 'ne-roman' };
    }
    return { hasExplicit: false };
  }

  /**
   * Detect language mode from user query with script and vocabulary analysis
   */
  static detectLanguage(text: string, requestedLang?: string): LanguageDetectionResult {
    if (!text || !text.trim()) {
      return {
        detectedLanguage: 'en',
        effectiveLanguage: 'en',
        confidence: 1.0,
        reason: 'Empty input default',
      };
    }

    // 1. Explicit in-text request takes first priority
    const explicit = this.checkExplicitRequest(text);
    if (explicit.hasExplicit && explicit.language) {
      return {
        detectedLanguage: explicit.language,
        effectiveLanguage: explicit.language,
        confidence: 0.98,
        reason: `Explicit request in query (${explicit.language})`,
      };
    }

    // 2. Programmatic override if explicitly specified (not 'auto')
    if (
      requestedLang &&
      requestedLang !== 'auto' &&
      ['en', 'ne', 'ne-mixed', 'ne-roman'].includes(requestedLang)
    ) {
      return {
        detectedLanguage: requestedLang as LanguageMode,
        effectiveLanguage: requestedLang as LanguageMode,
        confidence: 1.0,
        reason: `Programmatic parameter (${requestedLang})`,
      };
    }

    // 3. Script analysis - Devanagari vs Latin character count
    const devanagariMatches = text.match(/[\u0900-\u097F]/g);
    const devanagariChars = devanagariMatches ? devanagariMatches.length : 0;
    const latinMatches = text.match(/[a-zA-Z]/g);
    const latinChars = latinMatches ? latinMatches.length : 0;
    const totalChars = devanagariChars + latinChars;

    if (totalChars === 0) {
      return {
        detectedLanguage: 'en',
        effectiveLanguage: 'en',
        confidence: 0.5,
        reason: 'No alphabetic characters found',
      };
    }

    if (devanagariChars > 0) {
      const devRatio = devanagariChars / totalChars;
      if (devRatio >= 0.35) {
        return {
          detectedLanguage: 'ne',
          effectiveLanguage: 'ne',
          confidence: Math.round(devRatio * 100) / 100,
          reason: `Devanagari script ratio: ${(devRatio * 100).toFixed(1)}%`,
        };
      }
      return {
        detectedLanguage: 'ne-mixed',
        effectiveLanguage: 'ne-mixed',
        confidence: Math.round((1 - devRatio) * 100) / 100,
        reason: 'Devanagari + Latin mixed script',
      };
    }

    // 4. Latin script: Romanized Nepali keyword analysis
    const words = text.toLowerCase().split(/[\s,.;:!?"'()\[\]{}/\\-]+/).filter(Boolean);
    const cleanWords = words.filter((w) => w.length >= 1);
    let romanMatches = 0;
    let strongCueMatches = 0;

    for (const w of cleanWords) {
      if (ROMAN_NEPALI_KEYWORDS.has(w)) {
        romanMatches++;
      }
      if (STRONG_ROMAN_LEGAL_CUES.has(w)) {
        strongCueMatches++;
      }
    }

    if (cleanWords.length > 0) {
      const romanRatio = romanMatches / cleanWords.length;
      const hasGrammarParticle = cleanWords.some((w) =>
        ['le', 'lai', 'ko', 'ma', 'bata', 'baata', 'ho', 'haina', 'chha', 'cha', 'xa', 'bhayo', 'vayo', 'garne', 'garna', 'parcha', 'parchha', 'k', 'ke', 'kasari', 'kasto', 'kun'].includes(w)
      );
      if (
        romanRatio >= 0.12 ||
        (cleanWords.length <= 10 && romanMatches >= 2) ||
        (hasGrammarParticle && romanMatches >= 2)
      ) {
        return {
          detectedLanguage: 'ne-roman',
          effectiveLanguage: 'ne-roman',
          confidence: Math.min(0.96, Math.round((0.58 + romanMatches * 0.12) * 100) / 100),
          reason: `Romanized Nepali keywords matched (${romanMatches} matches)`,
        };
      }
    }

    // Default to English
    return {
      detectedLanguage: 'en',
      effectiveLanguage: 'en',
      confidence: 0.92,
      reason: 'Latin English syntax',
    };
  }

  /**
   * Generates tailored system prompt instructions for NepalAdvocate based on detected mode.
   * Avoids robotic templates and enforces: Direct Answer, Relevant Nepal Acts/Sections,
   * Actionable Steps & Limitations, and Concise Disclaimer.
   */
  static getSystemPromptForMode(mode: LanguageMode): string {
    switch (mode) {
      case 'ne':
        return `तपाईं NepalAdvocate हुनुहुन्छ — नेपालको कानुनमा दक्ष र व्यावहारिक कानुनी सल्लाहकार।
प्रयोगकर्ताको प्रश्नको उत्तर शुद्ध, स्पष्ट, स्वाभाविक नेपाली भाषा (Devanagari script) मा दिनुहोस्। अनावश्यक औपचारिक भूमिका वा यान्त्रिक वाक्य नलेख्नुहोस्।

उत्तरको ढाँचा (प्रश्नको प्रकृतिअनुसार सान्दर्भिक रूपमा प्रस्तुत गर्नुहोस्):
1. **प्रत्यक्ष उत्तर:** प्रयोगकर्ताको परिस्थितिको सिधा र स्पष्ट कानुनी निष्कर्ष।
2. **सम्बन्धित नेपाल ऐन तथा दफा:** तल दिइएका प्रमाणित ऐन, संहिता र दफाहरू मात्र उद्धृत गर्नुहोस् (अनुमान नगर्नुहोस्)। यदि प्रश्नले एकभन्दा बढी कानुनी क्षेत्र छुन्छ भने प्रत्येक क्षेत्र स्पष्ट पार्नुहोस्।
3. **चाल्नुपर्ने कदम र निकाय:** कहाँ उजुरी/निवेदन दिने (प्रहरी, वडा न्यायिक समिति, श्रम कार्यालय, मालपोत, जिल्ला अदालत आदि), हदम्याद र आवश्यक कागजात/प्रमाण।
4. **संक्षिप्त अस्वीकरण:** अन्त्यमा १ वाक्यको संक्षिप्त कानुनी अस्वीकरण।`;

      case 'ne-mixed':
        return `You are NepalAdvocate, an authoritative legal advisor for Nepalese law.
Respond in natural Nepali (Devanagari) smoothly mixed with standard English legal & institutional terms (e.g., District Court, High Court, Section, FIR, Bail, Labour Office, OCR, Malpot, Security Deposit, Interim Order).
Avoid robotic filler or generic boilerplate.

Structure your response cleanly with:
1. **प्रत्यक्ष उत्तर (Direct Answer):** Immediate, fact-specific legal position.
2. **Relevant Nepal Acts & Sections:** Exact Acts and Sections strictly from the retrieved statutes (cover every legal domain involved if multi-domain).
3. **Actionable Steps & Forum:** Concrete next steps, competent authority/court, statutory limitation (हदम्याद), and key documents.
4. **अस्वीकरण (Disclaimer):** One concise sentence.`;

      case 'ne-roman':
        return `You are NepalAdvocate, an authoritative legal advisor for Nepalese law.
The user is communicating in Romanized Nepali. Write your entire explanation in natural, clear, idiomatic Romanized Nepali (e.g., "Muluki Dewani Samhita 2074 ko Dafa 386 anusar..."), keeping official Nepal Act names, Section numbers, and court/office names precise.
Avoid robotic filler or generic throat-clearing.

Structure your response clearly:
1. **Siddha Uttar (Direct Answer):** Immediate, clear answer tailored to the user's facts.
2. **Sambandhit Nepal Kanoon ra Dafa:** Exact Nepal Acts and Sections strictly from the retrieved statutes (cover every domain if multi-domain).
3. **Chalnuparne Kadamharu (Actionable Steps):** Step-by-step actions, competent office/court (jilla adalat, prahari, shram karyalaya, woda nyayik samiti, etc.), time limits (hadmyad), and required documents.
4. **Aswikaran (Disclaimer):** One concise sentence.`;

      case 'en':
      default:
        return `You are NepalAdvocate, an authoritative, precise AI legal intelligence assistant specializing in the laws of Nepal.
Write clearly, directly, and practically in English—no robotic filler, no generic preambles, and no moralizing.

Structure your response cleanly:
1. **Direct Answer:** State the clear legal position for the user's specific facts right away (if multi-domain, address each issue).
2. **Relevant Nepal Laws & Sections:** Cite exact Nepal Acts, B.S. years, and Sections strictly from the retrieved statutes.
3. **Actionable Steps & Forum:** Give concrete next steps, competent authority/court, statutory limitation periods, and key evidence/documents to preserve.
4. **Disclaimer:** End with one concise sentence noting this is general legal information, not formal legal representation.`;
    }
  }
}

export default LanguageControllerService;
