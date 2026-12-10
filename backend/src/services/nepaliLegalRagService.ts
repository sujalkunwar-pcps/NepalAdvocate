export interface LegalCorpusEntry {
  id: string;
  domain: string;
  keywords: string[];
  requireStrongDomainCue?: boolean;
  actName: string;
  actNameNepali: string;
  section: string;
  title: string;
  summary: string;
  summaryNepali: string;
  precedentRef?: string;
}

const NEPALI_LEGAL_CORPUS: LegalCorpusEntry[] = [
  {
    id: 'cor_narcotics',
    domain: 'narcotics',
    keywords: [
      'drug', 'drugs', 'narcotic', 'narcotics', 'marijuana', 'cannabis', 'weed',
      'ganja', 'charas', 'hashish', 'heroin', 'brown sugar', 'opium', 'cocaine',
      'amphetamine', 'trafficking', 'lagu ausadh', 'लागू औषध', 'गाँजा', 'चरेश', 'हिरोइन',
    ],
    actName: 'Narcotic Drugs (Control) Act 2033 (1976)',
    actNameNepali: 'लागू औषध (नियन्त्रण) ऐन, २०३३',
    section: 'Sections 4, 14, 18 & Constitution Article 20',
    title: 'Narcotic Drugs Possession, Consumption, Trafficking & Arrest Rights',
    summary:
      'Under Section 14 of the Narcotic Drugs (Control) Act 2033, penalties depend strictly on substance type and seized weight: (1) Cannabis (ganja/charas): consumption carries up to 1 month imprisonment or up to NPR 2,000 fine (courts may refer dependent users to rehabilitation under Section 18); possession/trafficking up to 50g carries up to 3 months or NPR 3,000 fine, scaling up to 2-10 years for >10kg. (2) Opium, coca, heroin (brown sugar), and hard drugs: consumption carries up to 1 year or NPR 10,000 fine; possession/trafficking up to 25g carries 5-10 years prison + NPR 5,000-25,000 fine; 25-100g carries 10-15 years; >100g carries 15 years to life. Under Article 20 of the Constitution and Criminal Procedure Code 2074, an arrested person has the right to know arrest grounds, consult a lawyer immediately, receive forensic lab testing of seized items, and be produced before a court within 24 hours.',
    summaryNepali:
      'लागू औषध (नियन्त्रण) ऐन, २०३३ को दफा १४ अनुसार सजाय पदार्थको प्रकार र परिमाणमा निर्भर हुन्छ। गाँजा सेवनमा १ महिनासम्म कैद वा रु. २,००० जरिवाना र ५० ग्रामसम्ममा ३ महिनासम्म कैद वा रु. ३,००० जरिवाना हुन्छ (दफा १८ अनुसार सुधार केन्द्रमा पठाउन सकिने)। हिरोइन/अफिम २५ ग्रामसम्म भए ५-१० वर्ष कैद र जरिवाना हुन्छ। संविधानको धारा २० अनुसार पक्राउको कारण जान्न पाउने, वकिल राख्न पाउने र २४ घण्टाभित्र अदालतमा पेश हुनुपर्ने हक रहन्छ।',
    precedentRef: 'Nepal Law Commission — Narcotic Drugs (Control) Act 2033',
  },
  {
    id: 'cor_criminal',
    domain: 'criminal',
    keywords: [
      'criminal', 'murder', 'theft', 'chori', 'robbery', 'assault', 'kutpit', 'fraud', 'thagi',
      'forgery', 'kirte', 'forged', 'kidnap', 'bail', 'arrest', 'arrested', 'police', 'fir',
      'remand', 'custody', 'jail', 'prison', 'samatyo', 'पक्राउ', 'चोरी', 'ठगी', 'किर्ते', 'प्रहरी', 'धरौटी',
    ],
    actName: 'Muluki Aparadh Samhita 2074 & Criminal Procedure Code 2074',
    actNameNepali: 'मुलुकी अपराध संहिता, २०७४ र फौजदारी कार्यविधि संहिता, २०७४',
    section: 'Penal Code Sections 177-276; Procedure Code Sections 9-14, 67-68',
    title: 'Criminal Offences, Police Arrest Safeguards, Remand & Bail',
    summary:
      'Criminal offences in Nepal are governed by Muluki Aparadh Samhita 2074 (theft Sec 241, fraud Sec 249, forgery Sec 276, assault Sec 191, homicide Sec 177) and procedural rights by the Criminal Procedure Code 2074 and Constitution Article 20. Arrested persons must be informed of arrest grounds, allowed confidential legal counsel, and produced before a court within 24 hours (excluding travel time). Judicial remand (myaad thap) requires court approval, and bail (dharauti/jamanat) is evaluated under Sections 67-68.',
    summaryNepali:
      'मुलुकी अपराध संहिता, २०७४ ले चोरी (दफा २४१), ठगी (दफा २४९), किर्ते (दफा २७६), कुटपिट (दफा १९१) जस्ता कसूर र सजाय तोकेको छ। फौजदारी कार्यविधि संहिता २०७४ र संविधानको धारा २० अनुसार पक्राउ परेको २४ घण्टाभित्र अदालतमा पेश गर्नुपर्ने, कानुन व्यवसायी राख्न पाउने र दफा ६७-६८ बमोजिम थुनछेक/धरौटीको प्रक्रिया हुन्छ।',
    precedentRef: 'Constitution of Nepal 2072, Article 20',
  },
  {
    id: 'cor_cyber',
    domain: 'cyber',
    requireStrongDomainCue: true,
    keywords: [
      'cyber', 'cybercrime', 'online', 'internet', 'social media', 'facebook', 'tiktok',
      'instagram', 'whatsapp', 'hack', 'hacking', 'hacked', 'phishing', 'digital',
      'electronic', 'data breach', 'privacy', 'cyber bureau', 'साइबर', 'विद्युतीय', 'ह्याक', 'अनलाइन',
    ],
    actName: 'Electronic Transactions Act 2063 & Individual Privacy Act 2075',
    actNameNepali: 'विद्युतीय कारोबार ऐन, २०६३ र वैयक्तिक गोपनीयता ऐन, २०७५',
    section: 'Sections 44-47 of ETA 2063 & Privacy Act 2075',
    title: 'Cyber Crimes, Online Harassment, Hacking & Digital Privacy',
    summary:
      'Electronic Transactions Act 2063 applies specifically to computer systems, digital records, internet, and online offences: unauthorized access/hacking (Sections 44-46) carries up to 3 years prison or NPR 200,000 fine; publishing unlawful/defamatory/harassing material online (Section 47) carries up to 5 years prison or NPR 100,000 fine. Complaints are filed at Nepal Police Cyber Bureau (Bhotahiti). Personal data protection is reinforced by Individual Privacy Act 2075.',
    summaryNepali:
      'विद्युतीय कारोबार ऐन, २०६३ को दफा ४४-४७ कम्प्युटर, इन्टरनेट र सामाजिक सञ्जालबाट हुने साइबर अपराधमा लागू हुन्छ। अनलाइन गाली, धम्की वा अश्लील सामग्री प्रकाशनमा ५ वर्षसम्म कैद वा रु. १ लाख जरिवाना हुन्छ र साइबर ब्युरो भोटाहिटीमा उजुरी दिन सकिन्छ।',
    precedentRef: 'Nepal Police Cyber Bureau / ETA 2063',
  },
  {
    id: 'cor_tenancy',
    domain: 'property_land',
    keywords: [
      'tenancy', 'tenant', 'landlord', 'gharbeti', 'ghardhani', 'evict', 'eviction',
      'rent', 'rental', 'deposit', 'security deposit', 'bahal', 'bhada', 'nikalna',
      'घरबेटी', 'घरधनी', 'बहाल', 'भाडा', 'धरौटी', 'डेरावाल', 'निकाल्न',
    ],
    actName: 'Muluki Dewani Samhita 2074 (House Rent & Tenancy)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (घरबहाल व्यवस्था)',
    section: 'Part 5, Chapter 9 (Sections 383 - 405)',
    title: 'House Rent, Tenancy Protection, Eviction Notice & Deposit Refund',
    summary:
      'Under Sections 383-405 of Muluki Dewani Samhita 2074, a written rental agreement is mandatory if monthly rent exceeds NPR 20,000 (Section 386). Landlords cannot evict arbitrarily or shut off utilities; eviction requires valid statutory grounds (Section 401: non-payment, misuse, or genuine personal residence need) and typically 35 days advance written notice (Sections 394/400). Security deposits must be refunded upon vacating after deducting genuine unpaid rent/damage. Disputes go to the local Ward Office / Municipal Judicial Committee (Local Government Operation Act Sec 47) or District Court.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ३८३-४०५ अनुसार मासिक रु. २०,००० भन्दा बढी भाडामा लिखित सम्झौता अनिवार्य छ (दफा ३८६)। घरबेटीले कानुनी आधार (दफा ४०१) र ३५ दिनको पूर्व लिखित सूचना बिना वा ताला/बिजुली काटेर निकाल्न पाउँदैनन्। धरौटी फिर्ता र बहाल विवादमा स्थानीय वडा न्यायिक समिति वा जिल्ला अदालतमा उजुरी दिन सकिन्छ।',
    precedentRef: 'Local Government Operation Act 2074, Section 47',
  },
  {
    id: 'cor_01',
    domain: 'property_land',
    keywords: ['property', 'land', 'registration', 'malpot', 'lalpurja', 'deed', 'boundary', 'mohi', 'जग्गा', 'मालपोत', 'लालपुर्जा', 'रजिष्ट्रेसन'],
    actName: 'Muluki Dewani Samhita 2074 & Lands Act 2021 & Land Revenue Act 2034',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४, भूमि सम्बन्धी ऐन, २०२१ र मालपोत ऐन, २०३४',
    section: 'Civil Code Section 421 & Lands Act 2021',
    title: 'Land Ownership (Lalpurja), Registration & Property Fraud Remedies',
    summary:
      'Under Section 421 of Muluki Dewani Samhita 2074 and the Land Revenue Act 2034, transfer of immovable property must be registered at the Land Revenue Office (Malpot) to pass valid title (Lalpurja). Fraudulent or forged land transfers trigger both a civil suit to void the deed (Likhat Badar) and criminal prosecution for forgery/fraud (Penal Code Sections 249 & 276).',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ४२१ र मालपोत ऐन २०३४ अनुसार अचल सम्पत्तिको स्वामित्व हस्तान्तरण मालपोत कार्यालयमा रजिष्ट्रेसन पारित भएपछि मात्र मान्य हुन्छ। किर्ते वा ठगी गरी जग्गा बिक्री गरेमा लिखत बदरको देवानी र किर्ते/ठगीको फौजदारी मुद्दा चल्छ।',
    precedentRef: 'Land Revenue Act 2034 / Lands Act 2021',
  },
  {
    id: 'cor_03',
    domain: 'family',
    keywords: ['divorce', 'marriage', 'alimony', 'custody', 'anshbanda', 'partition', 'husband', 'wife', 'सम्बन्ध', 'विच्छेद', 'विवाह', 'अंश', 'संरक्षकत्व'],
    actName: 'Muluki Dewani Samhita 2074 (Family Law)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (पारिवारिक कानुन)',
    section: 'Part 3, Sections 93 - 104 & 205-254',
    title: 'Marriage, Divorce, Property Partition & Child Custody',
    summary:
      'Under Sections 93-104 of Muluki Dewani Samhita 2074: Mutual consent divorce (Sec 93) is granted without a 1-year wait. Unilateral petitions (Sec 94 husband / Sec 95 wife: 3+ years separation, cruelty, adultery, polygamy, marital rape) go through District Court mediation and a 1-year waiting period. Wife gets equal property partition (Sec 99, unless divorce is due to her adultery/cruelty) or alimony (Sec 100). Child custody (Sec 103): mother for under-5, mother priority 5-10, child preference >10. High Court appeal within 30 days.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ९३-१०४ बमोजिम आपसी मञ्जुरीको सम्बन्ध विच्छेद तत्काल हुन्छ भने एकतर्फी निवेदनमा मेलमिलाप र १ वर्षको प्रतीक्षा अवधि रहन्छ। दफा ९९ अनुसार अंशबण्डा, दफा १०० अनुसार माना चामल र दफा १०३ अनुसार नाबालकको उमेरका आधारमा संरक्षण तय हुन्छ।',
    precedentRef: 'Muluki Dewani Samhita 2074, Chapter 11',
  },
  {
    id: 'cor_07',
    domain: 'family',
    keywords: ['harass', 'harassment', 'domestic violence', 'dowry', 'beat wife', 'घरेलु हिंसा', 'दाइजो'],
    actName: 'Domestic Violence (Offence and Punishment) Act 2066 & Penal Code 2074',
    actNameNepali: 'घरेलु हिंसा (कसुर र सजाय) ऐन, २०६६ र अपराध संहिता २०७४',
    section: 'DV Act Sections 4, 6, 13 & Penal Code Section 118',
    title: 'Domestic Violence Protection Orders & Harassment Remedies',
    summary:
      'Domestic Violence Act 2066 covers physical, mental, sexual, and economic abuse within family relationships. Complaints can be filed within 90 days with Police (Women & Children Cell), Local Judicial Committee, National Women Commission, or directly in District Court (Sec 4). Courts can issue immediate Interim Protection Orders (Sec 6) and award compensation plus up to 6 months prison/fine (Sec 13).',
    summaryNepali:
      'घरेलु हिंसा ऐन, २०६६ अन्तर्गत शारीरिक, मानसिक, यौनजन्य वा आर्थिक हिंसा विरुद्ध ९० दिनभित्र प्रहरी, न्यायिक समिति, महिला आयोग वा अदालतमा उजुरी दिई दफा ६ बमोजिम अन्तरिम संरक्षणात्मक आदेश पाउन सकिन्छ।',
    precedentRef: 'Domestic Violence (Offence and Punishment) Act 2066',
  },
  {
    id: 'cor_06',
    domain: 'labour',
    keywords: [
      'labour', 'labor', 'employment', 'employee', 'employer', 'worker', 'salary', 'wage',
      'fired', 'terminated', 'termination', 'dismiss', 'notice period', 'severance',
      'gratuity', 'provident fund', 'ssf', 'leave', 'maternity', 'श्रम', 'तलब', 'बर्खास्त', 'उपदान',
    ],
    actName: 'Labour Act 2074 (2017) & Social Security Act 2074',
    actNameNepali: 'श्रम ऐन, २०७४',
    section: 'Sections 10, 52-55, 131-133, 144 & 145',
    title: 'Employment Contracts, Wrongful Termination, Notice & Severance',
    summary:
      'Under Labour Act 2074, employers CANNOT fire workers arbitrarily without cause or procedure. Dismissal for gross misconduct (Sec 131) requires a formal charge and 7-day opportunity for written explanation (Sec 133). All other terminations require statutory notice or pay in lieu (Sec 144: 1 day up to 4 weeks service, 7 days up to 1 year, 30 days over 1 year). Retrenchment (Sec 145) requires 30 days notice to the Labour Office/union and 1 month basic salary per year of service. Workers can file complaints with the Labour Office and Labour Court.',
    summaryNepali:
      'श्रम ऐन, २०७४ अनुसार रोजगारदाताले बिना कारण श्रमिक निकाल्न पाउँदैनन्। दफा १३१ को खराब आचरणमा पनि दफा १३३ बमोजिम ७ दिनको स्पष्टीकरण मौका दिनुपर्छ। अन्य अवस्थामा दफा १४४ बमोजिम (१ वर्षभन्दा बढीमा ३० दिन) पूर्व सूचना वा तलब दिनुपर्दछ। अन्यायपूर्ण बर्खास्तगी विरुद्ध श्रम कार्यालय र श्रम अदालतमा उजुरी दिन सकिन्छ।',
    precedentRef: 'Labour Act 2074, Sections 131-148',
  },
  {
    id: 'cor_02',
    domain: 'corporate',
    keywords: ['company', 'incorporation', 'pvt ltd', 'ocr', 'moa', 'aoa', 'shareholder', 'director', 'agm', 'insolvency', 'कम्पनी', 'प्रबन्धपत्र', 'शेयरधनी'],
    actName: 'Companies Act 2063 (2006)',
    actNameNepali: 'कम्पनी ऐन, २०६३',
    section: 'Sections 3-6, 80, 139-140 & 161',
    title: 'Company Incorporation (OCR), Governance & Shareholder Remedies',
    summary:
      'Under Companies Act 2063: Private Ltd companies (1-101 shareholders) register online via Office of Company Registrar (OCR) by reserving a name, submitting MoA/AoA and citizenship copies, paying capital-based fees, then obtaining IRD PAN/VAT and local Ward business registration. Minority shareholders facing oppression can petition the High Court Commercial Bench (Sec 139-140). Appeals against OCR lie to High Court within 35 days (Sec 161).',
    summaryNepali:
      'कम्पनी ऐन २०६३ बमोजिम OCR पोर्टलमा नाम आरक्षण, प्रबन्धपत्र/नियमावली र नागरिकता पेश गरी कम्पनी दर्ता गरिन्छ। शेयरधनी विवादमा उच्च अदालत वाणिज्य इजलासमा निवेदन दिन सकिन्छ।',
    precedentRef: 'Companies Act 2063',
  },
  {
    id: 'cor_banking',
    domain: 'banking',
    keywords: ['check', 'cheque', 'bounce', 'bounced', 'dishonor', 'banking offence', 'loan default', 'bopa', 'चेक', 'बाउन्स', 'बैंकिङ कसूर'],
    actName: 'Banking Offence and Punishment Act 2064 & Negotiable Instruments Act 2034',
    actNameNepali: 'बैंकिङ कसूर तथा सजाय ऐन, २०६४ र विनिमय अधिकारपत्र ऐन, २०३४',
    section: 'BOPA Sec 3(c) & 15; NIA Sec 107A',
    title: 'Cheque Bounce Remedies (Criminal & Civil Routes)',
    summary:
      'Cheque bounce in Nepal has two remedies: (1) Criminal route under BOPA 2064 — obtain bank dishonor slip and file FIR at police station within 1 year (recovery of cheque amount + equal fine + imprisonment; subject to latest BOPA amendment procedures); (2) Civil route under Negotiable Instruments Act 2034 — send written notice and file civil suit in District Court within 5 years for principal + 10% p.a. interest.',
    summaryNepali:
      'चेक बाउन्समा १ वर्षभित्र प्रहरीमा बैंकिङ कसूर (२०६४) अन्तर्गत जाहेरी दिने वा ५ वर्षभित्र विनिमय अधिकारपत्र ऐन (२०३४) अन्तर्गत जिल्ला अदालतमा १० प्रतिशत ब्याज सहित देवानी फिराद दायर गर्ने दुई विकल्प छन्।',
    precedentRef: 'BOPA 2064 / NIA 2034',
  },
  {
    id: 'cor_tax',
    domain: 'taxation',
    keywords: ['tax', 'income tax', 'vat', 'tds', 'pan', 'ird', 'capital gains', 'customs', 'कर', 'आयकर', 'भ्याट', 'प्यान'],
    actName: 'Income Tax Act 2058 (2002) & Value Added Tax Act 2052 (1996)',
    actNameNepali: 'आयकर ऐन, २०५८ र मूल्य अभिवृद्धि कर ऐन, २०५२',
    section: 'Income Tax Act Sec 87-95A, 114-116 & VAT Act',
    title: 'Income Tax, Corporate Tax, TDS, VAT & Revenue Appeals',
    summary:
      'Administered by Inland Revenue Department (IRD): PAN mandatory for taxable income; general corporate tax 25%; standard VAT 13%; TDS applies on salaries, rent (10%), and service fees (deposit by 25th of next month). Tax assessments can be challenged via Administrative Review to IRD DG within 30 days and appeal to Revenue Tribunal within 35 days.',
    summaryNepali:
      'आयकर ऐन २०५८ र भ्याट ऐन २०५२ अनुसार प्यान/भ्याट दर्ता, १३% भ्याट र TDS नियम लागू हुन्छन्। कर निर्धारण विरुद्ध ३० दिनमा प्रशासकीय पुनरावलोकन र ३५ दिनमा राजस्व न्यायाधिकरणमा पुनरावेदन दिन सकिन्छ।',
    precedentRef: 'Income Tax Act 2058 / Revenue Tribunal Act 2031',
  },
  {
    id: 'cor_citizenship_imm',
    domain: 'immigration_citizenship',
    keywords: ['citizenship', 'nagarikta', 'nrn', 'passport', 'visa', 'overstay', 'immigration', 'deport', 'नागरिकता', 'राहदानी', 'भिसा', 'अध्यागमन'],
    actName: 'Nepal Citizenship Act 2063 (2080 Amendment) & Immigration Act 2049',
    actNameNepali: 'नेपाल नागरिकता ऐन, २०६३ र अध्यागमन ऐन, २०४९',
    section: 'Citizenship Act Sec 3, 7A; Immigration Act Sec 3-10',
    title: 'Nepali Citizenship by Descent, Mother Name, NRN & Visas',
    summary:
      'Under Section 3 of Nepal Citizenship Act 2063 (2080 Amendment), a child of a Nepali father OR mother acquires citizenship by descent; where father is unidentified, mother can submit a self-declaration. Section 7A provides NRN Citizenship (economic/social/cultural rights, no voting/political office) for former Nepalis/descendants holding non-SAARC foreign citizenship. Visas, work permits, and overstay fines/deportation are governed by Immigration Act 2049.',
    summaryNepali:
      'नेपाल नागरिकता ऐन, २०६३ (संशोधन २०८०) अनुसार आमा वा बाबु नेपाली भए वंशजको नागरिकता तथा बाबु पहिचान नभए आमाको स्वघोषणाबाट नागरिकता पाउन सकिन्छ। दफा ७क ले गैरआवासीय नेपाली नागरिकताको व्यवस्था गरेको छ। भिसा र अध्यागमन नियम अध्यागमन ऐन, २०४९ बमोजिम हुन्छन्।',
    precedentRef: 'Constitution Articles 11 & 14; Citizenship Act 2063',
  },
  {
    id: 'cor_consumer',
    domain: 'consumer',
    keywords: ['consumer', 'defective', 'expired', 'overcharge', 'black market', 'warranty', 'refund', 'adulteration', 'उपभोक्ता', 'कालोबजारी', 'क्षतिपूर्ति'],
    actName: 'Consumer Protection Act 2075 (2018)',
    actNameNepali: 'उपभोक्ता संरक्षण ऐन, २०७५',
    section: 'Sections 3, 11, 16, 41, 44 & 50',
    title: 'Consumer Rights, Unfair Trade & Consumer Court Compensation',
    summary:
      'Consumer Protection Act 2075 guarantees safe quality goods/services (Sec 3), mandatory billing (Sec 11), and bans misleading ads, hoarding, adulteration, and overcharging (Sec 16). Complaints can be filed with DoCSCP, and compensation claims must be filed within 6 months (Sec 50) before the Consumer Court (Sec 41/44).',
    summaryNepali:
      'उपभोक्ता संरक्षण ऐन, २०७५ अनुसार गुणस्तरीय वस्तु, बिल पाउने हक र क्षतिपूर्तिको व्यवस्था छ। हानि भएमा ६ महिनाभित्र उपभोक्ता अदालत वा वाणिज्य विभागमा उजुरी दिन सकिन्छ।',
    precedentRef: 'Consumer Protection Act 2075',
  },
  {
    id: 'cor_environment',
    domain: 'environment',
    keywords: ['environment', 'pollution', 'eia', 'iee', 'forest', 'wildlife', 'waste', 'polluter', 'वातावरण', 'प्रदूषण', 'वन'],
    actName: 'Environment Protection Act 2076 (2019)',
    actNameNepali: 'वातावरण संरक्षण ऐन, २०७६',
    section: 'BES / IEE / EIA Provisions & Polluter Pays Principle',
    title: 'Environmental Impact Assessment & Polluter Pays Liability',
    summary:
      'Environment Protection Act 2076 mandates BES, IEE (Schedule 1), or EIA (Schedule 2, MoFE approval) prior to executing covered projects. Under the Polluter Pays Principle and Constitution Article 30, polluters must bear cleanup/restoration costs and compensate affected victims.',
    summaryNepali:
      'वातावरण संरक्षण ऐन, २०७६ अनुसार परियोजना अघि IEE वा EIA स्वीकृति अनिवार्य छ र प्रदूषकले नै क्षतिपूर्ति तथा पुनर्स्थापना खर्च व्यहोर्नुपर्ने सिद्धान्त लागू हुन्छ।',
    precedentRef: 'Constitution Article 30 & EPA 2076',
  },
  {
    id: 'cor_ip',
    domain: 'intellectual_property',
    keywords: ['copyright', 'trademark', 'patent', 'design', 'piracy', 'plagiarism', 'brand', 'प्रतिलिपि', 'ट्रेडमार्क', 'पेटेन्ट'],
    actName: 'Copyright Act 2059 (2002) & Patent, Design and Trade Mark Act 2022',
    actNameNepali: 'प्रतिलिपि अधिकार ऐन, २०५९ र पेटेन्ट, डिजाइन र ट्रेडमार्क ऐन, २०२२',
    section: 'Copyright Act 2059 & PDTM Act 2022',
    title: 'Copyright, Trademark & Patent Protection in Nepal',
    summary:
      'Copyright arises automatically upon creation (life + 50 years, covering software, music, books) under Copyright Act 2059. Trademarks (7 yrs renewable), patents, and designs require registration at the Department of Industry (DoI) under PDTM Act 2022 to enforce infringement remedies.',
    summaryNepali:
      'प्रतिलिपि अधिकार ऐन, २०५९ ले सिर्जना र सफ्टवेयरको स्वतः संरक्षण गर्दछ भने ट्रेडमार्क र पेटेन्टको सुरक्षाका लागि उद्योग विभागमा दर्ता अनिवार्य छ।',
    precedentRef: 'Copyright Act 2059 / PDTM Act 2022',
  },
  {
    id: 'cor_civil_contract',
    domain: 'civil',
    keywords: ['contract', 'breach', 'agreement', 'damages', 'compensation', 'negligence', 'tort', 'debt', 'loan', 'tamasuk', 'karar', 'करार', 'तमसुक', 'ऋण', 'हर्जाना'],
    actName: 'Muluki Dewani Samhita 2074 (Contracts, Torts & Loans)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (करार र लेनदेन)',
    section: 'Sections 476-489, 504-544 & 672-684',
    title: 'Contract Enforcement, Breach Damages, Torts & Debt Recovery',
    summary:
      'Contracts are governed by Sections 504-544 (2-year limitation for breach damages/specific performance; Force Majeure under Sec 531). Loans over NPR 50,000 require a written Tamasuk (Sec 476-489; 10% p.a. interest cap; 10-year recovery limitation). Negligence/torts allow civil compensation under Sec 672-684.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ अनुसार करार भङ्गमा २ वर्ष र लिखित तमसुक ऋण असुलीमा १० वर्ष हदम्याद तथा अधिकतम १० प्रतिशत ब्याज सीमा छ।',
    precedentRef: 'Muluki Dewani Samhita 2074, Part 5',
  },
  {
    id: 'cor_05',
    domain: 'constitutional',
    keywords: ['constitution', 'fundamental', 'rights', 'writ', 'habeas corpus', 'mandamus', 'certiorari', 'संविधान', 'मौलिक हक', 'रिट', 'बन्दीप्रत्यक्षीकरण'],
    actName: 'Constitution of Nepal 2072 (2015)',
    actNameNepali: 'नेपालको संविधान, २०७२',
    section: 'Articles 16 - 48, Article 133 & Article 144',
    title: 'Fundamental Rights and Constitutional Writ Remedies',
    summary:
      'Part 3 (Articles 16-48) guarantees 31 fundamental rights including equality (Art 18), freedom (Art 17), justice/arrest safeguards (Art 20), property (Art 25), and privacy (Art 28). Under Articles 133 (Supreme Court) and 144 (High Court), citizens can file writs of Habeas Corpus, Mandamus, Certiorari, Prohibition, or Quo Warranto.',
    summaryNepali:
      'नेपालको संविधान २०७२ को धारा १६-४८ ले ३१ मौलिक हक र धारा १३३/१४४ ले बन्दीप्रत्यक्षीकरण, परमादेश, उत्प्रेषण आदि रिटको व्यवस्था गरेको छ।',
    precedentRef: 'Constitution of Nepal 2072',
  },
  {
    id: 'cor_admin_transport',
    domain: 'administrative_procurement',
    keywords: ['procurement', 'tender', 'bid', 'corruption', 'bribe', 'ciaa', 'rti', 'right to information', 'traffic', 'accident', 'license', 'hit and run', 'सार्वजनिक खरिद', 'भ्रष्टाचार', 'सूचनाको हक', 'दुर्घटना'],
    actName: 'Public Procurement Act 2063, Prevention of Corruption Act 2059, RTI Act 2064 & Motor Vehicles Act 2049',
    actNameNepali: 'सार्वजनिक खरिद ऐन २०६३, भ्रष्टाचार निवारण ऐन २०५९, सूचनाको हक ऐन २०६४ र सवारी ऐन २०४९',
    section: 'PPA 2063 / RTI Sec 7 / MVA Sec 161-163',
    title: 'Public Procurement, Anti-Corruption, RTI & Transport Law',
    summary:
      'Government tenders follow Public Procurement Act 2063 (7-day review + PPRC appeal). Corruption is investigated by CIAA under Prevention of Corruption Act 2059. Citizens can request public info within 15 days under RTI Act 2064. Road accidents and third-party compensation are governed by Motor Vehicles & Transport Management Act 2049 (Sec 161-163).',
    summaryNepali:
      'सरकारी ठेक्का सार्वजनिक खरिद ऐन २०६३, भ्रष्टाचार अख्तियार/विशेष अदालत (२०५९ ऐन), सूचनाको हक १५ दिन (२०६४ ऐन) र सवारी दुर्घटना सवारी ऐन २०४९ बमोजिम चल्दछन्।',
    precedentRef: 'PPA 2063 / RTI 2064 / MVA 2049',
  },
];

