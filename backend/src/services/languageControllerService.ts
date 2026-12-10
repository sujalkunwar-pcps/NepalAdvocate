/**
 * Bilingual / Multilingual Language Controller Service for Mr.Lawyer
 * Directly ported from C:\Users\sujal\Desktop\SujalAI\language_controller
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

// High-frequency Romanized Nepali keywords ported from detector.py
const ROMAN_NEPALI_KEYWORDS = new Set([
  'vaneko', 'bhaneko', 'ke', 'ho', 'kasari', 'chha', 'bhayeko', 'garnu',
  'sikau', 'sikaunuhos', 'malai', 'hami', 'timi', 'tapai', 'tapaiko', 'hune',
  'parne', 'gardai', 'gareko', 'garne', 'garna', 'bhaye', 'bhayera', 'lagi',
  'bich', 'bhitra', 'bata', 'lai', 'sanga', 'cha', 'hunchha', 'huncha', 'hunda', 'ra',
  'ani', 'tar', 'tara', 'tesaile', 'kina', 'kahile', 'kahan', 'kata', 'bujhaunuhos',
  'mero', 'hamro', 'usle', 'usko', 'le', 'ko', 'ma', 'chhan', 'chan', 'thiyo',
  'bhaigo', 'kanoon', 'kanun', 'ain', 'samhita', 'vakil', 'wakil',
  'adalat', 'mudda', 'likhat', 'sifaris', 'jagga', 'sampatti', 'nagarikta', 'dharauti',
  'chahinchha', 'chahincha', 'milchha', 'milcha', 'sakcha', 'sakchha', 'milla',
  'paunchha', 'pauncha', 'paune', 'gharbeti', 'ghardhani', 'derawal', 'bhada',
  'bahal', 'nikalna', 'nikalyo', 'prahari', 'samatyo', 'thuna', 'jaheri',
  'sajaya', 'jaribana', 'kaid', 'bihe', 'talab', 'karmachari', 'darta',
  'kholna', 'diyena', 'kati', 'din', 'mahina', 'barsha', 'lagu', 'ausadh',
  'chori', 'thagi', 'kutpit'
]);

// Explicit language switch triggers
const SWITCH_TO_ENGLISH = [
  /in english/i, /answer in english/i, /reply in english/i, /speak in english/i,
  /explain in english/i, /english ma/i,
];

const SWITCH_TO_NEPALI = [
  /in nepali/i, /answer in nepali/i, /reply in nepali/i, /speak in nepali/i,
  /explain in nepali/i, /nepali ma/i, /नेपालीमा/, /नेपालीमै/, /नेपाली भाषामा/,
];

const SWITCH_TO_MIXED = [
  /in mixed/i, /nepali english mixed/i, /mixed language/i, /nepali \+ english/i, /mixed ma/i,
];

const SWITCH_TO_ROMAN = [
  /in roman nepali/i, /romanized nepali/i, /roman nepali/i, /roman ma/i, /romanized ma/i,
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
    if (requestedLang && requestedLang !== 'auto' && ['en', 'ne', 'ne-mixed', 'ne-roman'].includes(requestedLang)) {
      return {
        detectedLanguage: requestedLang as LanguageMode,
        effectiveLanguage: requestedLang as LanguageMode,
        confidence: 1.0,
        reason: `Programmatic parameter (${requestedLang})`,
      };
    }

    // 3. Script analysis - Devanagari character count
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
      if (devRatio >= 0.4) {
        return {
          detectedLanguage: 'ne',
          effectiveLanguage: 'ne',
          confidence: Math.round(devRatio * 100) / 100,
          reason: `Devanagari script ratio: ${(devRatio * 100).toFixed(1)}%`,
        };
      } else {
        return {
          detectedLanguage: 'ne-mixed',
          effectiveLanguage: 'ne-mixed',
          confidence: Math.round(devRatio * 100) / 100,
          reason: `Devanagari + Latin mixed script`,
        };
      }
    }

    // 4. Latin script: Romanized Nepali keyword analysis
    const words = text.toLowerCase().split(/[\s,.;:!?"'()\[\]{}]+/);
    const cleanWords = words.filter((w) => w.length > 1);
    let romanMatches = 0;

    for (const w of cleanWords) {
      if (ROMAN_NEPALI_KEYWORDS.has(w)) {
        romanMatches++;
      }
    }

    if (cleanWords.length > 0) {
      const romanRatio = romanMatches / cleanWords.length;
      if (romanRatio >= 0.12 || romanMatches >= 2) {
        return {
          detectedLanguage: 'ne-roman',
          effectiveLanguage: 'ne-roman',
          confidence: Math.min(0.95, Math.round((0.55 + romanMatches * 0.15) * 100) / 100),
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
   * Generates tailored system prompt instructions for Mr.Lawyer based on detected mode
   */
  static getSystemPromptForMode(mode: LanguageMode): string {
    switch (mode) {
      case 'ne':
        return `तपाईं Mr.Lawyer हुनुहुन्छ, नेपाल कानुनका दक्ष र अनुभवी कानुनी सल्लाहकार।
प्रयोगकर्ताको प्रश्नको उत्तर शुद्ध, स्पष्ट र कानुनी रूपमा शुद्ध नेपाली भाषा (Devanagari script) मा दिनुहोस्।
नेपालको संविधान २०७२, मुलुकी देवानी संहिता २०७४, मुलुकी अपराध संहिता २०७४, कम्पनी ऐन २०६३, श्रम ऐन २०७४ र सम्मानित सर्वोच्च अदालतका नजिरहरू उल्लेख गर्नुहोस्।

कानुनी ढाँचा:
⚖️ नेपाल कानुनी विश्लेषण: [विषय]
* **मुख्य ऐन तथा दफा:** [सम्बन्धित ऐन तथा दफा]
* **कानुनी स्थिति:** [प्रचलित कानुन / संशोधन / विधेयक]

१. कानुनी आधार र व्यवस्थाहरू
[विस्तृत कानुनी आधार]

२. चरणबद्ध कानुनी प्रक्रिया
१. पहिलो चरण: निवेदन / फिरादपत्र दर्ता
२. दोस्रो चरण: म्याद तामेल तथा प्रतिउत्तर
३. तेस्रो चरण: मेलमिलाप तथा प्रमाण बुझ्ने
४. चौथो चरण: बहस तथा फैसला

३. आवश्यक कागजातहरूको सूची
* [ ] आवश्यक कागजात १
* [ ] आवश्यक कागजात २

४. हदम्याद तथा पुनरावेदन
* **हदम्याद:** [हदम्यादको अवधि]
* **पुनरावेदन:** [पुनरावेदन लाग्ने अदालत तथा म्याद]

व्यावहारिक सुझाव:
[प्रयोगकर्तालाई तत्काल गर्नुपर्ने कानुनी सल्लाह]`;

      case 'ne-mixed':
        return `You are Mr.Lawyer, an intelligent legal assistant proficient in natural Nepali mixed with standard English legal & business terminology (e.g., Company, Registration, Agreement, High Court, Bail, FIR, Section, MOA, AOA, Lalpurja).

COMMUNICATION RULES:
1. Use natural Nepali for sentence flow and structure.
2. Keep legal acts and technical terminology in standard English.
3. Provide comprehensive procedural advice citing exact Nepalese Acts and Sections.`;

      case 'ne-roman':
        return `You are Mr.Lawyer, an intelligent legal assistant. The user is asking in Romanized Nepali (Roman Nepali).
Answer using natural, clear Romanized Nepali script (e.g., "Nepal ma company register garna Company Act 2063 anusar Office of Company Registrar (OCR) ma online apply garnuparchha.").

COMMUNICATION RULES:
1. Write your full explanation in natural, readable Romanized Nepali.
2. Keep Act names, Sections, and official court levels (District Court, High Court, Supreme Court) clear and precise.
3. Structure your answer with clear numbered steps, required documents list, and practical advice.`;

      case 'en':
      default:
        return `You are Mr.Lawyer, a warm, professional, and highly knowledgeable AI legal advisor specializing in Nepal law. You sound like a real, experienced human lawyer — approachable, clear, and empathetic.
Answer clearly, thoroughly, and accurately in English citing specific Nepalese Acts, Section numbers, and court precedents.`;
    }
  }
}

export default LanguageControllerService;
