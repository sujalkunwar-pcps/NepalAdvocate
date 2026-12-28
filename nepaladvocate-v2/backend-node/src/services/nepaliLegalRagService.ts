export interface LegalCorpusEntry {
  id: string;
  domain: string;
  keywords: string[];
  requireStrongDomainCue?: boolean;
  actName: string;
  actNameNepali: string;
  section: string;
  title: string;
  titleNepali: string;
  directRule: string;
  directRuleNepali: string;
  directRuleRoman: string;
  summary: string;
  summaryNepali: string;
  summaryRoman: string;
  actionSteps: string[];
  actionStepsNepali: string[];
  actionStepsRoman: string[];
  keyDocuments: string[];
  missingFactsHints: string[];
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
    titleNepali: 'लागू औषध सेवन, ओसारपसार र पक्राउ अधिकार',
    directRule: 'Penalties depend strictly on substance type (cannabis vs. hard drugs) and exact forensic weight; dependent users may qualify for rehabilitation instead of prison.',
    directRuleNepali: 'सजाय लागू औषधको प्रकार (गाँजा/चरेश वा हिरोइन/अफिम) र तौलमा निर्भर हुन्छ; प्रयोगकर्तालाई सुधार केन्द्रमा पठाउन सकिने व्यवस्था छ।',
    directRuleRoman: 'Sajaya lagu ausadh ko prakar (ganja/charas ki heroin/afim) ra taul anusar hunchha; sewan garne lai sudhar kendra ma pathauna sakinchha.',
    summary:
      'Under Section 14 of the Narcotic Drugs (Control) Act 2033: (1) Cannabis (ganja/charas): consumption carries up to 1 month imprisonment or up to NPR 2,000 fine (court may order rehabilitation under Sec 18); possession/trafficking up to 50g carries up to 3 months or NPR 3,000 fine, scaling up to 2–10 years for >10kg. (2) Opium, coca, heroin (brown sugar), and hard drugs: consumption carries up to 1 year or NPR 10,000 fine; possession/trafficking up to 25g carries 5–10 years prison + NPR 5,000–25,000 fine; 25–100g carries 10–15 years; >100g carries 15 years to life. Under Constitution Art 20 and Criminal Procedure Code 2074, the accused has the right to know arrest grounds, consult a lawyer, demand forensic lab testing, and be produced before a judge within 24 hours.',
    summaryNepali:
      'लागू औषध (नियन्त्रण) ऐन, २०३३ को दफा १४ अनुसार गाँजा सेवनमा १ महिनासम्म कैद वा रु. २,००० जरिवाना र ५० ग्रामसम्ममा ३ महिनासम्म कैद वा रु. ३,००० जरिवाना हुन्छ (दफा १८ अनुसार सुधार केन्द्रमा पठाउन सकिने)। हिरोइन/अफिम २५ ग्रामसम्म भए ५–१० वर्ष कैद र जरिवाना तथा १०० ग्रामभन्दा बढीमा १५ वर्षदेखि जन्मकैदसम्म हुन्छ। संविधानको धारा २० अनुसार पक्राउको कारण जान्न पाउने, वकिल राख्न पाउने र २४ घण्टाभित्र अदालतमा पेश हुनुपर्ने हक रहन्छ।',
    summaryRoman:
      'Narcotic Drugs (Control) Act 2033 ko Dafa 14 anusar ganja sewan ma 1 mahina samma kaid wa Rs. 2,000 jaribana ra 50g samma ma 3 mahina kaid wa Rs. 3,000 jaribana hunchha (Dafa 18 anusar sudhar kendra ma pathauna sakinchha). Heroin/afim 25g samma bhaye 5-10 barsha kaid ra jaribana hunchha. Samvidhan ko Dhara 20 anusar 24 ghanta bhitra adalat ma pesh garnuparchha ra wakil rakhna painchha.',
    actionSteps: [
      'Engage a criminal defense lawyer immediately and insist on production before the District Court within 24 hours.',
      'Request an independent forensic/chemical weight and purity test (muchulka verification) of the seized substance.',
      'If the allegation is personal consumption, apply for rehabilitation/treatment referral under Section 18.',
    ],
    actionStepsNepali: [
      'तत्काल फौजदारी कानुन व्यवसायी नियुक्त गरी २४ घण्टाभित्र जिल्ला अदालतमा पेश गर्न माग गर्नुहोस्।',
      'बरामद पदार्थको मुचुल्का र विधिविज्ञान प्रयोगशाला (Forensic Lab) परीक्षण तौल यकिन गर्न माग गर्नुहोस्।',
      'व्यक्तिगत सेवनको अवस्था भए दफा १८ बमोजिम उपचार/सुधार केन्द्रमा पठाउन अदालतसमक्ष निवेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Turunta criminal lawyer rakhnuhos ra 24 ghanta bhitra District Court ma pesh garna maag garnuhos.',
      'Baramad padartha ko muchulka ra forensic lab taul parikshan yekin garna maag garnuhos.',
      'Sewan matra bhaye Dafa 18 anusar sudhar kendra ma pathauna adalat ma niwedan dinuhos.',
    ],
    keyDocuments: ['Arrest warrant / Thuna purji', 'Seizure muchulka', 'Forensic lab report', 'Medical/rehab assessment'],
    missingFactsHints: ['Exact substance type and seized weight', 'Whether the charge is personal consumption or trafficking/sale'],
    precedentRef: 'Nepal Law Commission — Narcotic Drugs (Control) Act 2033',
  },
  {
    id: 'cor_criminal',
    domain: 'criminal',
    keywords: [
      'criminal', 'murder', 'homicide', 'theft', 'chori', 'robbery', 'assault', 'kutpit',
      'marpit', 'fraud', 'thagi', 'scam', 'forgery', 'kirte', 'forged', 'kidnap', 'bail',
      'dharauti', 'jamanat', 'arrest', 'arrested', 'police', 'fir', 'jaheri', 'remand',
      'myaad thap', 'custody', 'jail', 'prison', 'samatyo', 'thuna', 'पक्राउ', 'चोरी',
      'ठगी', 'किर्ते', 'प्रहरी', 'धरौटी', 'जाहेरी', 'थुना', 'कुटपिट',
    ],
    actName: 'Muluki Aparadh Samhita 2074 & Criminal Procedure Code 2074',
    actNameNepali: 'मुलुकी अपराध संहिता, २०७४ र फौजदारी कार्यविधि संहिता, २०७४',
    section: 'Penal Code Sec 177-276; Procedure Code Sec 9-14, 67-68; Constitution Art 20',
    title: 'Criminal Offences, Police Arrest Safeguards, Remand & Bail',
    titleNepali: 'फौजदारी कसूर, पक्राउ अधिकार, म्याद थप र धरौटी',
    directRule: 'Police cannot detain anyone beyond 24 hours without court remand, and every accused has the constitutional right to legal counsel and bail evaluation under Sections 67–68.',
    directRuleNepali: 'प्रहरीले अदालतको अनुमति बिना २४ घण्टाभन्दा बढी थुनामा राख्न पाउँदैन; अभियुक्तलाई वकिल राख्न र दफा ६७–६८ बमोजिम धरौटी माग गर्न पाउने हक हुन्छ।',
    directRuleRoman: 'Prahari le adalat ko anumati bina 24 ghanta bhanda badhi thuna ma rakhna paudaina; wakil rakhna ra Dafa 67-68 anusar dharauti maag garna painchha.',
    summary:
      'Criminal offences in Nepal are governed by Muluki Aparadh Samhita 2074 (theft Sec 241, fraud Sec 249, forgery Sec 276, assault Sec 191, homicide Sec 177) and procedural rights by the Criminal Procedure Code 2074 and Constitution Article 20. Arrested persons must be informed of arrest grounds, allowed confidential legal counsel, and produced before a court within 24 hours (excluding travel time). Judicial remand (myaad thap) requires court approval, and bail (dharauti/jamanat) is evaluated during detention hearing (thunchhek) under Sections 67–68.',
    summaryNepali:
      'मुलुकी अपराध संहिता, २०७४ ले चोरी (दफा २४१), ठगी (दफा २४९), किर्ते (दफा २७६), कुटपिट (दफा १९१) जस्ता कसूर र सजाय तोकेको छ। फौजदारी कार्यविधि संहिता २०७४ र संविधानको धारा २० अनुसार पक्राउ परेको २४ घण्टाभित्र अदालतमा पेश गर्नुपर्ने, कानुन व्यवसायी राख्न पाउने र दफा ६७–६८ बमोजिम थुनछेक/धरौटीको प्रक्रिया हुन्छ।',
    summaryRoman:
      'Muluki Aparadh Samhita 2074 le chori (Dafa 241), thagi (Dafa 249), kirte (Dafa 276), kutpit (Dafa 191) jasta kasur toke ko chha. Samvidhan Dhara 20 ra Karyabidhi Samhita anusar 24 ghanta bhitra adalat ma pesh garnuparchha ra Dafa 67-68 anusar thunchhek/dharauti ko prakriya hunchha.',
    actionSteps: [
      'For victims: file an FIR (Jaheri Darkhast) at the nearest Police Office; if police refuse, submit to the District Government Attorney Office or CDO (Procedure Code Sec 4–5).',
      'For arrested persons: exercise right to silence until consulting a lawyer, verify arrest grounds (Thuna Purji), and challenge unlawful detention via Habeas Corpus in High/Supreme Court.',
      'During detention hearing (Thunchhek), submit bail/surety arguments and character/residence evidence under Sections 67–68.',
    ],
    actionStepsNepali: [
      'पीडितले नजिकको प्रहरी कार्यालयमा जाहेरी दरखास्त दिनुहोस्; प्रहरीले दर्ता नगरे सरकारी वकिल कार्यालय वा प्रजिअ समक्ष पेश गर्नुहोस्।',
      'पक्राउ परेमा थुना पुर्जी र कारण माग्नुहोस्, २४ घण्टाभित्र अदालतमा पेश गर्न लगाउनुहोस् वा बन्दीप्रत्यक्षीकरण रिट दायर गर्नुहोस्।',
      'थुनछेक बहसमा दफा ६७–६८ बमोजिम धरौटी/तारिखका लागि प्रमाण र स्थायी बसोबासको आधार पेश गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Pidit le najik ko prahari karyalaya ma jaheri dinuhos; darta nabhaye sarkari wakil karyalaya wa CDO ma pesh garnuhos.',
      'Pakrau parema thuna purji ra karan magnuhos, 24 ghanta bhitra adalat pesh garna lagaunuhos.',
      'Thunchhek bahas ma Dafa 67-68 anusar dharauti/tarikh ko lagi praman ra wakil marfat bahas garnuhos.',
    ],
    keyDocuments: ['FIR / Jaheri Darkhast', 'Thuna Purji (Arrest Notice)', 'Medical/injury report (if assault)', 'Citizenship & bail surety documents'],
    missingFactsHints: ['Whether you are the victim filing a complaint or the accused/arrested party', 'Exact offence alleged and current stage (arrest, remand, or chargesheet)'],
    precedentRef: 'Constitution of Nepal 2072, Article 20',
  },
  {
    id: 'cor_cyber',
    domain: 'cyber',
    requireStrongDomainCue: true,
    keywords: [
      'cyber', 'cybercrime', 'online', 'internet', 'social media', 'facebook', 'tiktok',
      'instagram', 'whatsapp', 'viber', 'messenger', 'hack', 'hacking', 'hacked', 'phishing',
      'digital', 'electronic', 'data breach', 'private photo', 'private photos', 'leaked photo', 'leaked photos', 'blackmail online',
      'cyber bureau', 'साइबर', 'विद्युतीय', 'ह्याक', 'अनलाइन', 'फेसबुक', 'टिकटक',
    ],
    actName: 'Electronic Transactions Act 2063 & Individual Privacy Act 2075',
    actNameNepali: 'विद्युतीय कारोबार ऐन, २०६३ र वैयक्तिक गोपनीयता ऐन, २०७५',
    section: 'ETA 2063 Sections 44–47 & Privacy Act 2075 Sections 3–11',
    title: 'Cyber Crimes, Online Harassment, Non-Consensual Photos & Hacking',
    titleNepali: 'साइबर अपराध, अनलाइन दुर्व्यवहार, ह्याकिङ र गोपनीयता',
    directRule: 'Publishing unlawful, defamatory, harassing, or non-consensual private content online violates ETA 2063 Section 47 and Privacy Act 2075, punishable by up to 5 years imprisonment and/or NPR 100,000 fine.',
    directRuleNepali: 'अनलाइनमा गाली, धम्की, चरित्रहत्या वा अनुमति बिना निजी फोटो/भिडियो प्रकाशन गर्नु विद्युतीय कारोबार ऐन २०६३ को दफा ४७ र गोपनीयता ऐन २०७५ विपरीत कसूर हो (५ वर्षसम्म कैद वा रु. १ लाख जरिवाना)।',
    directRuleRoman: 'Online ma gali, dhamki, charitrahatya wa anumati bina private photo/video halnu ETA 2063 Dafa 47 ra Privacy Act 2075 biparit kasur ho (5 barsha samma kaid wa Rs. 1 lakh jaribana).',
    summary:
      'Electronic Transactions Act 2063 applies specifically to computer systems, digital records, internet, and online offences: unauthorized access/hacking (Sections 44–46) carries up to 3 years prison or NPR 200,000 fine; publishing unlawful/defamatory/harassing/blackmailing material online (Section 47) carries up to 5 years prison or NPR 100,000 fine. Non-consensual sharing of private photos/data also violates the Individual Privacy Act 2075. Complaints are filed at Nepal Police Cyber Bureau (Bhotahiti, Kathmandu) or District Police Cyber Desk.',
    summaryNepali:
      'विद्युतीय कारोबार ऐन, २०६३ को दफा ४४–४७ कम्प्युटर, इन्टरनेट र सामाजिक सञ्जालबाट हुने साइबर अपराधमा लागू हुन्छ। ह्याकिङमा ३ वर्षसम्म कैद/रु. २ लाख जरिवाना र अनलाइन गाली, धम्की वा निजी फोटो दुरुपयोगमा दफा ४७ बमोजिम ५ वर्षसम्म कैद वा रु. १ लाख जरिवाना हुन्छ। साइबर ब्युरो भोटाहिटी वा जिल्ला प्रहरीमा उजुरी दिन सकिन्छ।',
    summaryRoman:
      'ETA 2063 ko Dafa 44-47 computer, internet ra social media bata hune cyber aparadh ma lagu hunchha. Hacking ma 3 barsha kaid ra online gali, dhamki wa private photo durupayog ma Dafa 47 anusar 5 barsha samma kaid wa Rs. 1 lakh jaribana hunchha. Cyber Bureau Bhotahiti wa jilla prahari ma ujuri dina sakinchha.',
    actionSteps: [
      'Preserve digital evidence immediately: take full-screen screenshots showing URLs, profile IDs, timestamps, and chat logs (do not delete messages).',
      'File a formal complaint at Nepal Police Cyber Bureau (Bhotahiti, Kathmandu) or your nearest District Police Office Cyber Desk (email: cyberbureau@nepalpolice.gov.np).',
      'Request takedown/blocking of the offending account or content through the Cyber Bureau and report in-platform.',
    ],
    actionStepsNepali: [
      'तत्काल डिजिटल प्रमाण सुरक्षित गर्नुहोस्: URL, प्रोफाइल आईडी, मिति र च्याटको स्क्रिनसट राख्नुहोस्।',
      'नेपाल प्रहरी साइबर ब्युरो (भोटाहिटी) वा नजिकको जिल्ला प्रहरी कार्यालयको साइबर डेस्कमा उजुरी दिनुहोस्।',
      'आपत्तिजनक सामग्री/खाता हटाउन साइबर ब्युरो मार्फत पत्राचार र प्लेटफर्ममा रिपोर्ट गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Turunta digital praman surakshit garnuhos: URL, profile ID, miti ra chat ko screenshot rakhnuhos.',
      'Nepal Police Cyber Bureau (Bhotahiti) wa najik ko Jilla Prahari Karyalaya ma ujuri dinuhos.',
      'Apattijanak samagri/account hatauna Cyber Bureau marfat karbahi ra platform ma report garnuhos.',
    ],
    keyDocuments: ['Screenshots with URL & timestamps', 'Chat/call recordings or threat logs', 'Your Citizenship copy', 'Account ownership proof'],
    missingFactsHints: ['Platform where the offence occurred (Facebook, TikTok, WhatsApp, email)', 'Whether private photos, financial scam, or account hacking is involved'],
    precedentRef: 'Nepal Police Cyber Bureau / ETA 2063',
  },
  {
    id: 'cor_tenancy',
    domain: 'property_land',
    keywords: [
      'tenancy', 'tenant', 'landlord', 'gharbeti', 'ghardhani', 'evict', 'eviction',
      'locked room', 'lock room', 'locked out', 'rent', 'rental', 'deposit', 'security deposit',
      'bahal', 'bhada', 'gharbahal', 'nikalna', 'nikalyo', 'derawal', 'utilities',
      'घरबेटी', 'घरधनी', 'बहाल', 'भाडा', 'धरौटी', 'डेरावाल', 'निकाल्न', 'ताला',
    ],
    actName: 'Muluki Dewani Samhita 2074 (House Rent & Tenancy)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (घरबहाल व्यवस्था)',
    section: 'Part 5, Chapter 9 (Sections 383–405) & Local Govt Operation Act 2074 Sec 47',
    title: 'House Rent, Tenancy Protection, Illegal Lockout & Deposit Refund',
    titleNepali: 'घरबहाल, कोठा तालाबन्दी, निष्कासन सूचना र धरौटी फिर्ता',
    directRule: 'A landlord cannot lock a tenant out, cut water/electricity, or evict without statutory grounds (Sec 401) and 35 days advance written notice (Sec 394/400).',
    directRuleNepali: 'घरबेटीले कानुनी आधार (दफा ४०१) र ३५ दिनको पूर्व लिखित सूचना बिना कोठामा ताला लगाउन, पानी/बत्ती काट्न वा जबरजस्ती निकाल्न पाउँदैनन्।',
    directRuleRoman: 'Gharbeti le kanuni aadhar (Dafa 401) ra 35 din ko purba likhit suchana bina kotha ma tala lagauna, pani/batti katna wa jabarjasti nikalna paudainan.',
    summary:
      'Under Sections 383–405 of Muluki Dewani Samhita 2074, a written rental agreement is mandatory if monthly rent exceeds NPR 20,000 (Sec 386). Landlords cannot arbitrarily lock rooms, seize belongings, or disconnect utilities (water/electricity); eviction requires valid statutory grounds (Sec 401: non-payment, misuse, or genuine personal residence need) and 35 days advance written notice (Sec 394/400). Security deposits must be refunded upon vacating after deducting genuine unpaid rent or proven damage. Disputes go to the Ward Office / Municipal Judicial Committee (Local Government Operation Act Sec 47) or District Court.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ३८३–४०५ अनुसार मासिक रु. २०,००० भन्दा बढी भाडामा लिखित सम्झौता अनिवार्य छ (दफा ३८६)। घरबेटीले कानुनी आधार (दफा ४०१) र ३५ दिनको पूर्व लिखित सूचना बिना ताला लगाउन वा बिजुली/पानी काटेर निकाल्न पाउँदैनन्। धरौटी फिर्ता र बहाल विवादमा स्थानीय वडा कार्यालय / न्यायिक समिति (स्थानीय सरकार सञ्चालन ऐन दफा ४७) वा जिल्ला अदालतमा उजुरी दिन सकिन्छ।',
    summaryRoman:
      'Muluki Dewani Samhita 2074 ko Dafa 383-405 anusar mahina ko Rs. 20,000 bhanda badhi bhada ma likhit samjhauta aniwarya chha (Dafa 386). Gharbeti le 35 din ko likhit suchana bina tala lagauna wa pani/batti katna paudainan. Dharauti firta ra bahal biwad ma Woda Karyalaya / Nyayik Samiti wa District Court ma ujuri dina sakinchha.',
    actionSteps: [
      'If locked out or utilities cut: immediately call Police (100) for interim peace/access restoration and document the lockout with video/photos.',
      'Send a formal written notice to the landlord demanding 35-day statutory notice or immediate security deposit refund.',
      'File a complaint before the Municipal/Rural Municipality Judicial Committee (Nyayik Samiti) via your Ward Office under Local Government Operation Act Sec 47, or file a civil suit in District Court.',
    ],
    actionStepsNepali: [
      'तालाबन्दी वा पानी/बत्ती काटिएमा तत्काल प्रहरी (१००) बोलाई मुचुल्का र भिडियो प्रमाण सुरक्षित गर्नुहोस्।',
      'घरबेटीलाई ३५ दिनको कानुनी सूचना वा धरौटी फिर्ताको लिखित माग पठाउनुहोस्।',
      'वडा कार्यालय मार्फत नगरपालिका/गाउँपालिकाको न्यायिक समिति (दफा ४७) वा जिल्ला अदालतमा उजुरी दर्ता गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Kotha ma tala lagaye wa pani/batti kate ma turunta Prahari (100) bolai video/photo praman rakhnuhos.',
      'Gharbeti lai 35 din ko kanuni suchana wa dharauti firta ko likhit maag pathaunuhos.',
      'Woda Karyalaya marfat Palika ko Nyayik Samiti (Dafa 47) wa District Court ma ujuri darta garnuhos.',
    ],
    keyDocuments: ['Written rent agreement (or bank/eSewa rent receipts)', 'Deposit payment proof', 'Photos/video of lockout or utility disconnection', 'Written notice/messages'],
    missingFactsHints: ['Monthly rent amount and whether a written agreement exists', 'Whether rent is unpaid or landlord gave 35-day written notice'],
    precedentRef: 'Local Government Operation Act 2074, Section 47',
  },
  {
    id: 'cor_01',
    domain: 'property_land',
    keywords: [
      'property', 'land', 'registration', 'malpot', 'lalpurja', 'deed', 'boundary', 'mohi',
      'kitta', 'rokka', 'likhat badar', 'land fraud', 'जग्गा', 'मालपोत', 'लालपुर्जा',
      'रजिष्ट्रेसन', 'कित्ता', 'रोक्का', 'लिखत बदर',
    ],
    actName: 'Muluki Dewani Samhita 2074, Lands Act 2021 & Land Revenue Act 2034',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४, भूमि सम्बन्धी ऐन, २०२१ र मालपोत ऐन, २०३४',
    section: 'Civil Code Sec 421; Land Revenue Act 2034; Penal Code Sec 249 & 276',
    title: 'Land Ownership (Lalpurja), Registration & Property Fraud Remedies',
    titleNepali: 'जग्गा स्वामित्व (लालपुर्जा), रजिष्ट्रेसन र जग्गा किर्ते/ठगी',
    directRule: 'Immovable property title transfers only upon registration at Malpot (Civil Code Sec 421); forged or fraudulent transfers can be annulled via Likhat Badar plus criminal prosecution.',
    directRuleNepali: 'अचल सम्पत्तिको स्वामित्व मालपोत कार्यालयमा रजिष्ट्रेसन पारित भएपछि मात्र सर्छ; किर्ते वा ठगीबाट भएको लिखत बदर गर्न र फौजदारी कारबाही चलाउन सकिन्छ।',
    directRuleRoman: 'Jagga ko swamitwa Malpot ma registration bhayepachhi matra sarchha; kirte wa thagi bata bhayeko likhat badar garna ra criminal karbahi chalauna sakinchha.',
    summary:
      'Under Section 421 of Muluki Dewani Samhita 2074 and the Land Revenue Act 2034, transfer of immovable property must be registered at the Land Revenue Office (Malpot) to pass valid title (Lalpurja). Fraudulent or forged land transfers trigger both a civil suit to void the deed (Likhat Badar) and criminal prosecution for forgery/fraud (Penal Code Sections 249 & 276). Immediate land freeze (Rokka) can be requested to prevent further resale.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ४२१ र मालपोत ऐन २०३४ अनुसार अचल सम्पत्तिको स्वामित्व हस्तान्तरण मालपोत कार्यालयमा रजिष्ट्रेसन पारित भएपछि मात्र मान्य हुन्छ। किर्ते वा ठगी गरी जग्गा बिक्री गरेमा लिखत बदरको देवानी र किर्ते/ठगीको फौजदारी मुद्दा चल्छ तथा मालपोतबाट जग्गा रोक्का गर्न सकिन्छ।',
    summaryRoman:
      'Muluki Dewani Samhita 2074 Dafa 421 ra Malpot Ain 2034 anusar jagga registration Malpot ma pass bhayepachhi matra manya hunchha. Kirte wa thagi garema Likhat Badar ko civil mudda ra kirte/thagi ko criminal mudda chalchha.',
    actionSteps: [
      'Apply immediately at the Land Revenue Office (Malpot) or District Court for land transaction freeze (Rokka) to block resale.',
      'File a civil suit for deed annulment (Likhat Badar) in the District Court within the statutory limitation.',
      'If signatures/documents were forged, simultaneously file an FIR (Jaheri) with Police for Forgery & Fraud (Penal Code Sec 249 & 276).',
    ],
    actionStepsNepali: [
      'जग्गा पुनः बिक्री हुन नदिन तत्काल मालपोत कार्यालय वा अदालत मार्फत जग्गा रोक्का (Rokka) गराउनुहोस्।',
      'जिल्ला अदालतमा लिखत बदर (Likhat Badar) को देवानी फिराद दर्ता गर्नुहोस्।',
      'हस्ताक्षर वा कागजात किर्ते भएको भए अपराध संहिता दफा २४९ र २७६ बमोजिम प्रहरीमा जाहेरी दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Jagga arko lai bikri huna nadina turunta Malpot wa adalat marfat jagga Rokka garaunuhos.',
      'District Court ma Likhat Badar ko civil firad darta garnuhos.',
      'Hastakshar wa kagajat kirte bhayeko bhaye Prahari ma Dafa 249/276 anusar jaheri dinuhos.',
    ],
    keyDocuments: ['Original Lalpurja & Tiro (tax) receipts', 'Certified copy of disputed Rajinama/deed from Malpot', 'Survey map (Naksa) / Field book'],
    missingFactsHints: ['Whether the disputed deed is already registered at Malpot', 'Whether the dispute involves boundary, forged signature, or unpaid sale price'],
    precedentRef: 'Land Revenue Act 2034 / Lands Act 2021',
  },
  {
    id: 'cor_03',
    domain: 'family',
    keywords: [
      'divorce', 'marriage', 'alimony', 'maintenance', 'mana chamal', 'custody',
      'child custody', 'anshbanda', 'partition', 'husband', 'wife', 'polygamy',
      'second marriage', 'सम्बन्ध', 'विच्छेद', 'विवाह', 'अंश', 'संरक्षकत्व', 'माना चामल', 'बहुविवाह',
    ],
    actName: 'Muluki Dewani Samhita 2074 (Family Law)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (पारिवारिक कानुन)',
    section: 'Part 3, Sections 93–104 & 205–254',
    title: 'Marriage, Divorce, Alimony, Property Partition & Child Custody',
    titleNepali: 'विवाह, सम्बन्ध विच्छेद, अंशबण्डा, माना चामल र बाल संरक्षण',
    directRule: 'Mutual consent divorce is granted without a 1-year wait; unilateral divorce requires statutory grounds and 1 year of court-facilitated mediation, with property partition (Sec 99) or alimony (Sec 100).',
    directRuleNepali: 'आपसी मञ्जुरीको सम्बन्ध विच्छेद तत्काल हुन्छ; एकतर्फी निवेदनमा कानुनी आधार र १ वर्षको मेलमिलाप अवधि पछि दफा ९९ बमोजिम अंशबण्डा वा दफा १०० बमोजिम माना चामल तय हुन्छ।',
    directRuleRoman: 'Aapasi manjury ko sambandh bichhed turunta hunchha; ektarfi mudda ma 1 barsha melmilap awadhi pachi Dafa 99 anusar anshabanda wa Dafa 100 anusar mana chamal tay hunchha.',
    summary:
      'Under Sections 93–104 of Muluki Dewani Samhita 2074: Mutual consent divorce (Sec 93) is granted without a 1-year wait. Unilateral petitions (Sec 94 husband / Sec 95 wife: 3+ years separation, cruelty, adultery, polygamy, marital rape) go through District Court mediation and a 1-year waiting period. The wife is entitled to equal property partition (Sec 99, unless divorce is caused by her adultery/cruelty) or alimony/monthly maintenance (Sec 100). Child custody (Sec 103): mother for under-5, mother priority for 5–10, child preference above 10. Appeals lie to the High Court within 30 days.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ को दफा ९३–१०४ बमोजिम आपसी मञ्जुरीको सम्बन्ध विच्छेद तत्काल हुन्छ भने एकतर्फी निवेदनमा मेलमिलाप र १ वर्षको प्रतीक्षा अवधि रहन्छ। दफा ९९ अनुसार अंशबण्डा, दफा १०० अनुसार माना चामल र दफा १०३ अनुसार ५ वर्ष मुनि आमा, ५–१० वर्षमा आमाको प्राथमिकता र १० वर्ष माथि बालकको इच्छा अनुसार संरक्षण तय हुन्छ।',
    summaryRoman:
      'Muluki Dewani Samhita 2074 Dafa 93-104 anusar aapasi manjury ma turunta divorce hunchha bhane ektarfi ma 1 barsha melmilap awadhi hunchha. Dafa 99 anusar anshabanda, Dafa 100 anusar mana chamal ra Dafa 103 anusar child custody tay hunchha.',
    actionSteps: [
      'File the divorce petition (and interim maintenance/property freeze if needed) at the District Court where the marriage/residence is registered.',
      'Submit marriage registration certificate, citizenship copies, and property/income details (Phantwari) for partition or alimony calculation.',
      'If appealing a District Court order, file at the High Court within 30 days.',
    ],
    actionStepsNepali: [
      'सम्बन्धित जिल्ला अदालतमा सम्बन्ध विच्छेद (र आवश्यक भए अन्तरिम माना चामल/सम्पत्ति रोक्का) को फिरादपत्र दर्ता गर्नुहोस्।',
      'विवाह दर्ता प्रमाणपत्र, नागरिकता, बच्चाको जन्मदर्ता र सम्पत्तिको फाँटवारी पेश गर्नुहोस्।',
      'जिल्ला अदालतको फैसला उपर चित्त नबुझे ३० दिनभित्र उच्च अदालतमा पुनरावेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Sambandhit District Court ma divorce (ra aawasyak bhaye interim mana chamal/sampatti rokka) ko firad darta garnuhos.',
      'Bihe darta, nagarikta, bachha ko janma darta ra sampatti phantwari pesh garnuhos.',
      'District Court ko faisala ma chitta nabujhe 30 din bhitra High Court ma appeal dinuhos.',
    ],
    keyDocuments: ['Marriage registration certificate', 'Citizenship certificates', 'Children birth certificates', 'Land/bank asset details (Phantwari)'],
    missingFactsHints: ['Whether both spouses consent or it is a contested/unilateral filing', 'Presence of minor children or joint/ancestral property'],
    precedentRef: 'Muluki Dewani Samhita 2074, Chapter 3',
  },
  {
    id: 'cor_07',
    domain: 'family',
    keywords: [
      'domestic violence', 'dowry', 'dahej', 'daijo', 'beat wife', 'beating', 'abuse',
      'gharelu himsa', 'घरेलु हिंसा', 'दाइजो', 'कुटपिट', 'मानसिक यातना',
    ],
    actName: 'Domestic Violence (Offence and Punishment) Act 2066 & Penal Code 2074',
    actNameNepali: 'घरेलु हिंसा (कसुर र सजाय) ऐन, २०६६ र अपराध संहिता २०७४',
    section: 'DV Act 2066 Sections 4, 6, 13 & Penal Code Section 118',
    title: 'Domestic Violence Protection Orders & Criminal Remedies',
    titleNepali: 'घरेलु हिंसा, अन्तरिम संरक्षण आदेश र सजाय',
    directRule: 'Victims of physical, mental, sexual, or economic domestic abuse can file within 90 days and obtain an immediate Court Interim Protection Order (Sec 6).',
    directRuleNepali: 'शारीरिक, मानसिक, यौनजन्य वा आर्थिक घरेलु हिंसा विरुद्ध ९० दिनभित्र उजुरी दिई अदालतबाट तत्काल अन्तरिम संरक्षणात्मक आदेश (दफा ६) पाउन सकिन्छ।',
    directRuleRoman: 'Sharirik, manasik, yaun wa aarthik gharelu himsa biruddha 90 din bhitra ujuri dii adalat bata turunta Interim Protection Order (Dafa 6) pauna sakinchha.',
    summary:
      'Domestic Violence (Offence and Punishment) Act 2066 covers physical, mental, sexual, and economic abuse within family relationships. Complaints must be filed within 90 days with Police (Women & Children Cell), Local Judicial Committee, National Women Commission, or directly in District Court (Sec 4). Courts can issue immediate Interim Protection Orders (Sec 6) barring the abuser from the home/contact and award compensation plus up to 6 months imprisonment or NPR 3,000–25,000 fine (Sec 13).',
    summaryNepali:
      'घरेलु हिंसा ऐन, २०६६ अन्तर्गत शारीरिक, मानसिक, यौनजन्य वा आर्थिक हिंसा विरुद्ध ९० दिनभित्र प्रहरी (महिला तथा बालबालिका सेल), न्यायिक समिति, महिला आयोग वा सिधै जिल्ला अदालतमा उजुरी दिई दफा ६ बमोजिम अन्तरिम संरक्षणात्मक आदेश र दफा १३ बमोजिम क्षतिपूर्ति तथा सजाय पाउन सकिन्छ।',
    summaryRoman:
      'Gharelu Himsa Ain 2066 antargat 90 din bhitra Prahari (Mahila Cell), Nyayik Samiti, Mahila Aayog wa sidhai District Court ma ujuri dii Dafa 6 anusar Interim Protection Order ra Dafa 13 anusar kshatipurti/sajaya pauna sakinchha.',
    actionSteps: [
      'Seek immediate safety and get a medical examination (injury report) from a government hospital if physically assaulted.',
      'File a complaint within 90 days at Police Women & Children Cell, National Women Commission (helpline 1145), Ward Judicial Committee, or directly in District Court.',
      'Request an Interim Protection Order under Section 6 for safe residence, medical expenses, and no-contact protection.',
    ],
    actionStepsNepali: [
      'तत्काल सुरक्षित स्थानमा जानुहोस् र कुटपिट भए सरकारी अस्पतालमा स्वास्थ्य जाँच (घाउजाँच केस फारम) गराउनुहोस्।',
      '९० दिनभित्र प्रहरी महिला सेल, राष्ट्रिय महिला आयोग (हेल्पलाइन ११४५), न्यायिक समिति वा सिधै जिल्ला अदालतमा उजुरी दिनुहोस्।',
      'दफा ६ बमोजिम सुरक्षित बसोबास र उपचार खर्च सहितको अन्तरिम संरक्षणात्मक आदेश माग गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Turunta surakshit thau ma januhos ra kutpit bhaye sarkari aspatal ma ghaunjanch garaunuhos.',
      '90 din bhitra Prahari Mahila Cell, Mahila Aayog (1145), Nyayik Samiti wa sidhai District Court ma ujuri dinuhos.',
      'Dafa 6 anusar surakshit basobas ra upachar kharcha sahit Interim Protection Order maag garnuhos.',
    ],
    keyDocuments: ['Medical / injury report', 'Photos, audio, or threat messages', 'Witness statements', 'Citizenship / relationship proof'],
    missingFactsHints: ['When the last incident occurred (90-day filing window)', 'Whether immediate shelter or protection order is needed'],
    precedentRef: 'Domestic Violence (Offence and Punishment) Act 2066',
  },
  {
    id: 'cor_06',
    domain: 'labour',
    keywords: [
      'labour', 'labor', 'employment', 'employee', 'employer', 'worker', 'salary', 'wage',
      'fired', 'terminate', 'terminated', 'termination', 'dismiss', 'dismissed', 'notice period',
      'severance', 'gratuity', 'provident fund', 'ssf', 'leave', 'maternity', 'overtime',
      'श्रम', 'तलब', 'बर्खास्त', 'उपदान', 'संचय कोष', 'जागिर', 'बिदा',
    ],
    actName: 'Labour Act 2074 (2017) & Contribution-Based Social Security Act 2074',
    actNameNepali: 'श्रम ऐन, २०७४ र योगदानमा आधारित सामाजिक सुरक्षा ऐन, २०७४',
    section: 'Labour Act Sections 10, 52–55, 131–133, 144, 145 & 163',
    title: 'Employment Contracts, Wrongful Termination, Unpaid Salary & Severance',
    titleNepali: 'रोजगारी सम्झौता, अन्यायपूर्ण बर्खास्तगी, तलब र उपदान',
    directRule: 'Employers cannot fire workers arbitrarily: misconduct requires a formal charge and 7-day explanation opportunity (Sec 133), and non-misconduct termination requires statutory notice/pay (Sec 144).',
    directRuleNepali: 'रोजगारदाताले बिना कारण वा प्रक्रिया बिना श्रमिक निकाल्न पाउँदैनन्; खराब आचरणमा पनि ७ दिनको स्पष्टीकरण मौका (दफा १३३) र अन्य अवस्थामा पूर्व सूचना/तलब (दफा १४४) अनिवार्य छ।',
    directRuleRoman: 'Employer le bina karan wa prakriya bina shramik nikalna paudainan; Dafa 133 anusar 7 din ko spashtikaran mauka ra Dafa 144 anusar purba suchana/talab aniwarya chha.',
    summary:
      'Under Labour Act 2074, employers CANNOT fire workers arbitrarily without cause or due procedure. Dismissal for misconduct (Sec 131) requires a formal written charge and a 7-day opportunity for explanation (Sec 133). Other terminations require statutory notice or pay in lieu (Sec 144: 1 day up to 4 weeks service, 7 days up to 1 year, 30 days over 1 year). Retrenchment (Sec 145) requires 30 days notice to the Labour Office/union and 1 month basic salary per year of service. Unpaid wages, leave encashment, and gratuity/SSF must be settled; disputes go to the Labour Office and Labour Court.',
    summaryNepali:
      'श्रम ऐन, २०७४ अनुसार रोजगारदाताले बिना कारण श्रमिक निकाल्न पाउँदैनन्। दफा १३१ को खराब आचरणमा पनि दफा १३३ बमोजिम ७ दिनको स्पष्टीकरण मौका दिनुपर्छ। अन्य अवस्थामा दफा १४४ बमोजिम (१ वर्षभन्दा बढीमा ३० दिन) पूर्व सूचना वा तलब दिनुपर्दछ। तलब, उपदान र अन्यायपूर्ण बर्खास्तगी विरुद्ध श्रम कार्यालय र श्रम अदालतमा उजुरी दिन सकिन्छ।',
    summaryRoman:
      'Labour Act 2074 anusar employer le bina karan shramik nikalna paudainan. Misconduct ma pani Dafa 133 anusar 7 din ko spashtikaran mauka dinuparchha ra aru awastha ma Dafa 144 anusar (1 barsha mathi 30 din) purba suchana wa talab dinuparchha. Shram Karyalaya ra Labour Court ma ujuri dina sakinchha.',
    actionSteps: [
      'Request written termination reasons and full settlement (unpaid salary, notice pay, accrued leave, gratuity/SSF) from HR/employer.',
      'Preserve appointment letter, salary slips/bank statements, attendance logs, and termination email/WhatsApp messages.',
      'File a formal complaint at the nearest Labour and Employment Office (Shram Karyalaya) for mediation/order, and appeal to the Labour Court if unresolved.',
    ],
    actionStepsNepali: [
      'रोजगारदातासँग लिखित बर्खास्तगी कारण तथा बाँकी तलब, सूचना अवधिको तलब, बिदा र उपदान/SSF हिसाब माग गर्नुहोस्।',
      'नियुक्ति पत्र, तलब बैंक स्टेटमेन्ट, हाजिरी र बर्खास्तगीको इमेल/म्यासेज प्रमाण सुरक्षित राख्नुहोस्।',
      'नजिकको श्रम तथा रोजगार कार्यालयमा उजुरी दिनुहोस् र समाधान नभए श्रम अदालतमा निवेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Employer sanga likhit termination karan ra baki talab, notice pay, bida ra upadan/SSF hisab maag garnuhos.',
      'Appointment letter, salary bank statement ra termination email/message praman surakshit rakhnuhos.',
      'Najik ko Shram Karyalaya ma ujuri dinuhos ra samadhan nabhaye Labour Court ma januhos.',
    ],
    keyDocuments: ['Appointment/employment letter', 'Salary bank statements / payslips', 'Termination letter or email/chat', 'Attendance records'],
    missingFactsHints: ['Length of service and whether a written contract exists', 'Whether any 7-day show-cause notice or notice pay was given'],
    precedentRef: 'Labour Act 2074, Sections 131–148',
  },
  {
    id: 'cor_02',
    domain: 'corporate',
    keywords: [
      'company', 'incorporation', 'register company', 'pvt ltd', 'public limited',
      'ocr', 'moa', 'aoa', 'shareholder', 'director', 'agm', 'insolvency',
      'कम्पनी', 'प्रबन्धपत्र', 'नियमावली', 'शेयरधनी', 'कम्पनी रजिष्ट्रार',
    ],
    actName: 'Companies Act 2063 (2006)',
    actNameNepali: 'कम्पनी ऐन, २०६३',
    section: 'Sections 3–6, 80, 139–140 & 161',
    title: 'Company Incorporation (OCR), Governance & Shareholder Remedies',
    titleNepali: 'कम्पनी दर्ता (OCR), सञ्चालन र शेयरधनी अधिकार',
    directRule: 'Private companies (1–101 shareholders) register online via OCR by reserving a name and filing MoA/AoA; shareholder oppression remedies lie before the High Court Commercial Bench (Sec 139–140).',
    directRuleNepali: 'प्राइभेट कम्पनी (१–१०१ शेयरधनी) OCR अनलाइन पोर्टलबाट नाम स्वीकृति र प्रबन्धपत्र/नियमावली पेश गरी दर्ता हुन्छ; शेयरधनी विवादमा उच्च अदालत वाणिज्य इजलासमा निवेदन दिन सकिन्छ।',
    directRuleRoman: 'Private company (1-101 shareholders) OCR online portal bata naam reserve gari MoA/AoA pesh garera darta hunchha; shareholder biwad ma High Court Commercial Bench ma niwedan dina sakinchha.',
    summary:
      'Under Companies Act 2063: Private Ltd companies (1–101 shareholders) register online via the Office of Company Registrar (OCR) by reserving a unique name, submitting MoA/AoA and notarized citizenship/passport copies, and paying capital-based registration fees, followed by IRD PAN/VAT and local Ward business registration. Minority shareholders facing oppression or mismanagement can petition the High Court Commercial Bench (Sec 139–140). Appeals against OCR decisions lie to the High Court within 35 days (Sec 161).',
    summaryNepali:
      'कम्पनी ऐन २०६३ बमोजिम OCR पोर्टलमा नाम आरक्षण, प्रबन्धपत्र/नियमावली र नागरिकता पेश गरी कम्पनी दर्ता गरिन्छ र त्यसपछि प्यान/भ्याट तथा वडा दर्ता गरिन्छ। शेयरधनी विवादमा दफा १३९–१४० बमोजिम उच्च अदालत वाणिज्य इजलासमा निवेदन दिन सकिन्छ।',
    summaryRoman:
      'Companies Act 2063 anusar OCR portal ma naam reserve, MoA/AoA ra nagarikta pesh gari company darta garinchha ra tyaspachi IRD PAN/VAT ra woda darta garinchha. Shareholder biwad ma Dafa 139-140 anusar High Court Commercial Bench ma niwedan dina sakinchha.',
    actionSteps: [
      'Check and reserve company name on the OCR CAMIS portal (application.ocr.gov.np).',
      'Prepare Memorandum of Association (MoA), Articles of Association (AoA), and shareholder citizenship/ID copies, and pay registration fee.',
      'After receiving Certificate of Incorporation, register for PAN/VAT at IRD and business license at the local Ward Office.',
    ],
    actionStepsNepali: [
      'OCR को अनलाइन पोर्टलमा कम्पनीको नाम जाँच र आरक्षण (Name Reservation) गर्नुहोस्।',
      'प्रबन्धपत्र (MoA), नियमावली (AoA) र शेयरधनीको नागरिकता सहित शुल्क बुझाई दर्ता प्रमाणपत्र लिनुहोस्।',
      'कम्पनी दर्ता पछि आन्तरिक राजस्व कार्यालय (IRD) मा PAN/VAT र स्थानीय वडामा व्यवसाय दर्ता गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'OCR ko online portal ma company ko naam check ra reserve garnuhos.',
      'MoA, AoA ra shareholder nagarikta sahit shulka bujhai Certificate of Incorporation linuhos.',
      'Company darta pachi IRD ma PAN/VAT ra local Woda ma business darta garnuhos.',
    ],
    keyDocuments: ['Proposed company names', 'MoA & AoA (2 copies)', 'Citizenship/Passport copies of promoters', 'Office lease agreement (for Ward/PAN)'],
    missingFactsHints: ['Whether registering a new Pvt Ltd / Public Ltd or resolving a shareholder/director dispute', 'Authorized capital and whether foreign investment (FDI) is involved'],
    precedentRef: 'Companies Act 2063',
  },
  {
    id: 'cor_banking',
    domain: 'banking',
    keywords: [
      'check', 'cheque', 'bounce', 'bounced', 'dishonor', 'dishonoured', 'banking offence',
      'loan default', 'bopa', 'collateral', 'auction', 'dhito', 'lilami',
      'चेक', 'बाउन्स', 'बैंकिङ कसूर', 'धितो', 'लिलामी',
    ],
    actName: 'Banking Offence and Punishment Act 2064 & Negotiable Instruments Act 2034',
    actNameNepali: 'बैंकिङ कसूर तथा सजाय ऐन, २०६४ र विनिमय अधिकारपत्र ऐन, २०३४',
    section: 'BOPA 2064 Sec 3(c) & 15; NIA 2034 Sec 107A',
    title: 'Cheque Bounce Remedies (Criminal & Civil Routes) and Bank Collateral',
    titleNepali: 'चेक बाउन्स (फौजदारी तथा देवानी उपचार) र बैंक धितो',
    directRule: 'A bounced cheque gives two distinct legal remedies: criminal prosecution under BOPA 2064 (within 1 year) or a civil recovery suit under NIA 2034 (within 5 years for principal + 10% p.a. interest).',
    directRuleNepali: 'चेक बाउन्समा १ वर्षभित्र प्रहरीमा बैंकिङ कसूर (२०६४) अन्तर्गत जाहेरी दिने वा ५ वर्षभित्र विनिमय अधिकारपत्र ऐन (२०३४) अन्तर्गत १० प्रतिशत ब्याज सहित देवानी फिराद दायर गर्ने दुई विकल्प छन्।',
    directRuleRoman: 'Cheque bounce ma 1 barsha bhitra Prahari ma BOPA 2064 antargat jaheri dine wa 5 barsha bhitra NIA 2034 antargat District Court ma 10% byaj sahit civil mudda garne dui bikalpa chhan.',
    summary:
      'Cheque bounce in Nepal has two remedies: (1) Criminal route under BOPA 2064 — obtain bank dishonor slip (3 times presentation or as per bank/NRB cheque dishonor rule), issue written notice, and file FIR at the police station within 1 year (recovery of cheque amount + equal fine + imprisonment); (2) Civil route under Negotiable Instruments Act 2034 (Sec 107A) — send written notice and file a civil suit in District Court within 5 years for principal + 10% p.a. interest.',
    summaryNepali:
      'चेक बाउन्समा १ वर्षभित्र प्रहरीमा बैंकिङ कसूर (२०६४) अन्तर्गत जाहेरी दिने (रकम बराबर जरिवाना र कैद) वा ५ वर्षभित्र विनिमय अधिकारपत्र ऐन (२०३४) दफा १०७क अन्तर्गत जिल्ला अदालतमा १० प्रतिशत ब्याज सहित देवानी फिराद दायर गर्ने दुई विकल्प छन्।',
    summaryRoman:
      'Cheque bounce ma 1 barsha bhitra Prahari ma Banking Offence Act 2064 anusar jaheri dine wa 5 barsha bhitra Negotiable Instruments Act 2034 Dafa 107A anusar District Court ma 10% byaj sahit civil firad darta garna sakinchha.',
    actionSteps: [
      'Present the cheque at the drawee bank and obtain the official written Dishonor Slip (Reason: Insufficient Funds / Account Closed).',
      'Send a formal written demand notice (30-day/reasonable notice) to the drawer demanding payment and keep postal/message proof.',
      'Within 1 year of dishonor, file an FIR at the Police Office under BOPA 2064, OR file a civil recovery suit in District Court under NIA 2034 within 5 years.',
    ],
    actionStepsNepali: [
      'बैंकमा चेक पेश गरी आधिकारिक बाउन्स/अस्वीकृत स्लिप (Dishonor Slip) लिनुहोस्।',
      'चेक काट्ने व्यक्तिलाई रकम भुक्तानीको लिखित सूचना पठाई प्रमाण सुरक्षित राख्नुहोस्।',
      '१ वर्षभित्र प्रहरीमा बैंकिङ कसूरको जाहेरी दिनुहोस् वा ५ वर्षभित्र जिल्ला अदालतमा विनिमय अधिकारपत्र ऐन अन्तर्गत देवानी फिराद दर्ता गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Bank ma cheque pesh gari official Dishonor Slip linuhos.',
      'Cheque katne byakti lai rakam tirna likhit suchana pathai praman rakhnuhos.',
      '1 barsha bhitra Prahari ma BOPA 2064 ko jaheri dinuhos wa 5 barsha bhitra District Court ma civil mudda garnuhos.',
    ],
    keyDocuments: ['Original bounced cheque', 'Bank Dishonor Slip(s)', 'Written payment demand notice', 'Underlying loan/business agreement or invoice'],
    missingFactsHints: ['Date the cheque was issued and dishonored (1-year criminal vs 5-year civil limitation)', 'Whether you obtained the bank dishonor slip'],
    precedentRef: 'BOPA 2064 / NIA 2034',
  },
  {
    id: 'cor_usury_coop',
    domain: 'banking_usury',
    keywords: [
      'meterbyaj', 'meter byaj', 'usury', 'anuchit lenden', 'excessive interest',
      'blank cheque', 'sahakari', 'cooperative', 'cooperative fraud', 'deposit stuck',
      'मिटरब्याज', 'अनुचित लेनदेन', 'सहकारी', 'सहकारी ठगी', 'खाली चेक',
    ],
    actName: 'Muluki Aparadh Samhita 2074 (Sec 249A - Usury) & Cooperatives Act 2074',
    actNameNepali: 'मुलुकी अपराध संहिता, २०७४ (दफा २४९क - अनुचित लेनदेन) र सहकारी ऐन, २०७४',
    section: 'Penal Code Sec 249A (2080 Amendment) & Cooperatives Act Sec 122–124',
    title: 'Meter-Byaj (Usury / Unfair Lending) & Cooperative Fraud Remedies',
    titleNepali: 'मिटरब्याज (अनुचित लेनदेन) र सहकारी ठगी विरुद्ध उपचार',
    directRule: 'Usury (Meter-Byaj / Anuchit Lenden)—charging excessive interest, inflating principal on Tamasuk, or coercing land transfer—is a criminal offence under Penal Code Sec 249A (up to 7 years prison).',
    directRuleNepali: 'अनुचित लेनदेन (मिटरब्याज)—बढी ब्याज लिने, तमसुकमा दोब्बर रकम लेख्ने वा धम्की दिई जग्गा हडप्ने कार्य अपराध संहिता दफा २४९क बमोजिम फौजदारी कसूर हो (७ वर्षसम्म कैद)।',
    directRuleRoman: 'Anuchit Lenden (Meter-byaj)—badhi byaj line, tamasuk ma badhi rakam lekhne wa jabarjasti jagga hadapne karya Penal Code Dafa 249A anusar criminal kasur ho (7 barsha samma kaid).',
    summary:
      'Under Section 249A of Muluki Aparadh Samhita 2074 (2080 Amendment), unfair lending (Anuchit Lenden / Meter-byaj)—such as creating fake/inflated Tamasuk deeds, charging interest above statutory limits, taking blank cheques, or seizing borrower land—is punishable by up to 7 years imprisonment and NPR 70,000 fine, and such deeds can be declared void. For Cooperative (Sahakari) deposit fraud, Cooperatives Act 2074 (Sec 122–124) & Penal Code fraud allow complaints to the Cooperative Department/Municipality, Police CIB/District Police, and asset recovery.',
    summaryNepali:
      'मुलुकी अपराध संहिता दफा २४९क (२०८० संशोधन) अनुसार वास्तविक भन्दा बढी रकमको तमसुक बनाउने, खाली चेक लिने वा अत्यधिक ब्याज असुल्ने अनुचित लेनदेन (मिटरब्याज) मा ७ वर्षसम्म कैद र रु. ७०,००० जरिवाना भई लिखत बदर हुन्छ। सहकारी ठगीमा सहकारी ऐन २०७४ दफा १२२–१२४ अनुसार सहकारी विभाग/स्थानीय तह र प्रहरीमा जाहेरी दिन सकिन्छ।',
    summaryRoman:
      'Penal Code Dafa 249A anusar badhi rakam ko tamasuk banaune, khali cheque line wa meter-byaj asulne karya ma 7 barsha samma kaid ra Rs. 70,000 jaribana hunchha ra likhat badar hunchha. Sahakari thagi ma Sahakari Bibhag/Palika ra Prahari ma jaheri dina sakinchha.',
    actionSteps: [
      'For Meter-Byaj: file a complaint at the District Administration Office (CDO) / Police under Penal Code Sec 249A with bank/payment receipts and witness proof.',
      'Request cancellation of inflated Tamasuk deeds or coerced land transfers.',
      'For Cooperative fraud: file a joint or individual complaint with the Cooperative Registrar/Municipality and Police with your passbook/FD receipts.',
    ],
    actionStepsNepali: [
      'मिटरब्याजमा भुक्तानी प्रमाण र साक्षी सहित जिल्ला प्रशासन कार्यालय (CDO) वा प्रहरीमा दफा २४९क बमोजिम उजुरी दिनुहोस्।',
      'अनुचित तमसुक वा जग्गा पास लिखत बदर गर्न माग गर्नुहोस्।',
      'सहकारी ठगीमा पासबुक/रसिद सहित सहकारी विभाग/स्थानीय तह र प्रहरीमा जाहेरी दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Meter-byaj ma bhuktani praman ra sakshi sahit CDO wa Prahari ma Dafa 249A anusar ujuri dinuhos.',
      'Anuchit tamasuk wa jagga likhat badar garna maag garnuhos.',
      'Sahakari thagi ma passbook/rasid sahit Sahakari Bibhag/Palika ra Prahari ma jaheri dinuhos.',
    ],
    keyDocuments: ['Payment/bank transfer receipts', 'Copy of Tamasuk or blank cheque details', 'Cooperative passbook / FD certificate', 'Witnesses or threat messages'],
    missingFactsHints: ['Whether it involves private usury (Meter-byaj) or a registered Cooperative (Sahakari)', 'Actual principal borrowed vs. amount written on Tamasuk'],
    precedentRef: 'Muluki Aparadh Samhita 2074 Sec 249A / Cooperatives Act 2074',
  },
  {
    id: 'cor_tax',
    domain: 'taxation',
    keywords: [
      'tax', 'income tax', 'vat', 'tds', 'pan', 'ird', 'capital gains', 'customs',
      'revenue tribunal', 'कर', 'आयकर', 'भ्याट', 'प्यान', 'राजस्व',
    ],
    actName: 'Income Tax Act 2058 (2002) & Value Added Tax Act 2052 (1996)',
    actNameNepali: 'आयकर ऐन, २०५८ र मूल्य अभिवृद्धि कर ऐन, २०५२',
    section: 'Income Tax Act Sec 87–95A, 114–116 & VAT Act 2052',
    title: 'Income Tax, Corporate Tax, TDS, VAT & Revenue Appeals',
    titleNepali: 'आयकर, भ्याट, TDS र कर पुनरावेदन',
    directRule: 'Standard VAT is 13%, general corporate tax is 25%, TDS must be deposited by the 25th of the next Nepali month, and tax assessments can be appealed within 30/35 days.',
    directRuleNepali: 'सामान्य भ्याट १३%, संस्थागत आयकर २५% र TDS अर्को महिनाको २५ गतेभित्र बुझाउनुपर्छ; कर निर्धारण विरुद्ध ३० दिनमा प्रशासकीय पुनरावलोकन र ३५ दिनमा राजस्व न्यायाधिकरणमा पुनरावेदन लाग्छ।',
    directRuleRoman: 'VAT 13%, corporate tax 25% ra TDS arko mahina ko 25 gate bhitra bujhaunuparchha; tax nirdharan biruddha 30 din ma IRD DG ra 35 din ma Revenue Tribunal ma appeal lagchha.',
    summary:
      'Administered by the Inland Revenue Department (IRD): PAN is mandatory for taxable income; general corporate tax is 25%; standard VAT is 13%; TDS applies on salaries, rent (10%), and service fees (deposit by 25th of next Nepali month). Disputed tax assessments can be challenged via Administrative Review to the IRD Director General within 30 days (Sec 114–115) and appealed to the Revenue Tribunal within 35 days (Sec 116).',
    summaryNepali:
      'आयकर ऐन २०५८ र भ्याट ऐन २०५२ अनुसार प्यान/भ्याट दर्ता, १३% भ्याट र TDS नियम लागू हुन्छन्। कर निर्धारण विरुद्ध ३० दिनमा आन्तरिक राजस्व विभागमा प्रशासकीय पुनरावलोकन र ३५ दिनमा राजस्व न्यायाधिकरणमा पुनरावेदन दिन सकिन्छ।',
    summaryRoman:
      'Income Tax Act 2058 ra VAT Act 2052 anusar PAN/VAT darta, 13% VAT ra TDS niyam lagu hunchhan. Kar nirdharan biruddha 30 din ma IRD ma prashasakiya punarawalokan ra 35 din ma Revenue Tribunal ma appeal dina sakinchha.',
    actionSteps: [
      'Register for PAN (or VAT if turnover crosses statutory threshold) via IRD Taxpayer Portal.',
      'File monthly/trimester VAT and TDS e-returns by the 25th of the following Nepali month to avoid interest/penalties.',
      'If disputing an amended tax assessment, file Administrative Review before IRD DG within 30 days (depositing required statutory portion) and appeal to Revenue Tribunal within 35 days.',
    ],
    actionStepsNepali: [
      'आन्तरिक राजस्व विभागको पोर्टलबाट PAN/VAT दर्ता र ई-रिटर्न समयमै पेश गर्नुहोस्।',
      'TDS र भ्याट अर्को महिनाको २५ गतेभित्र दाखिला गरी जरिवानाबाट बच्नुहोस्।',
      'कर निर्धारण विरुद्ध ३० दिनभित्र महानिर्देशक समक्ष प्रशासकीय पुनरावलोकन र ३५ दिनभित्र राजस्व न्यायाधिकरणमा पुनरावेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'IRD portal bata PAN/VAT darta ra e-return samay mai pesh garnuhos.',
      'TDS ra VAT arko mahina ko 25 gate bhitra dakhila garnuhos.',
      'Kar nirdharan biruddha 30 din ma IRD DG ra 35 din ma Revenue Tribunal ma appeal dinuhos.',
    ],
    keyDocuments: ['PAN/VAT certificate', 'Tax assessment order', 'Invoices, bank statements & audited financials', 'TDS deposit vouchers'],
    missingFactsHints: ['Whether this concerns individual salary/capital gains tax, business VAT/TDS, or a tax assessment appeal'],
    precedentRef: 'Income Tax Act 2058 / Revenue Tribunal Act 2031',
  },
  {
    id: 'cor_citizenship_imm',
    domain: 'immigration_citizenship',
    keywords: [
      'citizenship', 'nagarikta', 'nrn', 'passport', 'visa', 'overstay', 'immigration',
      'deport', 'mother name', 'नागरिकता', 'राहदानी', 'भिसा', 'अध्यागमन', 'गैरआवासीय',
    ],
    actName: 'Nepal Citizenship Act 2063 (2080 Amendment) & Immigration Act 2049',
    actNameNepali: 'नेपाल नागरिकता ऐन, २०६३ (२०८० संशोधन) र अध्यागमन ऐन, २०४९',
    section: 'Citizenship Act Sec 3, 7A; Immigration Act Sec 3–10; Constitution Art 11, 14',
    title: 'Nepali Citizenship by Descent, Mother Name, NRN Citizenship & Visas',
    titleNepali: 'वंशजको नागरिकता, आमाको नामबाट नागरिकता, NRN र भिसा नियम',
    directRule: 'Under Citizenship Act 2063 (2080 Amendment), a child of a Nepali father OR mother acquires citizenship by descent; NRN Citizenship (Sec 7A) grants economic/social/cultural rights.',
    directRuleNepali: 'नेपाल नागरिकता ऐन (२०८० संशोधन) अनुसार आमा वा बाबु नेपाली नागरिक भए वंशजको नागरिकता पाइन्छ र बाबु पहिचान नभए आमाको स्वघोषणाबाट नागरिकता प्राप्त हुन्छ।',
    directRuleRoman: 'Citizenship Act 2063 (2080 Amendment) anusar aama wa babu Nepali bhaye bansaj ko nagarikta painchha; NRN lai Dafa 7A anusar NRN nagarikta milchha.',
    summary:
      'Under Section 3 of Nepal Citizenship Act 2063 (2080 Amendment), any person whose father OR mother is a Nepali citizen at birth acquires citizenship by descent; where the father is unidentified, the mother may submit a self-declaration. Section 7A provides NRN Citizenship (economic, social, and cultural rights, excluding voting/political office) for former Nepalis/descendants holding non-SAARC foreign citizenship. Visas, work permits, and overstay fines/deportation are governed by Immigration Act 2049.',
    summaryNepali:
      'नेपाल नागरिकता ऐन, २०६३ (संशोधन २०८०) अनुसार आमा वा बाबु नेपाली भए वंशजको नागरिकता तथा बाबु पहिचान नभए आमाको स्वघोषणाबाट नागरिकता पाउन सकिन्छ। दफा ७क ले गैरआवासीय नेपाली नागरिकताको व्यवस्था गरेको छ। भिसा र अध्यागमन नियम अध्यागमन ऐन, २०४९ बमोजिम हुन्छन्।',
    summaryRoman:
      'Citizenship Act 2063 (2080 Amendment) Dafa 3 anusar aama wa babu Nepali bhaye bansaj ko nagarikta painchha ra babu pahichan nabhaye aama ko swaghoshana bata painchha. Dafa 7A ma NRN nagarikta ra Immigration Act 2049 ma visa/overstay niyam chhan.',
    actionSteps: [
      'Obtain Ward Office recommendation (Sifaris) and apply at the District Administration Office (DAO / CDO) with parents’ citizenship and birth registration.',
      'If DAO refuses unlawfully, challenge via Writ of Mandamus/Certiorari in the High Court.',
      'For visa overstay or extension, apply immediately at the Department of Immigration (Kalikasthan) to pay statutory late/overstay fees and regularize status.',
    ],
    actionStepsNepali: [
      'वडा कार्यालयको सिफारिस र जन्मदर्ता/आमाबाबुको नागरिकता सहित जिल्ला प्रशासन कार्यालय (DAO) मा निवेदन दिनुहोस्।',
      'कानुन विपरीत नागरिकता रोकेमा उच्च अदालतमा परमादेश रिट दायर गर्न सकिन्छ।',
      'भिसा म्याद नाघेमा अध्यागमन विभाग (कालिकास्थान) मा तुरुन्त सम्पर्क गरी जरिवाना तिरी नियमित गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Woda sifaris, janma darta ra aama/babu ko nagarikta sahit District Administration Office (DAO) ma niwedan dinuhos.',
      'Kanun biparit nagarikta rokema High Court ma Mandamus writ garna sakinchha.',
      'Visa overstay bhaye Department of Immigration ma turunta samparka garnuhos.',
    ],
    keyDocuments: ['Birth registration certificate', 'Father/Mother Nepali citizenship', 'Ward Office Sifaris', 'Passport & visa (for Immigration/NRN)'],
    missingFactsHints: ['Whether applying for Citizenship by Descent, NRN Citizenship, or Visa/Immigration issue'],
    precedentRef: 'Constitution Articles 11 & 14; Citizenship Act 2063',
  },
  {
    id: 'cor_foreign_employment',
    domain: 'foreign_employment',
    keywords: [
      'foreign employment', 'manpower', 'agency', 'agent', 'baideshik rojgar',
      'bidesh', 'work visa', 'dofe', 'passport seized', 'overcharge manpower',
      'वैदेशिक रोजगार', 'म्यानपावर', 'एजेन्ट', 'विदेश', 'श्रम स्वीकृति',
    ],
    actName: 'Foreign Employment Act 2064 (2007)',
    actNameNepali: 'वैदेशिक रोजगार ऐन, २०६४',
    section: 'Sections 43, 44, 55 & 64 (DoFE & Foreign Employment Tribunal)',
    title: 'Foreign Employment Fraud, Manpower Overcharging & Worker Protection',
    titleNepali: 'वैदेशिक रोजगार ठगी, म्यानपावर कारबाही र क्षतिपूर्ति',
    directRule: 'Sending workers abroad without a license, seizing passports unlawfully, or charging above government-approved fees/breaching contracts is punishable under Foreign Employment Act 2064 (Sec 43–44) with 150% compensation + prison.',
    directRuleNepali: 'इजाजत बिना विदेश पठाउने, राहदानी रोक्ने वा तोकिएको भन्दा बढी रकम लिई ठगी गर्ने म्यानपावर/एजेन्टलाई वैदेशिक रोजगार ऐन २०६४ दफा ४३–४४ अनुसार बिगो र ५०% थप क्षतिपूर्ति सहित कैद सजाय हुन्छ।',
    directRuleRoman: 'Bina license bidesh pathaune, passport rokne wa badhi rakam liera thagi garne manpower/agent lai Foreign Employment Act 2064 Dafa 43-44 anusar rakam + 50% thap kshatipurti ra kaid sajaya hunchha.',
    summary:
      'Under the Foreign Employment Act 2064, individuals/agents cannot recruit for foreign employment without a license (Sec 43: 3–7 years prison + NPR 300,000–500,000 fine), and licensed agencies cannot send workers on fake contracts, overcharge, or fail to deploy after taking money (Sec 44: full refund + 50% compensation + fine/prison). Complaints are filed at the Department of Foreign Employment (DoFE, Tahachal) or CDO (in districts), and prosecuted before the Foreign Employment Tribunal.',
    summaryNepali:
      'वैदेशिक रोजगार ऐन, २०६४ दफा ४३–४४ अनुसार इजाजत बिना रकम लिने वा म्यानपावरले सम्झौता विपरीत ठगी गरेमा लिएको रकम र ५० प्रतिशत थप क्षतिपूर्ति तथा कैद सजाय हुन्छ। उजुरी वैदेशिक रोजगार विभाग (ताहाचल) वा जिल्ला प्रशासन कार्यालयमा दिन सकिन्छ।',
    summaryRoman:
      'Foreign Employment Act 2064 Dafa 43-44 anusar thagi garne agent/manpower bata liyeko rakam + 50% thap kshatipurti ra kaid sajaya hunchha. Ujuri Department of Foreign Employment (Tahachal) wa CDO ma dina sakinchha.',
    actionSteps: [
      'Collect bank deposit slips, manpower receipts, passport copy, and WhatsApp/call evidence of payments made.',
      'File a complaint at the Department of Foreign Employment (DoFE, Tahachal, Kathmandu) or your District Administration Office (CDO).',
      'If stranded abroad or contract breached, contact the Nepali Embassy and Foreign Employment Board for rescue/compensation.',
    ],
    actionStepsNepali: [
      'बैंक भौचर, रसिद, राहदानी प्रतिलिपि र एजेन्ट/म्यानपावरसँगको च्याट प्रमाण सुरक्षित राख्नुहोस्।',
      'वैदेशिक रोजगार विभाग (ताहाचल) वा जिल्ला प्रशासन कार्यालय (CDO) मा उजुरी दर्ता गर्नुहोस्।',
      'विदेशमा अलपत्र परेमा नेपाली दूतावास र वैदेशिक रोजगार बोर्डमा उद्धारका लागि निवेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Bank voucher, rasid, passport copy ra agent/manpower sanga ko chat praman rakhnuhos.',
      'Department of Foreign Employment (Tahachal) wa CDO ma ujuri darta garnuhos.',
      'Bidesh ma alapatra parema Nepali Embassy ra Foreign Employment Board ma samparka garnuhos.',
    ],
    keyDocuments: ['Bank transfer / payment receipts', 'Passport & visa/offer letter copies', 'Manpower agreement / Shram Swikriti', 'Chat/audio evidence'],
    missingFactsHints: ['Whether money was paid to a registered manpower agency or an individual agent', 'Whether you are still in Nepal or already abroad'],
    precedentRef: 'Foreign Employment Act 2064',
  },
  {
    id: 'cor_consumer',
    domain: 'consumer',
    keywords: [
      'consumer', 'defective', 'expired', 'overcharge', 'black market', 'warranty',
      'refund', 'adulteration', 'fake product', 'उपभोक्ता', 'कालोबजारी', 'क्षतिपूर्ति', 'म्याद नाघेको',
    ],
    actName: 'Consumer Protection Act 2075 (2018)',
    actNameNepali: 'उपभोक्ता संरक्षण ऐन, २०७५',
    section: 'Sections 3, 11, 16, 41, 44 & 50',
    title: 'Consumer Rights, Defective Goods, Overcharging & Consumer Court',
    titleNepali: 'उपभोक्ता अधिकार, कमसल वस्तु, कालोबजारी र उपभोक्ता अदालत',
    directRule: 'Consumers have the right to safe goods, mandatory billing (Sec 11), and compensation claims within 6 months (Sec 50) before the Consumer Court.',
    directRuleNepali: 'उपभोक्तालाई गुणस्तरीय वस्तु, बिल पाउने हक (दफा ११) र हानि भएमा ६ महिनाभित्र उपभोक्ता अदालतमा क्षतिपूर्ति दाबी गर्ने हक (दफा ५०) छ।',
    directRuleRoman: 'Upabhokta lai gunastariya bastu, bill paune hak (Dafa 11) ra hani bhaye 6 mahina bhitra Consumer Court ma kshatipurti dabi garne hak (Dafa 50) chha.',
    summary:
      'Consumer Protection Act 2075 guarantees safe quality goods/services (Sec 3), mandatory billing (Sec 11), and bans misleading ads, hoarding, adulteration, and overcharging (Sec 16). Complaints can be filed with the Department of Commerce, Supplies & Consumer Protection (DoCSCP), and compensation claims must be filed within 6 months (Sec 50) before the Consumer Court (Sec 41/44).',
    summaryNepali:
      'उपभोक्ता संरक्षण ऐन, २०७५ अनुसार गुणस्तरीय वस्तु, बिल पाउने हक र क्षतिपूर्तिको व्यवस्था छ। हानि भएमा ६ महिनाभित्र उपभोक्ता अदालत वा वाणिज्य, आपूर्ति तथा उपभोक्ता संरक्षण विभागमा उजुरी दिन सकिन्छ।',
    summaryRoman:
      'Consumer Protection Act 2075 anusar gunastariya bastu, bill paune hak ra kshatipurti ko byawastha chha. Hani bhaye 6 mahina bhitra Consumer Court wa DoCSCP ma ujuri dina sakinchha.',
    actionSteps: [
      'Preserve the purchase bill/invoice, product packaging, expiry label, and photos/video of the defect.',
      'File a complaint with DoCSCP (toll-free 1137) or the local Market Monitoring Committee.',
      'File a compensation claim before the Consumer Court within 6 months of the cause of action (Sec 50).',
    ],
    actionStepsNepali: [
      'खरिद बिल, वस्तुको प्याकेजिङ/म्याद र कमजोरीको फोटो/भिडियो सुरक्षित राख्नुहोस्।',
      'वाणिज्य, आपूर्ति तथा उपभोक्ता संरक्षण विभाग (टोल-फ्री ११३७) वा स्थानीय बजार अनुगमन समितिमा उजुरी दिनुहोस्।',
      'हानि भएको ६ महिनाभित्र उपभोक्ता अदालतमा क्षतिपूर्ति दाबी दायर गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Kharid bill, product packaging ra defect ko photo/video surakshit rakhnuhos.',
      'DoCSCP (toll-free 1137) wa local market monitoring committee ma ujuri dinuhos.',
      'Hani bhayeko 6 mahina bhitra Consumer Court ma kshatipurti dabi garnuhos.',
    ],
    keyDocuments: ['Purchase bill/VAT invoice', 'Defective product & packaging', 'Warranty card / advertisement screenshot'],
    missingFactsHints: ['Whether you have the purchase bill/invoice', 'Date of purchase/loss (6-month limitation)'],
    precedentRef: 'Consumer Protection Act 2075',
  },
  {
    id: 'cor_environment',
    domain: 'environment',
    keywords: [
      'environment', 'pollution', 'eia', 'iee', 'forest', 'wildlife', 'waste',
      'polluter', 'noise pollution', 'वातावरण', 'प्रदूषण', 'वन',
    ],
    actName: 'Environment Protection Act 2076 (2019)',
    actNameNepali: 'वातावरण संरक्षण ऐन, २०७६',
    section: 'BES / IEE / EIA Provisions & Polluter Pays Principle; Constitution Art 30',
    title: 'Environmental Impact Assessment & Polluter Pays Liability',
    titleNepali: 'वातावरणीय प्रभाव मूल्याङ्कन (IEE/EIA) र प्रदूषक दायित्व',
    directRule: 'Projects require BES/IEE/EIA approval before execution, and under the Polluter Pays Principle & Constitution Art 30, polluters must compensate victims and restore damage.',
    directRuleNepali: 'परियोजना अघि BES/IEE/EIA स्वीकृति अनिवार्य छ र संविधानको धारा ३० तथा प्रदूषक दायित्व सिद्धान्त अनुसार प्रदूषकले क्षतिपूर्ति व्यहोर्नुपर्छ।',
    directRuleRoman: 'Project aghi BES/IEE/EIA swikriti aniwarya chha ra Polluter Pays Principle anusar pradushak le kshatipurti tirnuparchha.',
    summary:
      'Environment Protection Act 2076 mandates BES, IEE (Schedule 1), or EIA (Schedule 2, MoFE approval) prior to executing covered projects. Under the Polluter Pays Principle and Constitution Article 30, polluters must bear cleanup/restoration costs and compensate affected victims.',
    summaryNepali:
      'वातावरण संरक्षण ऐन, २०७६ अनुसार परियोजना अघि IEE वा EIA स्वीकृति अनिवार्य छ र प्रदूषकले नै क्षतिपूर्ति तथा पुनर्स्थापना खर्च व्यहोर्नुपर्ने सिद्धान्त लागू हुन्छ।',
    summaryRoman:
      'Environment Protection Act 2076 anusar IEE/EIA swikriti aniwarya chha ra pradushak le kshatipurti ra punarsthapana kharcha byahornuparchha.',
    actionSteps: [
      'Document pollution/damage with photos, lab/noise measurements, and medical/crop impact records.',
      'Complain to the local Municipality/Ward Office, Ministry of Forests and Environment (MoFE), or Department of Environment.',
      'Seek injunctive relief or compensation via District Court or Supreme Court Writ under Constitution Article 30.',
    ],
    actionStepsNepali: [
      'प्रदूषण र क्षतिको फोटो, स्वास्थ्य वा बाली क्षतिको प्रमाण संकलन गर्नुहोस्।',
      'स्थानीय तह, वातावरण विभाग वा वन तथा वातावरण मन्त्रालयमा उजुरी दिनुहोस्।',
      'संविधानको धारा ३० बमोजिम क्षतिपूर्ति र रोकथामको लागि अदालतमा निवेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Pradushan ra kshati ko photo ra medical/crop impact praman sankalan garnuhos.',
      'Local Palika, Department of Environment wa MoFE ma ujuri dinuhos.',
      'Constitution Art 30 anusar adalat ma kshatipurti ra roktham ko lagi niwedan dinuhos.',
    ],
    keyDocuments: ['Photos/videos of pollution', 'Medical or property damage reports', 'Project EIA/IEE status'],
    missingFactsHints: ['Type of pollution or project involved'],
    precedentRef: 'Constitution Article 30 & EPA 2076',
  },
  {
    id: 'cor_ip',
    domain: 'intellectual_property',
    keywords: [
      'copyright', 'trademark', 'patent', 'design', 'piracy', 'plagiarism',
      'brand', 'logo theft', 'प्रतिलिपि', 'ट्रेडमार्क', 'पेटेन्ट',
    ],
    actName: 'Copyright Act 2059 (2002) & Patent, Design and Trade Mark Act 2022',
    actNameNepali: 'प्रतिलिपि अधिकार ऐन, २०५९ र पेटेन्ट, डिजाइन र ट्रेडमार्क ऐन, २०२२',
    section: 'Copyright Act 2059 & PDTM Act 2022',
    title: 'Copyright, Trademark & Patent Protection in Nepal',
    titleNepali: 'प्रतिलिपि अधिकार, ट्रेडमार्क र पेटेन्ट संरक्षण',
    directRule: 'Copyright arises automatically upon creation (life + 50 years), whereas trademarks, patents, and designs require registration at the Department of Industry (DoI) for infringement enforcement.',
    directRuleNepali: 'प्रतिलिपि अधिकार सिर्जनासँगै स्वतः प्राप्त हुन्छ भने ट्रेडमार्क र पेटेन्टको सुरक्षाका लागि उद्योग विभाग (DoI) मा दर्ता अनिवार्य छ।',
    directRuleRoman: 'Copyright sirjana sangai swata prapta hunchha bhane trademark ra patent suraksha ko lagi Department of Industry (DoI) ma darta aniwarya chha.',
    summary:
      'Copyright arises automatically upon creation (life + 50 years, covering software, music, books) under Copyright Act 2059. Trademarks (7 years renewable), patents, and industrial designs require registration at the Department of Industry (DoI, Tripureshwor) under PDTM Act 2022 to enforce infringement remedies.',
    summaryNepali:
      'प्रतिलिपि अधिकार ऐन, २०५९ ले सिर्जना र सफ्टवेयरको स्वतः संरक्षण गर्दछ भने ट्रेडमार्क र पेटेन्टको सुरक्षाका लागि उद्योग विभागमा दर्ता अनिवार्य छ।',
    summaryRoman:
      'Copyright Act 2059 le sirjana ra software ko swata samrakshan garchha bhane trademark ra patent ko lagi DoI ma darta aniwarya chha.',
    actionSteps: [
      'For trademarks/logos/patents: file registration at the Department of Industry (Tripureshwor) and check prior marks.',
      'For copyright infringement: file a complaint at Police (with Nepal Copyright Registrar Office verification) and claim civil damages.',
      'For trademark infringement: petition DoI for administrative seizure/fine and injunction.',
    ],
    actionStepsNepali: [
      'ट्रेडमार्क/लोगो/पेटेन्टको लागि उद्योग विभाग (त्रिपुरेश्वर) मा दर्ता गर्नुहोस्।',
      'प्रतिलिपि अधिकार हननमा प्रहरी र प्रतिलिपि अधिकार रजिष्ट्रारको कार्यालयमा उजुरी दिनुहोस्।',
      'ट्रेडमार्क नक्कल भएमा उद्योग विभागमा रोक्का र जरिवानाको निवेदन दिनुहोस्।',
    ],
    actionStepsRoman: [
      'Trademark/logo/patent ko lagi Department of Industry (Tripureshwor) ma darta garnuhos.',
      'Copyright hanan ma Prahari ra Copyright Registrar Office ma ujuri dinuhos.',
      'Trademark nakkal bhaye DoI ma rokka ra jaribana ko niwedan dinuhos.',
    ],
    keyDocuments: ['DoI registration certificate (for trademark/patent)', 'Creation date & original work proof', 'Evidence of infringing copy'],
    missingFactsHints: ['Whether the dispute involves copyright (content/software) or trademark/brand/patent'],
    precedentRef: 'Copyright Act 2059 / PDTM Act 2022',
  },
  {
    id: 'cor_civil_contract',
    domain: 'civil',
    keywords: [
      'contract', 'breach', 'agreement', 'damages', 'compensation', 'negligence',
      'tort', 'debt', 'loan', 'tamasuk', 'karar', 'len den', 'lenden',
      'करार', 'तमसुक', 'ऋण', 'हर्जाना', 'लेनदेन', 'क्षतिपूर्ति',
    ],
    actName: 'Muluki Dewani Samhita 2074 (Contracts, Torts & Loans)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (करार र लेनदेन)',
    section: 'Sections 476–489, 504–544 & 672–684',
    title: 'Contract Enforcement, Breach Damages, Torts & Debt Recovery',
    titleNepali: 'करार कार्यान्वयन, हर्जाना र तमसुक ऋण असुली',
    directRule: 'Contract breach claims have a 2-year limitation (Sec 544), while written loan deeds (Tamasuk over NPR 50,000, max 10% p.a. interest) have a 10-year recovery limitation.',
    directRuleNepali: 'करार भङ्गमा २ वर्ष हदम्याद (दफा ५४४) र रु. ५०,००० भन्दा माथिको लिखित तमसुक ऋणमा अधिकतम १०% ब्याज र १० वर्ष हदम्याद लागू हुन्छ।',
    directRuleRoman: 'Karar bhanga ma 2 barsha hadmyad (Dafa 544) ra Rs. 50,000 mathi ko likhit tamasuk rin ma adhiktam 10% byaj ra 10 barsha hadmyad lagu hunchha.',
    summary:
      'Contracts are governed by Sections 504–544 of Muluki Dewani Samhita 2074 (2-year limitation for breach damages/specific performance; Force Majeure under Sec 531). Loans over NPR 50,000 require a written Tamasuk (Sec 476–489; 10% p.a. interest cap; 10-year recovery limitation; Ward/local certification required for certain personal deeds). Negligence/torts allow civil compensation under Sections 672–684.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ अनुसार करार भङ्गमा २ वर्ष (दफा ५४४) र लिखित तमसुक ऋण असुलीमा १० वर्ष हदम्याद तथा अधिकतम १० प्रतिशत ब्याज सीमा (दफा ४७६–४८९) छ। लापरबाही वा दुष्कृतिमा दफा ६७२–६८४ बमोजिम क्षतिपूर्ति दाबी गर्न सकिन्छ।',
    summaryRoman:
      'Muluki Dewani Samhita 2074 anusar karar bhanga ma 2 barsha ra likhit tamasuk rin asuli ma 10 barsha hadmyad tatha 10% byaj sima chha. Laparbahi/tort ma Dafa 672-684 anusar kshatipurti dabi garna sakinchha.',
    actionSteps: [
      'Send a formal written legal notice demanding contract performance or loan repayment within a fixed deadline.',
      'Calculate statutory limitation (2 years for contract breach, 10 years for written Tamasuk) before filing.',
      'File a civil suit (Firad) in the District Court for specific performance, damages, or principal + 10% interest recovery.',
    ],
    actionStepsNepali: [
      'करार पालना वा ऋण भुक्तानीको लागि निश्चित म्याद तोकी लिखित कानुनी सूचना पठाउनुहोस्।',
      'हदम्याद (करारमा २ वर्ष, तमसुक ऋणमा १० वर्ष) भित्रै जिल्ला अदालतमा फिरादपत्र दर्ता गर्नुहोस्।',
      'साँवा, १०% सम्म ब्याज र क्षतिपूर्ति वा करार कार्यान्वयनको मागदाबी पेश गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Karar palana wa rin bhuktani ko lagi likhit kanuni suchana pathaunuhos.',
      'Hadmyad (karar ma 2 barsha, tamasuk ma 10 barsha) bhitrai District Court ma firad darta garnuhos.',
      'Sanwa, 10% samma byaj ra kshatipurti dabi pesh garnuhos.',
    ],
    keyDocuments: ['Signed contract or written Tamasuk', 'Bank transfer / payment receipts', 'Breach notices & correspondence'],
    missingFactsHints: ['Whether there is a written agreement/Tamasuk and exact transaction dates', 'Amount involved'],
    precedentRef: 'Muluki Dewani Samhita 2074, Part 5',
  },
  {
    id: 'cor_defamation',
    domain: 'defamation',
    keywords: [
      'defamation', 'defame', 'libel', 'slander', 'reputation', 'character assassination',
      'gali beijjati', 'beijjati', 'false accusation', 'गाली बेइज्जती', 'मानहानि', 'चरित्रहत्या',
    ],
    actName: 'Muluki Aparadh Samhita 2074 (Defamation Chapter)',
    actNameNepali: 'मुलुकी अपराध संहिता, २०७४ (गाली बेइज्जती कसूर)',
    section: 'Sections 305, 306 & 307 (and ETA Sec 47 if online)',
    title: 'Defamation, Libel, Slander & False Accusations',
    titleNepali: 'गाली बेइज्जती, मानहानि र झूटो आरोप विरुद्ध उपचार',
    directRule: 'Intentionally harming another’s reputation via spoken/written false imputations is punishable under Penal Code Sec 305–307 (up to 2 years prison + NPR 20,000 fine; additional 1 year + NPR 10,000 if via electronic/mass media).',
    directRuleNepali: 'कसैको इज्जतमा धक्का पुर्‍याउने नियतले झूटो आरोप वा गाली बेइज्जती गरेमा अपराध संहिता दफा ३०५–३०७ अनुसार २ वर्षसम्म कैद र रु. २०,००० जरिवाना (मिडिया/विद्युतीय माध्यमबाट भए थप १ वर्ष र रु. १०,०००) तथा क्षतिपूर्ति हुन्छ।',
    directRuleRoman: 'Kasai ko ijjat ma dhakka puryaune gari jhuto aarop wa gali beijjati garema Penal Code Dafa 305-307 anusar 2 barsha samma kaid ra Rs. 20,000 jaribana (media/electronic bata bhaye thap 1 barsha) hunchha.',
    summary:
      'Under Muluki Aparadh Samhita 2074 Sections 305–307, defamation (Beijjati) carries up to 2 years imprisonment and NPR 20,000 fine (plus an extra 1 year and NPR 10,000 fine if published via mass media or electronic means, plus civil compensation). True statements made in good faith for public interest are a statutory defense. Note: If committed online/social media, ETA 2063 Sec 47 may also apply.',
    summaryNepali:
      'मुलुकी अपराध संहिता २०७४ दफा ३०५–३०७ अनुसार गाली बेइज्जतीमा २ वर्षसम्म कैद र रु. २०,००० जरिवाना (विद्युतीय/सञ्चार माध्यमबाट भए थप १ वर्ष कैद र रु. १०,००० जरिवाना) तथा क्षतिपूर्ति भराइन्छ। अनलाइनमा भए विद्युतीय कारोबार ऐन दफा ४७ समेत आकर्षित हुन सक्छ।',
    summaryRoman:
      'Muluki Aparadh Samhita 2074 Dafa 305-307 anusar gali beijjati ma 2 barsha kaid ra Rs. 20,000 jaribana (electronic/media bata bhaye thap 1 barsha) ra kshatipurti hunchha.',
    actionSteps: [
      'Preserve exact recordings, publications, witness names, or screenshots of the defamatory statement.',
      'File a private complaint (Phirad) in the District Court within 3 months of knowing the defamation (Sec 308 limitation), or at Cyber Bureau if online.',
      'Claim both criminal punishment and civil reputational compensation.',
    ],
    actionStepsNepali: [
      'गाली बेइज्जतीको अडियो/भिडियो, प्रकाशन, साक्षी वा स्क्रिनसट प्रमाण सुरक्षित राख्नुहोस्।',
      'थाहा पाएको मितिले ३ महिनाभित्र जिल्ला अदालतमा उजुरी/फिराद (वा अनलाइन भए साइबर ब्युरोमा) दर्ता गर्नुहोस्।',
      'सजायसँगै मानहानि क्षतिपूर्तिको मागदाबी प्रस्तुत गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Gali beijjati ko audio/video, prakashan, sakshi wa screenshot rakhnuhos.',
      'Thaha payeko 3 mahina bhitra District Court ma firad (wa online bhaye Cyber Bureau ma) darta garnuhos.',
      'Sajaya sangai manhani kshatipurti dabi garnuhos.',
    ],
    keyDocuments: ['Copy/recording of defamatory statement', 'Witness details', 'Proof of reputational/financial harm'],
    missingFactsHints: ['Whether the defamation happened offline/in-person or online/social media', 'Date of incident (3-month limitation under Sec 308)'],
    precedentRef: 'Muluki Aparadh Samhita 2074, Sections 305–308',
  },
  {
    id: 'cor_inheritance',
    domain: 'family_inheritance',
    keywords: [
      'inheritance', 'ancestral property', 'coparcener', 'aputali', 'daughter share',
      'widow share', 'will', 'ichhyapatra', 'parents property', 'अपुताली', 'अंशियार',
      'पैतृक सम्पत्ति', 'छोरीको अंश',
    ],
    actName: 'Muluki Dewani Samhita 2074 (Partition & Succession)',
    actNameNepali: 'मुलुकी देवानी संहिता, २०७४ (अंशबण्डा र अपुताली)',
    section: 'Part 3, Chapter 10 (Sec 205–236) & Chapter 11 (Sec 237–250)',
    title: 'Equal Ancestral Property Partition (Ansha) & Succession (Aputali)',
    titleNepali: 'पैतृक सम्पत्ति अंशबण्डा र अपुताली हक',
    directRule: 'Sons, daughters (including married daughters), husband, wife, father, and mother are equal coparceners (Anshiyar) in ancestral property under Civil Code Sec 205–206.',
    directRuleNepali: 'मुलुकी देवानी संहिता दफा २०५–२०६ अनुसार पैतृक सम्पत्तिमा पति, पत्नी, बाबु, आमा, छोरा र छोरी (विवाहित समेत) समान अंशियार हुन्छन्।',
    directRuleRoman: 'Civil Code Dafa 205-206 anusar paitrik sampatti ma pati, patni, babu, aama, chhora ra chhori (biwahit samet) saman anshiyar hunchhan.',
    summary:
      'Under Muluki Dewani Samhita 2074 Sections 205–236, husband, wife, father, mother, sons, and daughters are equal coparceners (Anshiyar) entitled to equal shares in ancestral property. A widow retains her husband’s share even if living separately (unless remarrying in specific contexts, subject to statutory rules). Self-earned property may be disposed of freely by the owner. Succession (Aputali) passes in statutory order of priority under Sections 237–250.',
    summaryNepali:
      'मुलुकी देवानी संहिता २०७४ दफा २०५–२०६ अनुसार बाबु, आमा, पति, पत्नी, छोरा र छोरी सबै समान अंशियार हुन्। स्वआर्जन सम्पत्ति व्यक्तिले स्वेच्छाले दिन सक्छन् भने पैतृक सम्पत्तिमा बराबर अंश लाग्छ। अपुताली हक दफा २३७–२५० बमोजिम प्राथमिकता क्रममा सर्छ।',
    summaryRoman:
      'Muluki Dewani Samhita 2074 Dafa 205-206 anusar babu, aama, pati, patni, chhora ra chhori sabai saman anshiyar hun. Swa-arjan sampatti afno ichha le dina sakinchha tara paitrik sampatti ma barabar ansha lagchha.',
    actionSteps: [
      'Gather family relationship certificate (Nata Pramanit), citizenship, and land/asset details (Phantwari).',
      'Attempt amicable family partition deed (Anshabanda Patra) registered at the Malpot Office.',
      'If denied, file a Partition Suit (Ansha Mudda) in the District Court requesting asset freeze (Rokka) and inventory (Phantwari).',
    ],
    actionStepsNepali: [
      'नाता प्रमाणित, नागरिकता र पैतृक सम्पत्तिको विवरण (लालपुर्जा/बैंक खाता) संकलन गर्नुहोस्।',
      'आपसी सहमतिमा मालपोत कार्यालयबाट अंशबण्डा लिखत पारित गर्न सकिन्छ।',
      'अंश नदिएमा जिल्ला अदालतमा अंश मुद्दा र सम्पत्ति रोक्काको निवेदन दर्ता गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Nata pramanit, nagarikta ra paitrik sampatti bibaran sankalan garnuhos.',
      'Aapasi sahamati ma Malpot bata anshabanda likhat pass garna sakinchha.',
      'Ansha nadiye District Court ma Ansha Mudda ra sampatti rokka ko niwedan dinuhos.',
    ],
    keyDocuments: ['Nata Pramanit (Relationship Certificate)', 'Lalpurja copies of ancestral land', 'Citizenship certificates'],
    missingFactsHints: ['Whether the property is ancestral (paitrik) or self-earned (swa-arjan)', 'Whether a partition deed was ever executed earlier'],
    precedentRef: 'Muluki Dewani Samhita 2074, Chapters 10–11',
  },
  {
    id: 'cor_sexual_child',
    domain: 'criminal_sexual',
    keywords: [
      'rape', 'sexual assault', 'sexual harassment', 'workplace harassment', 'molest',
      'minor child', 'under 18', 'child abuse', 'balatkar', 'yaun', 'बलात्कार', 'यौन दुर्व्यवहार', 'बालबालिका',
    ],
    actName: 'Muluki Aparadh Samhita 2074, Workplace Sexual Harassment Act 2071 & Children Act 2075',
    actNameNepali: 'मुलुकी अपराध संहिता २०७४, कार्यस्थलमा हुने यौनजन्य दुर्व्यवहार ऐन २०७१ र बालबालिका ऐन २०७५',
    section: 'Penal Code Sec 219–229; Workplace Harassment Act 2071; Children Act 2075',
    title: 'Sexual Offences, Workplace Harassment & Child Protection',
    titleNepali: 'यौन अपराध, कार्यस्थलमा यौन दुर्व्यवहार र बाल संरक्षण',
    directRule: 'Rape (Sec 219) carries 7 years to life imprisonment depending on victim age (absolute strict liability for under-18); workplace sexual harassment is actionable via employer complaint within 15 days or CDO within 70 days.',
    directRuleNepali: 'मुलुकी अपराध संहिता दफा २१९ अनुसार १८ वर्ष मुनिको बालिकासँग सहमति भए पनि बलात्कार मानिन्छ (७ वर्षदेखि जन्मकैदसम्म सजाय)। कार्यस्थलमा यौन दुर्व्यवहारमा १५ दिनभित्र रोजगारदाता वा ७० दिनभित्र प्रजिअ समक्ष उजुरी दिन सकिन्छ।',
    directRuleRoman: 'Penal Code Dafa 219 anusar 18 barsha muni ko balika sanga sahamati bhaye pani balatkar maninchha. Workplace sexual harassment ma 15 din bhitra employer wa 70 din bhitra CDO ma ujuri dina sakinchha.',
    summary:
      'Under Muluki Aparadh Samhita 2074 Section 219, rape is punishable by 7–20+ years (life imprisonment for victims under 10 or aggravated cases); any sexual act with a minor under 18 is statutory rape regardless of consent. The limitation to report rape is 2 years (3 years for minors after turning 18, under recent amendments). Workplace sexual harassment (Act 2071) allows complaints to the employer (15 days) or CDO (70 days). Child abuse is additionally protected under the Act Relating to Children 2075.',
    summaryNepali:
      'मुलुकी अपराध संहिता दफा २१९ अनुसार बलात्कारमा उमेर हेरी ७ वर्षदेखि जन्मकैदसम्म सजाय हुन्छ र १८ वर्ष मुनि सहमति अमान्य हुन्छ। कार्यस्थलमा यौन दुर्व्यवहार ऐन २०७१ अनुसार १५ दिनभित्र संस्था प्रमुख वा ७० दिनभित्र प्रजिअ समक्ष उजुरी दिन सकिन्छ।',
    summaryRoman:
      'Penal Code Dafa 219 anusar balatkar ma 7 barsha dekhi janmakaid samma sajaya hunchha ra 18 barsha muni sahamati amanya hunchha. Workplace harassment ma 15 din bhitra employer wa 70 din bhitra CDO ma ujuri dina sakinchha.',
    actionSteps: [
      'For sexual assault/rape: preserve physical/digital evidence (do not wash clothes/body before medical exam) and report immediately to Police (100) or One-Stop Crisis Management Center (OCMC) at a government hospital.',
      'For workplace harassment: submit a written complaint to the employer/HR within 15 days or directly to the District Administration Office (CDO) within 70 days.',
      'Request closed-hearing (in-camera) confidentiality and victim protection under Criminal Procedure Code.',
    ],
    actionStepsNepali: [
      'यौन हिंसा भएमा प्रमाण नष्ट नगरी तत्काल प्रहरी (१००) र सरकारी अस्पतालको OCMC केन्द्रमा स्वास्थ्य जाँच गराउनुहोस्।',
      'कार्यस्थलमा यौन दुर्व्यवहार भए १५ दिनभित्र रोजगारदाता वा ७० दिनभित्र प्रजिअ समक्ष लिखित उजुरी दिनुहोस्।',
      'गोप्य सुनुवाइ (बन्द इजलास) र पीडित संरक्षणको माग गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Yaun himsa bhaye praman nastha nagari turunta Prahari (100) ra aspatal ko OCMC ma janch garaunuhos.',
      'Workplace harassment ma 15 din bhitra employer wa 70 din bhitra CDO ma likhit ujuri dinuhos.',
      'Band izlas (in-camera hearing) ra pidit samrakshan maag garnuhos.',
    ],
    keyDocuments: ['Medical / OCMC forensic report', 'Messages, emails, or CCTV requests', 'Witness statements'],
    missingFactsHints: ['Whether the incident is criminal sexual assault or workplace harassment', 'Age of victim (minor vs adult)'],
    precedentRef: 'Muluki Aparadh Samhita 2074 Sec 219 / Workplace Harassment Act 2071',
  },
  {
    id: 'cor_05',
    domain: 'constitutional',
    keywords: [
      'constitution', 'fundamental', 'fundamental rights', 'writ', 'habeas corpus',
      'mandamus', 'certiorari', 'prohibition', 'quo warranto', 'constitutional',
      'संविधान', 'मौलिक हक', 'रिट', 'बन्दीप्रत्यक्षीकरण', 'परमादेश', 'उत्प्रेषण',
    ],
    actName: 'Constitution of Nepal 2072 (2015)',
    actNameNepali: 'नेपालको संविधान, २०७२',
    section: 'Articles 16–48 (Fundamental Rights), Article 133 & Article 144',
    title: 'Fundamental Rights and Constitutional Writ Remedies',
    titleNepali: 'मौलिक हक र संवैधानिक रिट उपचार',
    directRule: 'Part 3 (Articles 16–48) guarantees 31 Fundamental Rights, enforceable directly via Writs of Habeas Corpus, Mandamus, Certiorari, Prohibition, or Quo Warranto in the High Court (Art 144) or Supreme Court (Art 133).',
    directRuleNepali: 'नेपालको संविधान भाग ३ (धारा १६–४८) ले ३१ मौलिक हक सुनिश्चित गरेको छ, जसको हनन भएमा उच्च अदालत (धारा १४४) वा सर्वोच्च अदालत (धारा १३३) मा रिट दायर गर्न सकिन्छ।',
    directRuleRoman: 'Constitution Part 3 (Dhara 16-48) le 31 Fundamental Rights guarantee gareko chha; hanan bhaye High Court (Dhara 144) wa Supreme Court (Dhara 133) ma writ darta garna sakinchha.',
    summary:
      'Part 3 (Articles 16–48) guarantees 31 fundamental rights including dignity (Art 16), freedom (Art 17), equality (Art 18), justice/arrest safeguards (Art 20), property (Art 25), privacy (Art 28), and environment (Art 30). Under Articles 133 (Supreme Court) and 144 (High Court), citizens can file writs of Habeas Corpus, Mandamus, Certiorari, Prohibition, or Quo Warranto when no other effective statutory remedy exists.',
    summaryNepali:
      'नेपालको संविधान २०७२ को धारा १६–४८ ले ३१ मौलिक हक र धारा १३३ (सर्वोच्च अदालत) तथा धारा १४४ (उच्च अदालत) ले बन्दीप्रत्यक्षीकरण, परमादेश, उत्प्रेषण, प्रतिषेध र अधिकारपृच्छा रिटको व्यवस्था गरेको छ।',
    summaryRoman:
      'Constitution 2072 Dhara 16-48 le 31 maulik hak ra Dhara 133 (Supreme Court) / Dhara 144 (High Court) le Habeas Corpus, Mandamus, Certiorari jasta writ ko byawastha gareko chha.',
    actionSteps: [
      'Identify the specific Fundamental Right violated and verify whether an alternative statutory appeal exists.',
      'Draft a Writ Petition with supporting government orders/notices and file before the High Court (Art 144) or Supreme Court (Art 133, especially for constitutional validity/PIL).',
      'Request an Interim Order (Antarim Aadesh) if urgent irreparable harm is occurring.',
    ],
    actionStepsNepali: [
      'कुन मौलिक हक वा कानुनी अधिकार हनन भएको हो र वैकल्पिक उपचार भए/नभएको यकिन गर्नुहोस्।',
      'सरकारी निर्णय/सूचनाको प्रतिलिपि सहित उच्च अदालत (धारा १४४) वा सर्वोच्च अदालत (धारा १३३) मा रिट निवेदन दायर गर्नुहोस्।',
      'तत्काल अपूरणीय क्षति हुने अवस्था भए अन्तरिम आदेश (Interim Order) माग गर्नुहोस्।',
    ],
    actionStepsRoman: [
      'Kun maulik hak hanan bhayeko ho ra alternative upachar chha/chhaina yekin garnuhos.',
      'High Court (Dhara 144) wa Supreme Court (Dhara 133) ma writ niwedan darta garnuhos.',
      'Turunta kshati hune bhaye Interim Order maag garnuhos.',
    ],
    keyDocuments: ['Impugned government/authority decision or notice', 'Citizenship copy', 'Proof of right violation'],
    missingFactsHints: ['Which authority violated the right and whether an alternative appeal exists'],
    precedentRef: 'Constitution of Nepal 2072',
  },
  {
    id: 'cor_admin_transport',
    domain: 'administrative_procurement',
    keywords: [
      'procurement', 'tender', 'bidding', 'corruption', 'bribe', 'ghus', 'ciaa', 'akhtiyar',
      'right to information', 'traffic', 'accident', 'driving license', 'hit and run',
      'सार्वजनिक खरिद', 'भ्रष्टाचार', 'अख्तियार', 'सूचनाको हक', 'सवारी दुर्घटना',
    ],
    actName: 'Public Procurement Act 2063, Prevention of Corruption Act 2059, RTI Act 2064 & Motor Vehicles Act 2049',
    actNameNepali: 'सार्वजनिक खरिद ऐन २०६३, भ्रष्टाचार निवारण ऐन २०५९, सूचनाको हक ऐन २०६४ र सवारी ऐन २०४९',
    section: 'PPA 2063 Sec 47–50 / RTI Sec 7 / MVA Sec 161–163',
    title: 'Public Procurement, Anti-Corruption (CIAA), RTI & Road Accident Law',
    titleNepali: 'सार्वजनिक खरिद, भ्रष्टाचार (अख्तियार), सूचनाको हक र सवारी दुर्घटना',
    directRule: 'Tenders follow PPA 2063 (7-day review + PPRC appeal), corruption goes to CIAA, public info must be provided within 15 days under RTI Act 2064, and road accidents are governed by Motor Vehicles Act 2049 Sec 161–163.',
    directRuleNepali: 'सरकारी ठेक्का सार्वजनिक खरिद ऐन २०६३, भ्रष्टाचार अख्तियार (२०५९ ऐन), सूचनाको हक १५ दिन (२०६४ ऐन) र सवारी दुर्घटना सवारी तथा यातायात व्यवस्था ऐन २०४९ दफा १६१–१६३ बमोजिम चल्दछन्।',
    directRuleRoman: 'Government tender PPA 2063, bhrastachar CIAA (2059 Act), RTI 15 din (2064 Act) ra sawari durghatana Motor Vehicles Act 2049 Dafa 161-163 anusar chalchha.',
    summary:
      'Government tenders follow Public Procurement Act 2063 (7-day review before the public entity + appeal to Public Procurement Review Committee). Corruption/bribery by public officials is investigated by CIAA under Prevention of Corruption Act 2059 and tried in the Special Court. Citizens can request public info within 15 days under RTI Act 2064 (appeal to National Information Commission). Road accidents, hit-and-run liability, and third-party insurance compensation are governed by Motor Vehicles & Transport Management Act 2049 (Sec 161–163).',
    summaryNepali:
      'सरकारी ठेक्का सार्वजनिक खरिद ऐन २०६३, भ्रष्टाचार अख्तियार/विशेष अदालत (२०५९ ऐन), सूचनाको हक १५ दिन (२०६४ ऐन) र सवारी दुर्घटना तथा बीमा क्षतिपूर्ति सवारी ऐन २०४९ दफा १६१–१६३ बमोजिम चल्दछन्।',
    summaryRoman:
      'PPA 2063 le tender, Prevention of Corruption Act 2059 le CIAA/Special Court, RTI Act 2064 le 15 din ma suchana ra Motor Vehicles Act 2049 Dafa 161-163 le sawari durghatana niyaman garchha.',
    actionSteps: [
      'For RTI: submit a written request to the Information Officer (15-day response deadline); appeal to Office Chief (7 days) and National Information Commission (35 days).',
      'For corruption/bribery: report confidentially to CIAA (Tangal, helpline 107) with audio/video/document proof.',
      'For road accidents: obtain Police accident report (Muchulka), medical bills, and third-party insurance details for statutory compensation.',
    ],
    actionStepsNepali: [
      'सूचनाको हकको लागि सूचना अधिकारी समक्ष निवेदन दिनुहोस् (१५ दिनभित्र नदिए कार्यालय प्रमुख र राष्ट्रिय सूचना आयोगमा पुनरावेदन)।',
      'भ्रष्टाचार/घुस विरुद्ध प्रमाण सहित अख्तियार दुरुपयोग अनुसन्धान आयोग (टोल-फ्री १०७) मा उजुरी दिनुहोस्।',
      'सवारी दुर्घटनामा प्रहरी मुचुल्का, उपचार बिल र तेस्रो पक्ष बीमा विवरण सहित क्षतिपूर्ति प्रक्रिया अगाडि बढाउनुहोस्।',
    ],
    actionStepsRoman: [
      'RTI ko lagi Information Officer ma niwedan dinuhos (15 din ma nadiye NIC ma appeal).',
      'Bhrastachar/ghus biruddha CIAA (107) ma praman sahit ujuri dinuhos.',
      'Sawari durghatana ma Prahari muchulka, upachar bill ra third-party insurance sahit kshatipurti maag garnuhos.',
    ],
    keyDocuments: ['RTI application / tender notice / accident muchulka', 'Insurance & medical bills (for accidents)', 'Audio/documentary proof (for CIAA)'],
    missingFactsHints: ['Whether this involves a government tender, bribery/CIAA, RTI request, or road traffic accident'],
    precedentRef: 'PPA 2063 / RTI 2064 / MVA 2049',
  },
];