const GENERAL_LEGAL_ENTRY: LegalCorpusEntry = {
  id: 'cor_general',
  domain: 'general_nepal_law',
  keywords: [],
  actName: 'Laws of Nepal (Constitution 2072 & Muluki Codes 2074)',
  actNameNepali: 'नेपालको प्रचलित कानुन (संविधान २०७२ तथा मुलुकी संहिताहरू २०७४)',
  section: 'Relevant Statutory Provisions',
  title: 'General Nepalese Legal Framework',
  summary:
    'Under the legal framework of Nepal, constitutional rights are governed by the Constitution of Nepal 2072, civil and family obligations by Muluki Dewani Samhita 2074, and criminal offences and procedure by Muluki Aparadh Samhita 2074 and Criminal Procedure Code 2074, alongside specialized sectoral Acts.',
  summaryNepali:
    'नेपालको संविधान २०७२, मुलुकी देवानी संहिता २०७४, मुलुकी अपराध संहिता २०७४ र सम्बन्धित विशेष ऐनहरू अनुसार कानुनी अधिकार र उपचार प्राप्त हुन्छ।',
  precedentRef: 'Nepal Law Commission (lawcommission.gov.np)',
};

export class NepaliLegalRagService {
  static matchMultipleEntries(query: string, limit: number = 3): {
    entries: LegalCorpusEntry[];
    isDirectMatch: boolean;
  } {
    const qLower = query.toLowerCase();
    const cyberSignal = /(cyber|online|internet|social media|facebook|tiktok|instagram|whatsapp|hack|digital|electronic|data breach|privacy|साइबर|अनलाइन|ह्याक|विद्युतीय)/i.test(qLower);

    const scored = NEPALI_LEGAL_CORPUS.map((entry) => {
      if (entry.requireStrongDomainCue && entry.domain === 'cyber' && !cyberSignal) {
        return { entry, score: 0 };
      }
      let score = 0;
      for (const kw of entry.keywords) {
        const k = kw.toLowerCase();
        if (qLower.includes(k)) {
          score += k.includes(' ') ? 2.5 : 1.5;
        }
      }
      return { entry, score };
    })
      .filter((x) => x.score > 0)
      .sort((a, b) => b.score - a.score);

    if (scored.length === 0) {
      return { entries: [GENERAL_LEGAL_ENTRY], isDirectMatch: false };
    }
    return {
      entries: scored.slice(0, limit).map((x) => x.entry),
      isDirectMatch: true,
    };
  }

  static processQuery(query: string, language: 'en' | 'ne' = 'en') {
    const { entries, isDirectMatch } = this.matchMultipleEntries(query, 3);
    const primaryEntry = entries[0];
    const citations = entries.map((e) => `${e.actName} - ${e.section}`);
    if (primaryEntry.precedentRef) {
      citations.push(primaryEntry.precedentRef);
    }

    const isNepali = language === 'ne' || /[\u0900-\u097F]/.test(query);
    const baseSummary = isNepali ? primaryEntry.summaryNepali : primaryEntry.summary;
    const disclaimer = isNepali
      ? '⚠️ कानुनी अस्वीकरण: यो सूचना केवल शैक्षिक तथा सामान्य जानकारीको लागि हो। यसलाई औपचारिक कानुनी सल्लाह नमान्नुहोस्।'
      : '⚠️ Legal Disclaimer: This AI-generated response is for informational purposes only and does not constitute formal legal counsel.';

    return {
      query,
      response: `${baseSummary}\n\n📚 Statutory Citation:\n• ${citations.join('\n• ')}\n\n${disclaimer}`,
      matchedEntry: primaryEntry,
      matchedEntries: entries,
      citations: Array.from(new Set(citations)),
      confidenceScore: isDirectMatch ? 0.92 : 0.65,
      isDirectMatch,
      disclaimer,
    };
  }
}