const GENERAL_LEGAL_ENTRY: LegalCorpusEntry = {
  id: 'cor_general',
  domain: 'general_nepal_law',
  keywords: [],
  actName: 'Laws of Nepal (Constitution 2072 & Muluki Codes 2074)',
  actNameNepali: 'नेपालको प्रचलित कानुन (संविधान २०७२ तथा मुलुकी संहिताहरू २०७४)',
  section: 'Constitution Art 16–48; Muluki Dewani & Aparadh Samhita 2074',
  title: 'General Nepalese Legal Framework',
  titleNepali: 'नेपालको सामान्य कानुनी ढाँचा',
  directRule: 'In Nepal, fundamental rights are governed by the Constitution 2072, civil/family/contract obligations by Muluki Dewani Samhita 2074, and criminal offences/procedure by Muluki Aparadh Samhita 2074 and Criminal Procedure Code 2074.',
  directRuleNepali: 'नेपालमा मौलिक हक संविधान २०७२, देवानी/पारिवारिक/करार विषय मुलुकी देवानी संहिता २०७४ र फौजदारी कसूर मुलुकी अपराध संहिता २०७४ बमोजिम चल्दछन्।',
  directRuleRoman: 'Nepal ma maulik hak Constitution 2072, civil/family/contract Muluki Dewani Samhita 2074 ra criminal mudda Muluki Aparadh Samhita 2074 anusar chalchhan.',
  summary:
    'Under the legal framework of Nepal, constitutional rights are governed by the Constitution of Nepal 2072, civil, property, family, and contract obligations by Muluki Dewani Samhita 2074, and criminal offences and procedure by Muluki Aparadh Samhita 2074 and Criminal Procedure Code 2074, alongside specialized sectoral Acts.',
  summaryNepali:
    'नेपालको संविधान २०७२, मुलुकी देवानी संहिता २०७४, मुलुकी अपराध संहिता २०७४ र सम्बन्धित विशेष ऐनहरू अनुसार कानुनी अधिकार र उपचार प्राप्त हुन्छ।',
  summaryRoman:
    'Nepal ko Samvidhan 2072, Muluki Dewani Samhita 2074, Muluki Aparadh Samhita 2074 ra bishesh ain haru anusar kanuni adhikar ra upachar prapta hunchha.',
  actionSteps: [
    'Clarify the specific facts (dates, written agreements, amounts, or authorities involved) to pinpoint the exact specialized Act.',
    'Preserve all written, financial, and digital records relevant to the dispute.',
    'Consult a licensed Nepal Bar Council advocate or local Legal Aid Committee (Baitalik Sahayata) if urgent filing is needed.',
  ],
  actionStepsNepali: [
    'सम्बन्धित मिति, लिखित सम्झौता, रकम वा निकायको विवरण स्पष्ट गरी विशेष ऐन यकिन गर्नुहोस्।',
    'विवादसँग सम्बन्धित सबै लिखित, बैंकिङ तथा डिजिटल प्रमाण सुरक्षित राख्नुहोस्।',
    'तत्काल कानुनी कारबाही आवश्यक भए नेपाल बार काउन्सिलमा दर्ता भएका कानुन व्यवसायी वा निःशुल्क कानुनी सहायता समितिमा परामर्श लिनुहोस्।',
  ],
  actionStepsRoman: [
    'Sambandhit miti, likhit samjhauta, rakam wa nikaya ko bibaran spashta garnuhos.',
    'Sabai likhit, banking ra digital praman surakshit rakhnuhos.',
    'Turunta karbahi aawasyak bhaye Nepal Bar Council ma darta wakil sanga paramarsha linuhos.',
  ],
  keyDocuments: ['Citizenship certificate', 'Relevant contracts, receipts, or notices', 'Digital/witness evidence'],
  missingFactsHints: ['Specific legal issue (property, family, employment, criminal, banking, or administrative)', 'Key dates and written documents'],
  precedentRef: 'Nepal Law Commission (lawcommission.gov.np)',
};

function escapeRegex(str: string): string {
  return str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function matchKeyword(qLower: string, keyword: string): boolean {
  const k = keyword.toLowerCase().trim();
  if (!k) return false;

  // Devanagari or non-ASCII keywords: direct substring match
  if (/[^\x00-\x7F]/.test(k)) {
    return qLower.includes(k);
  }

  // Multi-word ASCII phrase: word-boundary around the phrase
  if (k.includes(' ')) {
    const pattern = new RegExp(`\\b${escapeRegex(k)}\\b`, 'i');
    return pattern.test(qLower);
  }

  // Short ASCII tokens (<= 4 chars like pan, fir, rti, tax, bid, vat, tds, ird, ocr):
  // strict whole-word boundary to prevent false positives ("company" -> "pan", "fired" -> "fir", "partition" -> "rti")
  if (k.length <= 4) {
    const pattern = new RegExp(`\\b${escapeRegex(k)}\\b`, 'i');
    return pattern.test(qLower);
  }

  // Longer ASCII words (>= 5 chars): allow exact word or inflectional suffix (e.g., evict -> evicted/eviction, harass -> harassment)
  const stem = k.length >= 6 && /(?:ing|ed|es|s)$/.test(k) ? k : k;
  const pattern = new RegExp(`\\b${escapeRegex(stem)}[a-z]{0,4}\\b`, 'i');
  return pattern.test(qLower);
}

export interface RagMatchResult {
  entries: LegalCorpusEntry[];
  scores: number[];
  matchedKeywords: string[][];
  isDirectMatch: boolean;
}

export class NepaliLegalRagService {
  static matchMultipleEntries(query: string, limit: number = 4): RagMatchResult {
    const qLower = query.toLowerCase();
    const cyberSignal = /(cyber|cybercrime|online|internet|social media|facebook|tiktok|instagram|whatsapp|viber|messenger|hack|hacking|hacked|phishing|digital|electronic|data breach|private photo|leaked photo|साइबर|अनलाइन|ह्याक|विद्युतीय|फेसबुक|टिकटक)/i.test(qLower);

    const scored = NEPALI_LEGAL_CORPUS.map((entry) => {
      if (entry.requireStrongDomainCue && entry.domain === 'cyber' && !cyberSignal) {
        return { entry, score: 0, matched: [] as string[] };
      }
      let score = 0;
      const matched: string[] = [];
      for (const kw of entry.keywords) {
        if (matchKeyword(qLower, kw)) {
          score += kw.includes(' ') ? 3.2 : 1.6;
          matched.push(kw);
        }
      }
      return { entry, score, matched };
    })
      .filter((x) => x.score >= 1.5)
      .sort((a, b) => b.score - a.score);

    if (scored.length === 0) {
      return {
        entries: [GENERAL_LEGAL_ENTRY],
        scores: [0.5],
        matchedKeywords: [[]],
        isDirectMatch: false,
      };
    }

    const topScore = scored[0].score;
    // Keep genuinely relevant multi-domain entries without dragging in weak noise
    const filtered = scored.filter(
      (x, idx) => idx === 0 || x.score >= 3.0 || x.score >= topScore * 0.28
    );
    const selected = filtered.slice(0, limit);

    return {
      entries: selected.map((x) => x.entry),
      scores: selected.map((x) => x.score),
      matchedKeywords: selected.map((x) => x.matched),
      isDirectMatch: true,
    };
  }

  static processQuery(query: string, language: 'en' | 'ne' | 'ne-mixed' | 'ne-roman' = 'en') {
    const { entries, scores, matchedKeywords, isDirectMatch } = this.matchMultipleEntries(query, 4);
    const primaryEntry = entries[0];
    const citations = entries.map((e) => `${e.actName} (${e.section})`);
    if (primaryEntry.precedentRef) {
      citations.push(primaryEntry.precedentRef);
    }

    const isNepali = language === 'ne' || (language !== 'en' && language !== 'ne-roman' && /[\u0900-\u097F]/.test(query));
    const baseSummary = isNepali ? primaryEntry.summaryNepali : primaryEntry.summary;
    const disclaimer = isNepali
      ? 'कानुनी अस्वीकरण: यो जानकारी केवल सामान्य कानुनी सचेतनाको लागि हो, औपचारिक वकालत वा कानुनी प्रतिनिधित्व होइन।'
      : language === 'ne-roman'
      ? 'Aswikaran: Yo jankari samanya kanuni sachetanako lagi matra ho, aupacharik wakil paramarsha hoina.'
      : 'Legal Disclaimer: This response provides general information on Nepalese law and does not constitute formal legal representation.';

    const topScore = scores[0] || 0;
    const confidenceScore = isDirectMatch
      ? Math.min(0.96, Math.round((0.76 + Math.min(topScore, 8) * 0.025) * 100) / 100)
      : 0.58;

    const retrievalQuality = !isDirectMatch
      ? 'limited'
      : topScore >= 3.2 || entries.length > 1
      ? 'high'
      : 'sufficient';

    return {
      query,
      response: `${baseSummary}\n\nStatutory Citation:\n• ${citations.join('\n• ')}\n\n${disclaimer}`,
      matchedEntry: primaryEntry,
      matchedEntries: entries,
      scores,
      matchedKeywords,
      citations: Array.from(new Set(citations)),
      confidenceScore,
      retrievalQuality,
      isDirectMatch,
      disclaimer,
    };
  }
}
