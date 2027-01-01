// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_words.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppWordsHi extends AppWords {
  AppWordsHi([String locale = 'hi']) : super(locale);

  @override
  String get back => 'वापस';

  @override
  String get close => 'बंद करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get loading => 'खुल रहा है…';

  @override
  String get slow => 'धीमा कनेक्शन';

  @override
  String get offlineTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get offlineBody => 'इंटरनेट से जुड़ें और फिर कोशिश करें।';

  @override
  String get faultTitle => 'यह नहीं हो पाया';

  @override
  String get loadFault => 'यह लोड नहीं हुआ';

  @override
  String get faultBody => 'गड़बड़ी हमारी ओर से है। कृपया फिर कोशिश करें।';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'कल';

  @override
  String get yesterday => 'बीता कल';

  @override
  String get set => 'तय करें';

  @override
  String get hour => 'घंटा';

  @override
  String get minute => 'मिनट';

  @override
  String get halfOfDay => 'सुबह या दोपहर बाद';

  @override
  String get day => 'दिन';

  @override
  String get month => 'महीना';

  @override
  String get year => 'साल';

  @override
  String get sessionEnded => 'आप साइन आउट हैं। फिर से साइन इन करें।';

  @override
  String tab(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'owToday': 'आज',
      'owHouse': 'अस्पताल',
      'fdMore': 'और',
      'hvToday': 'मुलाकातें',
      'hvAsk': 'अनुरोध',
      'hvPeople': 'मरीज़',
      'hvMoney': 'कमाई',
      'dxToday': 'आज',
      'dxInbox': 'फ़ॉलो-अप',
      'dxPatients': 'मरीज़',
      'dxRound': 'राउंड',
      'owDay': 'क्लिनिक',
      'owApprove': 'हाँ या ना',
      'owStaff': 'लोग',
      'owClinic': 'क्लिनिक',
      'fdToday': 'कतार',
      'fdWeek': 'बुकिंग',
      'fdCalls': 'कॉल',
      'fdClose': 'हिसाब',
      'nuWard': 'वार्ड',
      'nuRound': 'दवाएँ',
      'nuTheatre': 'ऑपरेशन',
      'nuHandover': 'सौंपना',
      'nuQueue': 'कतार',
      'nuAsk': 'सामान',
      'lbSamples': 'सैंपल',
      'lbRound': 'संग्रह',
      'lbMachines': 'मशीनें',
      'lbVerify': 'हस्ताक्षर',
      'lbScans': 'स्कैन',
      'lbFormF': 'रजिस्टर',
      'pmQueue': 'काउंटर',
      'pmRefills': 'रिफ़िल',
      'pmStock': 'स्टॉक',
      'pmRegister': 'रजिस्टर',
      'blBills': 'बिल',
      'blStays': 'भर्ती',
      'blClaims': 'क्लेम',
      'blDay': 'हिसाब',
      'skStock': 'स्टॉक',
      'skOrders': 'ऑर्डर',
      'skAsks': 'माँगें',
      'mgHome': 'आज',
      'mgBeds': 'बेड',
      'mgDuty': 'ड्यूटी',
      'mgMachines': 'मशीनें',
      'chBoard': 'शाखाएँ',
      'chRules': 'नियम',
      'chItems': 'सामान',
      'emHome': 'इनबॉक्स',
      'emClinics': 'क्लिनिक',
      'stMe': 'मैं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get noInternet => 'इंटरनेट नहीं है';

  @override
  String noInternetSince(String at) {
    return 'इंटरनेट नहीं है, $at तक की जानकारी';
  }

  @override
  String get mayBeOld => 'इसमें कुछ जानकारी पुरानी हो सकती है';

  @override
  String mayBeOldSince(String at) {
    return 'इसमें कुछ जानकारी $at की है';
  }

  @override
  String get refresh => 'फिर लोड करें';

  @override
  String get needsInternet => 'इस पेज के लिए इंटरनेट चाहिए';

  @override
  String get needsInternetToo => 'इसके लिए इंटरनेट चाहिए';

  @override
  String get notLoaded => 'लोड नहीं हुआ';

  @override
  String tableRange(int from, int to, int of) {
    return '$of में से $from से $to';
  }

  @override
  String tableAll(int n) {
    return 'सभी $n दिख रहे हैं';
  }

  @override
  String get tableBefore => 'पिछला पेज';

  @override
  String get tableNext => 'अगला पेज';

  @override
  String tableSort(String column) {
    return '$column से क्रम में लगाएँ';
  }

  @override
  String tableUp(String column) {
    return '$column, बढ़ते क्रम में';
  }

  @override
  String tableDown(String column) {
    return '$column, घटते क्रम में';
  }

  @override
  String get billingBills => 'बिल';

  @override
  String billingBill(Object no) {
    return 'बिल $no';
  }

  @override
  String get billingIn => 'आज मिले';

  @override
  String get billingDue => 'बाकी';

  @override
  String get billingNone => 'अभी कोई बिल नहीं';

  @override
  String get billingAllPaid => 'सबने दे दिया';

  @override
  String get billingPaid => 'मिल गया';

  @override
  String get billingStillDue => 'बाकी है';

  @override
  String get billingTotal => 'कुल';

  @override
  String get billingReceipt => 'रसीद छापें';

  @override
  String billingTake(Object sum) {
    return '$sum लें';
  }

  @override
  String billingTaken(Object name) {
    return '$name ने दे दिया';
  }

  @override
  String get billingStays => 'वार्ड में';

  @override
  String billingStay(Object bed) {
    return 'बेड $bed';
  }

  @override
  String get billingNoStays => 'वार्ड में कोई नहीं';

  @override
  String get billingBed => 'बेड';

  @override
  String get billingWho => 'मरीज़';

  @override
  String get billingPayer => 'कौन देगा';

  @override
  String get billingFamily => 'परिवार';

  @override
  String get billingSoFar => 'अब तक';

  @override
  String get billingUsed => 'इस्तेमाल';

  @override
  String billingUsedSay(Object n) {
    return '$n% इस्तेमाल';
  }

  @override
  String billingPaidAhead(Object sum) {
    return '$sum पहले मिले';
  }

  @override
  String billingApproved(Object payer, Object sum) {
    return '$payer ने $sum मंज़ूर किए';
  }

  @override
  String billingPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'room': 'कमरा',
      'theatre': 'ऑपरेशन',
      'implant': 'इम्प्लांट',
      'medicines': 'दवाएँ',
      'tests': 'जाँचें',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get billingAsked => 'पूछा, इंतज़ार में';

  @override
  String get billingAskMore => 'बीमा से और माँगें';

  @override
  String get billingAskAhead => 'परिवार से एडवांस माँगें';

  @override
  String get billingClaims => 'क्लेम';

  @override
  String get billingClaim => 'क्लेम';

  @override
  String get billingNoClaims => 'यहाँ कोई क्लेम नहीं';

  @override
  String get billingShow => 'दिखाएँ';

  @override
  String billingMine(Object n) {
    return 'हमें करना $n';
  }

  @override
  String billingTheirs(Object n) {
    return 'उन्हें करना $n';
  }

  @override
  String get billingSum => 'रकम';

  @override
  String get billingSteps => 'रास्ता';

  @override
  String get billingNext => 'आगे';

  @override
  String billingStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'मंज़ूरी माँगी',
      'approved': 'मंज़ूर, वार्ड में',
      'papers': 'कागज़',
      'sent': 'भेजा, पैसा बाकी',
      'paid': 'मिल गया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String billingAnswerIn(Object n) {
    return '$n मिनट में जवाब';
  }

  @override
  String get billingPaperMissing => '1 कागज़ कम है';

  @override
  String billingCut(Object sum) {
    return '$sum काटे गए';
  }

  @override
  String billingUntil(Object when) {
    return 'जवाब $when तक';
  }

  @override
  String get billingTheyAsk => 'बीमा कंपनी पूछती है';

  @override
  String billingWith(Object name) {
    return '$name के पास है';
  }

  @override
  String billingPaper(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'summary': 'छुट्टी का सार',
      'finalBill': 'अंतिम बिल',
      'reports': 'लैब रिपोर्ट',
      'theatre': 'ऑपरेशन नोट',
      'letter': 'मंज़ूरी पत्र',
      'consent': 'मरीज़ की सहमति',
      'sticker': 'इम्प्लांट स्टिकर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get billingAskDoctor => 'डॉक्टर से पूछें';

  @override
  String billingAskPerson(Object name) {
    return '$name से पूछें';
  }

  @override
  String get billingSendClaim => 'क्लेम भेजें';

  @override
  String get billingArgue => 'वापस माँगें';

  @override
  String get billingNew => 'नया बिल';

  @override
  String get billingNo => 'नंबर';

  @override
  String get billingAt => 'समय';

  @override
  String get billingWhatFor => 'किस लिए?';

  @override
  String get billingAddLine => 'दर सूची से जोड़ें';

  @override
  String get billingTakeOutLine => 'एक लाइन हटाएँ';

  @override
  String billingTakeOut(Object name) {
    return '$name हटाएँ?';
  }

  @override
  String get billingEstimate => 'अनुमान छापें';

  @override
  String get billingEstimateOut => 'छप गया। अभी कुछ बाकी नहीं।';

  @override
  String get billingMake => 'बिल बनाएँ';

  @override
  String get billingAhead => 'एडवांस लें';

  @override
  String get billingPartOnly => 'केवल एक हिस्सा';

  @override
  String get billingNoAhead => 'अभी कोई एडवांस नहीं';

  @override
  String billingNotApproved(Object payer) {
    return '$payer का जवाब बाकी है';
  }

  @override
  String get billingNothingYet => 'बिल में अभी कुछ नहीं';

  @override
  String get billingFinal => 'अंतिम बिल';

  @override
  String get billingMakeFinal => 'अंतिम बिल बनाएँ';

  @override
  String billingFinalSure(Object sum) {
    return 'अंतिम बिल, $sum?';
  }

  @override
  String billingFinalTo(Object payer) {
    return 'यह $payer को जाएगा। इसके बाद कुछ नहीं जुड़ेगा।';
  }

  @override
  String get billingFinalDone => 'वार्ड को पता है कि बिल तैयार है';

  @override
  String get billingPrintFinal => 'अंतिम बिल छापें';

  @override
  String get billingPrintSoFar => 'अब तक का बिल छापें';

  @override
  String get billingMoveBed => 'दूसरा बेड';

  @override
  String get billingMoveTo => 'कौन सा बेड?';

  @override
  String billingMoved(Object name, Object bed) {
    return '$name अब बेड $bed में हैं';
  }

  @override
  String get billingDropPaper => 'जो कागज़ कम है, यहाँ छोड़ें';

  @override
  String get billingAddPaper => 'कम कागज़ जोड़ें';

  @override
  String get chainNew => 'नई शाखा';

  @override
  String get chainMoves => 'शाखाओं के बीच';

  @override
  String get chainNone => 'अभी कोई शाखा नहीं';

  @override
  String get chainVisits => 'कल की मुलाकातें';

  @override
  String get chainBranches => 'शाखाएँ';

  @override
  String get chainNeeds => 'कॉल करें';

  @override
  String get chainBranch => 'शाखा';

  @override
  String get chainVisitsHead => 'मुलाकातें';

  @override
  String get chainBeds => 'बेड';

  @override
  String get chainCollected => 'जमा';

  @override
  String get chainFortnight => 'पिछले 14 दिन';

  @override
  String get chainAsked => 'मैनेजर से पूछा गया';

  @override
  String chainCollects(Object n) {
    return 'सिर्फ़ $n% जमा';
  }

  @override
  String chainVisitsOf(Object n) {
    return '$n मुलाकातें';
  }

  @override
  String chainLimit(Object n) {
    return 'समूह चाहता है $n%';
  }

  @override
  String get chainOut => 'ज़रूरी चीज़ें ख़त्म';

  @override
  String get chainOwnRules => 'अपने नियम';

  @override
  String get chainAsk => 'मैनेजर से पूछें';

  @override
  String get chainRules => 'नियम';

  @override
  String get chainNoRules => 'अभी कोई नियम नहीं';

  @override
  String get chainRuleHead => 'नियम';

  @override
  String chainRule(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'discount': 'डेस्क पर छूट',
      'refund': 'रिफ़ंड के लिए',
      'fee': 'परामर्श फ़ीस',
      'revisit': 'फ़ीस मान्य',
      'advance': 'बेड का एडवांस',
      'dues': 'बकाया याद',
      'drawer': 'दराज़ में नकद',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainMode => 'प्रकार';

  @override
  String chainModeName(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {'locked': 'तय', 'usual': 'सामान्य', 'open': 'खुला', 'other': ''});
    return '$_temp0';
  }

  @override
  String chainModeWhat(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'locked': 'हर शाखा यही रखती है',
      'usual': 'शाखा बदल सकती है',
      'open': 'हर शाखा अपना रखती है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainGroup => 'समूह';

  @override
  String get chainSecond => 'हाँ चाहिए';

  @override
  String chainOther(Object branch) {
    return '$branch का अपना है';
  }

  @override
  String chainDays(Object n) {
    return '$n दिन';
  }

  @override
  String chainPeople(num n) {
    return '$n लोग';
  }

  @override
  String get chainChange => 'बदलें';

  @override
  String get chainItems => 'एक सूची';

  @override
  String get chainJoined => 'जोड़ दिया';

  @override
  String get chainKept => 'अलग रखा';

  @override
  String get chainAllJoined => 'हर चीज़ का एक नाम है';

  @override
  String get chainSame => 'क्या यह वही है?';

  @override
  String get chainOurs => 'हमारी सूची में';

  @override
  String get chainYesSame => 'हाँ, वही है';

  @override
  String get chainNotSame => 'नहीं, दोनों रखें';

  @override
  String chainThen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n और', zero: 'हो गया');
    return '$_temp0';
  }

  @override
  String get chainNoNew => 'कोई शाखा नहीं खुल रही';

  @override
  String chainOf(Object n) {
    return '$n में से';
  }

  @override
  String chainDone(Object n, Object all) {
    return '$all में से $n कदम पूरे';
  }

  @override
  String chainOpensIn(Object n) {
    return '$n दिन में खुलेगी';
  }

  @override
  String chainCopied(Object n, Object branch) {
    return '$branch से $n चीज़ें ली गईं';
  }

  @override
  String get chainCanOpen => 'खुल सकती है';

  @override
  String chainStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'gst': 'GST नंबर',
      'agreement': 'डेटा समझौता',
      'licence': 'क्लिनिक पंजीकरण',
      'doctors': 'डॉक्टरों की जाँच',
      'page': 'वेब पेज',
      'practice': 'अभ्यास',
      'stock': 'शुरुआती स्टॉक',
      'printer': 'लेबल प्रिंटर',
      'tv': 'वेटिंग रूम स्क्रीन',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainReminded => 'याद दिलाया';

  @override
  String get chainMust => 'ज़रूरी';

  @override
  String chainRemind(Object n) {
    return '$n लोगों को याद दिलाएँ';
  }

  @override
  String get chainNoMoves => 'आज कोई नहीं जा रहा';

  @override
  String chainMoveStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'बेड माँगा',
      'bed': 'बेड रखा गया',
      'way': 'रास्ते में',
      'there': 'पहुँच गए',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chainWay(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String chainMoveNeeds(String needs) {
    String _temp0 = intl.Intl.selectLogic(needs, {
      'icu': 'ICU बेड',
      'theatre': 'ऑपरेशन',
      'near': 'घर के पास',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainTimeLeft => 'बचा समय';

  @override
  String chainKeepBed(Object branch) {
    return '$branch बेड रखे';
  }

  @override
  String get chainAlso => 'और';

  @override
  String get chainMoney => 'आया';

  @override
  String get chainTook => 'आया';

  @override
  String chainTookOf(Object sum, Object all) {
    return '$all में से $sum';
  }

  @override
  String chainFullOf(Object n, Object all) {
    return '$all में से $n%';
  }

  @override
  String get chainStaff => 'काम पर लोग';

  @override
  String get chainStart => 'नई शाखा शुरू करें';

  @override
  String get chainStartIt => 'शुरू करें';

  @override
  String get chainCity => 'शहर';

  @override
  String get chainLike => 'किस शाखा जैसी?';

  @override
  String get chainLikeWhat => 'दाम, नियम और सूचियाँ वहीं से';

  @override
  String get chainWho => 'कौन खोलेगा?';

  @override
  String get chainOpensOn => 'कब खुलेगी';

  @override
  String get chainChooseDay => 'दिन चुनें';

  @override
  String get chainStepDone => 'हो गया';

  @override
  String chainWants(Object who, Object value) {
    return '$who चाहते हैं: $value';
  }

  @override
  String chainYouWant(Object value) {
    return 'आप चाहते हैं: $value';
  }

  @override
  String get chainSomebodyElse => 'मुख्य कार्यालय से कोई और हाँ कहेगा';

  @override
  String get chainTakeBack => 'वापस लें';

  @override
  String chainCounts(Object value) {
    return 'अब से $value लागू';
  }

  @override
  String chainStays(Object value) {
    return '$value ही रहेगा';
  }

  @override
  String get chainWanted => 'माँगा गया';

  @override
  String get consoleChecks => 'डॉक्टरों की जाँच';

  @override
  String get consoleNoChecks => 'कोई डॉक्टर इंतज़ार में नहीं';

  @override
  String get consoleHealth => 'हमारा हाल';

  @override
  String get consoleFailed => 'संदेश नहीं गए';

  @override
  String consoleOf(Object n) {
    return '$n में से';
  }

  @override
  String get consoleOpenNow => 'अभी खुले रिकॉर्ड';

  @override
  String consoleSays(String says) {
    String _temp0 = intl.Intl.selectLogic(says, {
      'same': 'रजिस्टर में वही नाम',
      'initials': 'सिर्फ़ इनिशियल मिलते हैं',
      'missing': 'रजिस्टर में नहीं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'allowed': 'अब हस्ताक्षर कर सकते हैं',
      'asked': 'फिर से पूछा',
      'called': 'कॉल करना है',
      'open': '',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleMin(Object n) {
    return '$n मिनट';
  }

  @override
  String get consoleCheck => 'डॉक्टर की जाँच';

  @override
  String get consoleTyped => 'डॉक्टर ने लिखा';

  @override
  String get consoleRegister => 'रजिस्टर में';

  @override
  String get consoleOpenRegister => 'रजिस्टर खोलें';

  @override
  String get consoleOpensInBrowser => 'ब्राउज़र में खुलेगा';

  @override
  String get consoleAllow => 'हस्ताक्षर की अनुमति';

  @override
  String get consoleCall => 'कॉल करें';

  @override
  String get consoleAskAgain => 'नंबर फिर से पूछें';

  @override
  String get consoleClinics => 'क्लिनिक';

  @override
  String get consoleClinic => 'क्लिनिक';

  @override
  String get consoleNoClinics => 'अभी कोई क्लिनिक नहीं';

  @override
  String get consoleFind => 'क्लिनिक या टिकट';

  @override
  String get consoleCity => 'शहर';

  @override
  String get consoleDoctors => 'डॉक्टर';

  @override
  String get consoleStateHead => 'हाल';

  @override
  String get consoleTicket => 'उन्होंने पूछा';

  @override
  String consoleClinicState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'active': 'चालू',
      'trial': 'ट्रायल',
      'late': 'भुगतान में देर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleTrial(Object n) {
    return 'ट्रायल, $n दिन बाकी';
  }

  @override
  String get consoleDoctorsWord => 'डॉक्टर';

  @override
  String get consoleVisits => 'हफ़्ते की मुलाकातें';

  @override
  String get consoleSetUp => 'सेट-अप';

  @override
  String consoleTicketNo(Object no) {
    return 'टिकट $no';
  }

  @override
  String get consoleLook => 'एक रिकॉर्ड देखने को पूछें';

  @override
  String get consoleWrite => 'क्लिनिक को लिखें';

  @override
  String get consoleWritten => 'यहाँ चैट खुलेगी';

  @override
  String get consoleOneRecord => 'एक रिकॉर्ड';

  @override
  String get consoleWhy => 'क्यों?';

  @override
  String consoleReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pdf': 'गलत PDF',
      'missing': 'कुछ गायब है',
      'wrong': 'गलत व्यक्ति',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get consoleChoose => 'चुनें';

  @override
  String get consoleOnlyOne => 'एक पर्चा, सिर्फ़ पढ़ने को';

  @override
  String get consoleHalfHour => '30 मिनट बाद बंद';

  @override
  String get consoleInLog => 'मरीज़ को लॉग में दिखेगा';

  @override
  String consoleGlass(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'reason': 'पहले मालिक से पूछें',
      'waiting': 'मालिक का इंतज़ार',
      'open': 'खुला, सिर्फ़ पढ़ने को',
      'shut': 'बंद हो गया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get consoleShutsIn => 'बंद होगा';

  @override
  String get consoleAskOwner => 'मालिक से पूछें';

  @override
  String get consolePretendYes => 'मान लें कि हाँ कहा';

  @override
  String get consoleShut => 'अभी बंद करें';

  @override
  String get consultVisit => 'मुलाकात';

  @override
  String get consultAskFirst => 'दवा लिखने से पहले पूछें';

  @override
  String get consultListening => 'सुन रहा है';

  @override
  String get consultWriting => 'लिखा जा रहा है';

  @override
  String get consultPaused => 'रुका हुआ';

  @override
  String get consultNotRecording => 'रिकॉर्डिंग नहीं हो रही';

  @override
  String get consultStart => 'शुरू करें';

  @override
  String get consultPause => 'रोकें';

  @override
  String consultAgreedAtCheckIn(String name) {
    return '$name ने आते समय रिकॉर्डिंग के लिए हाँ कहा।';
  }

  @override
  String consultAgrees(String name) {
    return '$name रिकॉर्डिंग के लिए राज़ी हैं';
  }

  @override
  String get consultAskFirstAudio => 'पहले पूछें। हस्ताक्षर करते ही ऑडियो हट जाता है।';

  @override
  String get consultCannotRecord => 'यह ऐप अभी रिकॉर्ड नहीं कर सकता। पर्चा खुद लिखें।';

  @override
  String get consultNoMicrophone => 'माइक की अनुमति नहीं है। आप पर्चा फिर भी लिख सकते हैं।';

  @override
  String get consultOpenSettings => 'सेटिंग खोलें';

  @override
  String get consultNotUsable => 'वह रिकॉर्डिंग काम नहीं आई। कृपया खुद लिखें।';

  @override
  String consultUnsent(String time) {
    return '$time अभी लिखा नहीं गया। यह सिर्फ़ इस फ़ोन पर है।';
  }

  @override
  String get consultNotes => 'नोट';

  @override
  String get consultVitals => 'वाइटल';

  @override
  String get consultVitalsAndHistory => 'वाइटल और पुरानी जानकारी';

  @override
  String get consultTests => 'जाँच';

  @override
  String consultTestsMany(int n) {
    return 'जाँच, $n';
  }

  @override
  String get consultDraft => 'पर्चा बनाएँ';

  @override
  String get consultStopAndDraft => 'रोकें और पर्चा बनाएँ';

  @override
  String get consultIsSigned => 'इस मुलाकात पर हस्ताक्षर हो चुके हैं';

  @override
  String get consultSeePrescription => 'पर्चा देखें';

  @override
  String get consultNothingHeard => 'अभी कुछ सुना नहीं।';

  @override
  String get consultYou => 'आप';

  @override
  String get consultOwnNote => 'आपका अपना नोट';

  @override
  String get consultOnlyClinic => 'इसे सिर्फ़ क्लिनिक देखता है';

  @override
  String get consultDeleteRecording => 'रिकॉर्डिंग हटाएँ';

  @override
  String get consultDeleteTitle => 'रिकॉर्डिंग हटाएँ?';

  @override
  String get consultDeleteAudio => 'ऑडियो और लिखा हुआ हटेगा';

  @override
  String get consultDraftStays => 'पर्चा बना रहेगा';

  @override
  String get consultDeleteIt => 'हटाएँ';

  @override
  String get consultDeleted => 'रिकॉर्डिंग हट गई';

  @override
  String get consultNothingRecorded => 'अभी कुछ दर्ज नहीं।';

  @override
  String get consultHas => 'बीमारी';

  @override
  String get consultTakes => 'दवा';

  @override
  String get consultLastVisit => 'पिछली मुलाकात';

  @override
  String consultWhatShared(String name) {
    return '$name ने क्या नोट किया';
  }

  @override
  String get consultSharedLogged => 'मरीज़ को दिखता है कि आपने देखा';

  @override
  String get consultTestsToOrder => 'कौन सी जाँच';

  @override
  String get consultAnotherTest => 'दूसरी जाँच';

  @override
  String get consultNow => 'अभी';

  @override
  String consultInMonths(int n) {
    return '$n महीने में';
  }

  @override
  String get consultRemove => 'हटाएँ';

  @override
  String get consultPrescription => 'पर्चा';

  @override
  String get consultMedicines => 'दवाएँ';

  @override
  String get consultAdd => 'जोड़ें';

  @override
  String get consultReady => 'आपके हस्ताक्षर के लिए तैयार';

  @override
  String get consultNothingWritten => 'अभी कुछ लिखा नहीं है';

  @override
  String consultIncompleteMany(int n) {
    return '$n लाइन अधूरी है';
  }

  @override
  String consultChangedMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n खुराकें बदलीं', one: '1 खुराक बदली');
    return '$_temp0';
  }

  @override
  String consultCannotStay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दवाएँ नहीं रह सकतीं',
      one: 'एक दवा नहीं रह सकती',
    );
    return '$_temp0';
  }

  @override
  String get consultAllergiesFirst => 'पहले एक सवाल';

  @override
  String get consultAiDraft => 'AI का लिखा पर्चा। हर लाइन देखें।';

  @override
  String get consultAiAddsNothing => 'जो देना है, जोड़ें। AI कुछ नहीं जोड़ता।';

  @override
  String get consultNothingUnderstood => 'कुछ समझ नहीं आया। जो देना है, जोड़ें।';

  @override
  String consultCheck(String medicine) {
    return '$medicine देखें';
  }

  @override
  String get consultAskAllergies => 'एलर्जी के बारे में पूछें';

  @override
  String get consultSign => 'हस्ताक्षर करें';

  @override
  String consultHit(String medicine, String allergy) {
    return '$medicine और $allergy की एलर्जी';
  }

  @override
  String get consultChangeOrRemove => 'हस्ताक्षर से पहले इसे बदलें या हटाएँ।';

  @override
  String get consultNew => 'नई';

  @override
  String get consultIncomplete => 'अधूरी';

  @override
  String consultPerDay(String was, String now) {
    return 'पहले रोज़ $was, अब $now';
  }

  @override
  String consultWas(String dose) {
    return 'पहले $dose';
  }

  @override
  String consultYouSaid(String words) {
    return 'आपने कहा “$words”';
  }

  @override
  String get consultFromVisit => 'इस मुलाकात में सुना';

  @override
  String get consultYouTyped => 'आपने लिखा';

  @override
  String get consultFromLast => 'पिछले पर्चे से';

  @override
  String get consultNotAsLast => 'पिछली बार जैसी नहीं।';

  @override
  String get consultNotAsHeard => 'जैसा सुना था, वैसा नहीं।';

  @override
  String get consultNoLength => 'कब तक, यह नहीं लिखा';

  @override
  String get consultConfirmDose => 'यह खुराक सही है';

  @override
  String consultConfirmed(String medicine) {
    return '$medicine की खुराक पक्की';
  }

  @override
  String get consultChange => 'बदलें';

  @override
  String consultRemoved(String medicine) {
    return '$medicine हटाई';
  }

  @override
  String get consultAddMedicine => 'दवा जोड़ें';

  @override
  String get consultAddMedicineNow => 'दवा जोड़ें';

  @override
  String consultIsAllergicTo(String name, String allergy) {
    return '$name को $allergy से एलर्जी है';
  }

  @override
  String get consultAlsoOnIt => 'पर्चे पर और';

  @override
  String get consultDiagnosis => 'बीमारी';

  @override
  String get consultAddDiagnosis => 'बीमारी जोड़ें';

  @override
  String get consultAnotherDiagnosis => 'दूसरी बीमारी';

  @override
  String consultSuspected(String diagnosis) {
    return '$diagnosis, शक है';
  }

  @override
  String get consultOnlySuspected => 'सिर्फ़ शक है';

  @override
  String get consultTestsNow => 'जाँच, अभी';

  @override
  String consultTestsInMonths(int n) {
    return 'जाँच, $n महीने में';
  }

  @override
  String get consultAddTest => 'जाँच जोड़ें';

  @override
  String get consultAdvice => 'सलाह';

  @override
  String get consultAddAdvice => 'सलाह जोड़ें';

  @override
  String get consultWhatToDo => 'उन्हें क्या करना है?';

  @override
  String get consultNextVisit => 'अगली मुलाकात';

  @override
  String get consultAddNext => 'अगली मुलाकात जोड़ें';

  @override
  String consultNextIn(int n) {
    return 'अगली मुलाकात $n दिन में';
  }

  @override
  String get consultReminderOn => 'रिमाइंडर चालू';

  @override
  String get consultReminderOff => 'रिमाइंडर बंद';

  @override
  String get consultNone => 'नहीं';

  @override
  String get consultRemindPatient => 'मरीज़ को याद दिलाएँ';

  @override
  String consultAround(String date) {
    return '$date को';
  }

  @override
  String consultSignFor(String name) {
    return '$name के लिए हस्ताक्षर करें?';
  }

  @override
  String consultSignAndSend(String name) {
    return 'हस्ताक्षर करके $name को भेजें';
  }

  @override
  String get consultAllergies => 'एलर्जी';

  @override
  String get consultLookAgain => 'पर्चा बदल गया है। हस्ताक्षर नहीं हुए। फिर देखें।';

  @override
  String get consultNotTheDoctor => 'सिर्फ़ इस मुलाकात के डॉक्टर हस्ताक्षर कर सकते हैं।';

  @override
  String get consultNotSigned => 'न हस्ताक्षर हुए, न भेजा गया';

  @override
  String get consultSigned => 'हस्ताक्षर हुए';

  @override
  String consultCanOpen(String name) {
    return '$name अब पर्चा खोल सकते हैं।';
  }

  @override
  String get consultNextPatient => 'अगला मरीज़';

  @override
  String get consultBackToToday => 'आज पर वापस';

  @override
  String get consultShared => 'साझा पेज';

  @override
  String get consultStartVisit => 'मुलाकात शुरू करें';

  @override
  String consultSharedUntil(String time) {
    return '$time तक साझा';
  }

  @override
  String get consultNotShared => 'यह पेज साझा नहीं है';

  @override
  String get consultNotSharedNote => 'मरीज़ ने इसे साझा नहीं किया, या बंद कर दिया।';

  @override
  String consultSince(String date) {
    return '$date से';
  }

  @override
  String consultSinceUnchecked(String date) {
    return '$date से, जाँचा नहीं गया';
  }

  @override
  String get consultAll => 'सभी';

  @override
  String get consultAllMeasures => 'सभी माप';

  @override
  String get consultPressure => 'रक्तचाप';

  @override
  String get consultMeasuredAtHome => 'घर पर नापा, जाँचा नहीं गया';

  @override
  String get consultDosesTaken => 'खुराकें';

  @override
  String consultOfDoses(int n) {
    return '$n खुराकों में से';
  }

  @override
  String consultReadings(int n) {
    return '$n माप';
  }

  @override
  String get consultNoChange => 'वही है';

  @override
  String consultBefore(String value) {
    return 'पहले $value';
  }

  @override
  String consultBand(String name, String low, String high) {
    return '$name, लक्ष्य $low से $high';
  }

  @override
  String consultSayLine(String name, int n, String first, String last) {
    return '$name, $n माप, $first से $last';
  }

  @override
  String get consultTalkAbout => 'इन पर बात करें';

  @override
  String consultLastTested(String date) {
    return 'पिछली $date';
  }

  @override
  String get consultTestDue => 'यहाँ कभी जाँच नहीं हुई';

  @override
  String consultScan(String name) {
    return '$name इसे 24 घंटे में एक बार स्कैन करें।';
  }

  @override
  String consultCode(String name) {
    return '$name की मुलाकात का कोड';
  }

  @override
  String get consultTwice => 'एक दवा दो बार लिखी है';

  @override
  String consultTogether(Object total) {
    return 'दोनों मिलाकर दिन में $total';
  }

  @override
  String consultAlsoThere(Object line) {
    return 'यह भी लिखा है: $line';
  }

  @override
  String get consultKeepBoth => 'दोनों रखें, जानकर लिखा है';

  @override
  String consultUncheckedMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n एलर्जी जाँची नहीं गईं',
      one: 'एक एलर्जी जाँची नहीं गई',
    );
    return '$_temp0';
  }

  @override
  String get consultLookUnchecked => 'देखें क्या जाँचा नहीं गया';

  @override
  String get consultWhatChecked => 'क्या जाँचा गया';

  @override
  String get consultInSpite => 'एलर्जी के बावजूद दी';

  @override
  String consultNoClash(Object names) {
    return '$names: कुछ नहीं मिला';
  }

  @override
  String get consultNoClashShort => 'कुछ नहीं मिला';

  @override
  String get consultClashes => 'दवाओं के आपसी टकराव';

  @override
  String get consultSameTwice => 'एक ही दवा दो बार';

  @override
  String get consultNo => 'नहीं';

  @override
  String get consultOnPurpose => 'जानकर लिखा है';

  @override
  String get consultNotOnList => 'सूची में नहीं';

  @override
  String get consultFamilyAndBrands => 'दवा का परिवार और ब्रांड';

  @override
  String consultMedicinesMany(num n) {
    return '$n दवाएँ';
  }

  @override
  String get consultLooked => 'जो जाँचा नहीं गया, वह मैंने देखा';

  @override
  String get consultGiveAllTheSame => 'फिर भी दें';

  @override
  String consultWhyGive(Object medicine) {
    return 'फिर भी $medicine क्यों?';
  }

  @override
  String get consultTookBefore => 'पहले ली, कोई नुकसान नहीं हुआ';

  @override
  String get consultNoOther => 'और कोई विकल्प नहीं';

  @override
  String get consultDoubtful => 'एलर्जी पक्की नहीं है';

  @override
  String get consultToday => 'आज';

  @override
  String get consultInGrey => 'धुंधले में: पिछली बार';

  @override
  String get consultChildRanges => 'बच्चे के लिए सीमाएँ नहीं दिखतीं';

  @override
  String get consultComplaint => 'तकलीफ़';

  @override
  String get consultFound => 'जाँच में क्या मिला';

  @override
  String get consultFoundHint => 'जैसे छाती, पेट, पैर';

  @override
  String consultMeasuredBy(Object name, Object time) {
    return '$name, $time';
  }

  @override
  String get consultWriteToday => 'आज के माप लिखें';

  @override
  String get consultChangeToday => 'आज के माप बदलें';

  @override
  String get consultBeforeToday => 'आज से पहले';

  @override
  String get consultWhoIsWith => 'बच्चे के साथ कौन है?';

  @override
  String get consultParentAgrees => 'माता-पिता रिकॉर्डिंग के लिए राज़ी हैं';

  @override
  String consultAgreesFor(Object parent, Object child) {
    return '$parent, $child की ओर से राज़ी हैं';
  }

  @override
  String get consultWeightFirst => 'पहले वज़न लें';

  @override
  String get consultNoWeight => 'आज वज़न नहीं लिया';

  @override
  String consultDoseByWeight(Object weight) {
    return 'आज वज़न $weight';
  }

  @override
  String consultWeighs(Object weight) {
    return '$weight, आज';
  }

  @override
  String consultWith(Object name, Object relation) {
    return '$name के साथ, $relation';
  }

  @override
  String get consultPlan => 'आगे की योजना';

  @override
  String get consultTargets => 'लक्ष्य';

  @override
  String get consultSet => 'तय करें';

  @override
  String consultUnder(Object n) {
    return '$n से कम';
  }

  @override
  String consultUnderUnit(Object unit) {
    return 'इससे कम, $unit';
  }

  @override
  String get consultNoTarget => 'लक्ष्य के बिना किसी माप को रंग नहीं मिलता।';

  @override
  String consultWeAsk(Object name) {
    return 'ऐप $name से पूछता है';
  }

  @override
  String get consultHowAreYou => 'आप कैसे हैं?';

  @override
  String get consultNotAsked => 'नहीं पूछता';

  @override
  String get consultDaily => 'हर सुबह माप';

  @override
  String get consultWhichDay => 'किस दिन';

  @override
  String get consultMoreValues => 'ऑक्सीजन, तापमान, शुगर, लंबाई';

  @override
  String get consultUsual => 'मेरे आम पर्चे';

  @override
  String get consultUsualNone => 'अभी कोई आम पर्चा नहीं';

  @override
  String get consultUsualKeep => 'इसे आम पर्चा बनाएँ';

  @override
  String get consultUsualName => 'नाम';

  @override
  String get consultUsualHint => 'जैसे \"बुखार, वयस्क\"';

  @override
  String consultUsualKept(Object name) {
    return '$name रख लिया गया';
  }

  @override
  String consultUsualAdd(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दवाएँ जोड़ें',
      one: '1 दवा जोड़ें',
      zero: 'दवा चुनें',
    );
    return '$_temp0';
  }

  @override
  String consultUsualAdded(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ जोड़ी गईं', one: '1 दवा जोड़ी गई');
    return '$_temp0';
  }

  @override
  String get consultUsualDrop => 'सूची से हटाएँ';

  @override
  String get consultUsualChild => 'सिर्फ़ वयस्कों के लिए। बच्चे की हर खुराक वज़न से लिखें।';

  @override
  String get consultStops => 'बंद';

  @override
  String get consultGoesOn => 'पहले की तरह जारी';

  @override
  String consultNotKnownMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नाम पता नहीं', one: 'एक नाम पता नहीं');
    return '$_temp0';
  }

  @override
  String consultTooMuchMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n खुराकें बहुत ज़्यादा हैं',
      one: 'एक खुराक बहुत ज़्यादा है',
    );
    return '$_temp0';
  }

  @override
  String get consultWithin => 'सीमा के अंदर';

  @override
  String get consultNotKnown => 'नाम पता नहीं';

  @override
  String get consultWho => 'यह कौन है?';

  @override
  String get consultNamelessHead => 'पहले नाम और उम्र';

  @override
  String get consultEmergency => 'इमरजेंसी, किसी को पता नहीं';

  @override
  String get consultNameKnown => 'नाम पता है';

  @override
  String consultUnknown(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'male': 'अज्ञात पुरुष',
      'female': 'अज्ञात महिला',
      'other': 'अज्ञात व्यक्ति',
    });
    return '$_temp0';
  }

  @override
  String get consultAboutAge => 'लगभग कितनी उम्र?';

  @override
  String dayOver(String date, int seen, int waiting) {
    return '$date, $seen देखे, $waiting इंतज़ार में';
  }

  @override
  String daySayDial(String name, int seen, int left) {
    return 'अब $name की बारी है। आज $seen देखे, $left बाकी';
  }

  @override
  String get dayStart => 'मुलाकात शुरू करें';

  @override
  String get dayFeeDue => 'फ़ीस बाकी';

  @override
  String get dayNotHere => 'अभी नहीं आए';

  @override
  String dayRepliesNeedYou(int n) {
    return '$n जवाब आपको देखने हैं';
  }

  @override
  String get dayRepliesMissing => 'जवाब लोड नहीं हुए';

  @override
  String get dayAfterThat => 'इसके बाद';

  @override
  String get dayNobody => 'कोई इंतज़ार में नहीं है';

  @override
  String get dayAddWalkIn => 'बिना बुकिंग वाला मरीज़ जोड़ें';

  @override
  String get dayNextFree => 'अगला खाली समय';

  @override
  String get dayReason => 'वजह, अगर बताएँ';

  @override
  String get dayAddToQueue => 'लाइन में जोड़ें';

  @override
  String dayInQueue(String name, String time) {
    return '$name $time के लिए लाइन में हैं';
  }

  @override
  String get dayAgeNotRecorded => 'उम्र दर्ज नहीं';

  @override
  String get dayHereWaiting => 'आ गए, इंतज़ार में';

  @override
  String get dayNotHereSign => 'अभी नहीं आए';

  @override
  String dayBookedOn(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'app': 'ऐप पर बुक',
      'website': 'वेबसाइट पर बुक',
      'other': 'बिना बुकिंग आए',
    });
    return '$_temp0';
  }

  @override
  String dayFee(String state, String amount) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'due': '$amount बाकी',
      'paid': '$amount मिले',
      'back': '$amount लौटाए',
      'other': '$amount',
    });
    return '$_temp0';
  }

  @override
  String get dayTakeNext => 'अगला यही';

  @override
  String dayIsNext(String name) {
    return 'अब $name की बारी है';
  }

  @override
  String get dayFollowUps => 'फ़ॉलो-अप';

  @override
  String get dayShow => 'दिखाएँ';

  @override
  String get dayNeedsYou => 'ज़रूरी';

  @override
  String get dayRoutine => 'सामान्य';

  @override
  String get dayRedFlag => 'खतरे का संकेत हो सकता है';

  @override
  String dayRedFlagWith(String symptoms) {
    return 'खतरे का संकेत हो सकता है: $symptoms';
  }

  @override
  String get dayPleaseReview => 'कृपया देखें';

  @override
  String get dayAMessage => 'एक संदेश';

  @override
  String daySaySymptoms(String name, String symptoms) {
    return '$name: $symptoms';
  }

  @override
  String dayNewSince(String symptoms) {
    return 'मुलाकात के बाद नया: $symptoms।';
  }

  @override
  String dayStillThere(int n, String symptoms) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन बाद भी है: $symptoms।',
      zero: 'ठीक नहीं हुआ: $symptoms।',
    );
    return '$_temp0';
  }

  @override
  String get dayFeelsWorse => 'तबीयत और खराब है।';

  @override
  String dayStarted(String names) {
    return '$names शुरू हुई।';
  }

  @override
  String dayYouCalled(String ago) {
    return 'आपने $ago कॉल खोला।';
  }

  @override
  String dayYouWrote(String ago) {
    return 'आपने $ago लिखा।';
  }

  @override
  String dayOfferOpen(String time) {
    return '$time का समय दिया है, जवाब नहीं आया।';
  }

  @override
  String dayOfferTaken(String name, String time) {
    return '$name $time पर आएँगे।';
  }

  @override
  String dayOfferOther(String name, String time) {
    return '$name $time पर नहीं आ सकते।';
  }

  @override
  String dayCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String dayCallAgain(String name) {
    return '$name को फिर कॉल करें';
  }

  @override
  String dayOpenReadings(String name) {
    return '$name की माप खोलें';
  }

  @override
  String dayWriteTo(String name) {
    return '$name को लिखें';
  }

  @override
  String get dayMarkDone => 'पूरा हुआ';

  @override
  String get dayOffer => 'आज का समय दें';

  @override
  String dayOffered(String time) {
    return '$time का समय दिया';
  }

  @override
  String get dayNoTimeToday => 'आज कोई खाली समय नहीं बचा';

  @override
  String get dayFollowUpOff => 'मरीज़ ने संदेश बंद किए हैं। कृपया कॉल करें।';

  @override
  String dayIsDone(String name) {
    return '$name का जवाब पूरा हुआ';
  }

  @override
  String dayNeedsAgain(String name) {
    return '$name का जवाब फिर देखना है';
  }

  @override
  String get dayThen => 'फिर';

  @override
  String get dayAiSorts => 'AI ने छाँटा। ग़लती हो सकती है।';

  @override
  String get dayNoReply => 'कोई जवाब बाकी नहीं है';

  @override
  String get dayAiCanMiss => 'AI इन्हें छाँटता है और चूक सकता है।';

  @override
  String get daySeeRoutine => 'सामान्य जवाब देखें';

  @override
  String get dayOnTrack => 'सब ठीक';

  @override
  String get dayAsPlanned => 'दवा समय पर ली';

  @override
  String dayOnTrackMany(int n) {
    return '$n मरीज़ ठीक चल रहे हैं';
  }

  @override
  String get dayOnTrackNote => 'दवा समय पर ली। AI ने इन्हें छाँटा है और गलत हो सकता है।';

  @override
  String get dayReadAll => 'सब पढ़ लिया';

  @override
  String dayMarkedRead(int n) {
    return '$n पढ़े हुए माने गए';
  }

  @override
  String get dayRefills => 'दवा दोबारा चाहिए';

  @override
  String get dayRefillsNote => 'पहले खुराक और पिछली मुलाकात देखें।';

  @override
  String dayRefillOf(String name, String date) {
    return '$name, $date को देखा';
  }

  @override
  String dayRefillNoVisit(String name) {
    return '$name, कोई मुलाकात दर्ज नहीं';
  }

  @override
  String dayApprove(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n को मंज़ूरी दें',
      one: 'मंज़ूरी दें',
      zero: 'मंज़ूरी दें',
    );
    return '$_temp0';
  }

  @override
  String dayApproved(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n को मंज़ूरी दी', one: 'मंज़ूरी दी');
    return '$_temp0';
  }

  @override
  String dayRefillDone(String medicine) {
    return '$medicine, दोबारा लेने की मंज़ूरी';
  }

  @override
  String get dayReadDone => 'पढ़ लिया';

  @override
  String get dayNoRoutine => 'कोई सामान्य जवाब नहीं';

  @override
  String get dayNothingDone => 'अभी कुछ पूरा नहीं हुआ';

  @override
  String dayPutBack(String name) {
    return '$name को वापस रखें';
  }

  @override
  String get dayToCall => 'कॉल करना है';

  @override
  String get dayWithoutApp => 'हाल-चाल, ऐप नहीं';

  @override
  String get dayNoNumber => 'फ़ोन नंबर नहीं';

  @override
  String dayVisitedOn(String date) {
    return 'मुलाकात $date को';
  }

  @override
  String get daySeen => 'देख लिया, घंटी बंद करें';

  @override
  String daySeenAt(String ago) {
    return '$ago देखा';
  }

  @override
  String get dayAway => 'देर या छुट्टी';

  @override
  String dayAwayKind(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'late': 'मुझे देर है',
      'hours': 'कुछ घंटे',
      'days': 'कई दिन',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dayHowLong => 'कितनी देर';

  @override
  String get dayFrom => 'से';

  @override
  String get dayUntil => 'तक';

  @override
  String dayUntilDay(Object day) {
    return '$day तक';
  }

  @override
  String dayFromTo(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String dayPeopleThen(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'तब $n लोगों की मुलाकात है',
      zero: 'तब किसी की मुलाकात नहीं',
    );
    return '$_temp0';
  }

  @override
  String get dayTheyRead => 'ऐप में, या डेस्क के कॉल से।';

  @override
  String get dayTheyPick => 'वे नया समय चुनते हैं, या डेस्क कॉल करता है।';

  @override
  String dayTellPeople(num n) {
    return '$n लोगों को बताएँ';
  }

  @override
  String dayToldPeople(num n) {
    return '$n लोगों को बताया गया';
  }

  @override
  String dayTextLate(Object doctor, Object n) {
    return '$doctor को $n मिनट की देर है। कृपया थोड़ा बाद में आएँ।';
  }

  @override
  String dayTextHours(Object doctor, Object day, Object from, Object to) {
    return '$day को $from से $to तक $doctor नहीं हैं। कृपया दूसरा समय चुनें।';
  }

  @override
  String dayTextDay(Object doctor, Object day) {
    return '$day को $doctor नहीं हैं। कृपया दूसरा दिन चुनें।';
  }

  @override
  String dayTextDays(Object doctor, Object day, Object last) {
    return '$day से $last तक $doctor नहीं हैं। कृपया दूसरा दिन चुनें।';
  }

  @override
  String get dayOpenAgain => 'फिर खोलें';

  @override
  String dayLabCalled(Object name, Object time) {
    return '$name, लैब का कॉल $time';
  }

  @override
  String get dayOutpatients => 'ओपीडी';

  @override
  String dayWith(Object name) {
    return '$name के साथ';
  }

  @override
  String dayNotInFile(Object name) {
    return '$name की फ़ाइल में नहीं है';
  }

  @override
  String dayNotInFileAsk(Object medicine) {
    return 'फिर भी $medicine दें?';
  }

  @override
  String get dayRefillAnyway => 'हाँ, दें';

  @override
  String get deskWaiting => 'इंतज़ार में';

  @override
  String get deskSeen => 'देखे गए';

  @override
  String get deskDue => 'बाकी';

  @override
  String get deskAddWalkIn => 'बिना बुकिंग जोड़ें';

  @override
  String get deskAdmit => 'भर्ती करें';

  @override
  String get deskScreen => 'प्रतीक्षा कक्ष स्क्रीन';

  @override
  String get deskDoctor => 'डॉक्टर';

  @override
  String deskRoom(Object n) {
    return 'कमरा $n';
  }

  @override
  String deskOnTime(Object subject) {
    return '$subject, समय पर';
  }

  @override
  String deskLateBy(Object n) {
    return '$n मिनट देर';
  }

  @override
  String deskBarSay(Object seen, Object waiting, Object free) {
    return '$seen देखे गए, $waiting इंतज़ार में, $free खाली';
  }

  @override
  String get deskInside => 'अभी अंदर';

  @override
  String get deskNobody => 'कोई इंतज़ार में नहीं';

  @override
  String get deskWalkIn => 'बिना बुकिंग';

  @override
  String get deskPrivate => 'निजी मुलाकात';

  @override
  String get deskCalledTwice => 'दो बार बुलाया, नहीं आए';

  @override
  String get deskNotHere => 'अभी नहीं आए';

  @override
  String get deskPaid => 'भुगतान हुआ';

  @override
  String get deskNobodyNext => 'बुलाने को कोई नहीं';

  @override
  String deskCall(Object token) {
    return '$token को बुलाएँ';
  }

  @override
  String deskCalled(Object token, Object room) {
    return '$token, कृपया कमरा $room में जाएँ';
  }

  @override
  String get deskWhyUp => 'आगे क्यों?';

  @override
  String deskReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'unwell': 'तबीयत ख़राब',
      'old': 'बहुत बुज़ुर्ग',
      'pregnant': 'गर्भवती',
      'baby': 'छोटा बच्चा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String deskMovedUp(Object token) {
    return '$token अगला है। लॉग में सेव हुआ।';
  }

  @override
  String get deskUnwell => 'अभी तबीयत बिगड़ी';

  @override
  String get deskUnwellSure => 'डॉक्टर को अभी बुलाएँ?';

  @override
  String get deskUnwellWhat => 'डॉक्टर और नर्स को तुरंत ख़बर';

  @override
  String get deskUnwellSos => 'ख़तरा है? 112 पर कॉल करें';

  @override
  String get deskUnwellTell => 'ख़बर दें';

  @override
  String get deskUnwellTold => 'डॉक्टर को ख़बर दी गई';

  @override
  String deskCancelSure(Object token) {
    return '$token रद्द करें?';
  }

  @override
  String get deskCancelWhat => 'मरीज़ को बताया जाएगा। दी गई फ़ीस वापस होगी।';

  @override
  String get deskCancelVisit => 'मुलाकात रद्द करें';

  @override
  String get deskCancelled => 'मुलाकात रद्द हुई';

  @override
  String deskBookedFor(Object time) {
    return '$time की बुकिंग';
  }

  @override
  String deskTakeFee(Object fee) {
    return '$fee लें';
  }

  @override
  String get deskArrived => 'वे आ गए';

  @override
  String get deskHere => 'आ गए';

  @override
  String deskIsHere(Object token) {
    return '$token कतार में है';
  }

  @override
  String get deskMoveUp => 'आगे करें';

  @override
  String get deskAway => 'यहाँ नहीं';

  @override
  String deskMarkedAway(Object token) {
    return '$token बाकी के पीछे गया';
  }

  @override
  String get deskToken => 'टोकन';

  @override
  String get deskCallPretend => 'यह नमूना कॉल नहीं करता';

  @override
  String get deskWhyHere => 'किस लिए आए हैं?';

  @override
  String deskWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'fever': 'बुखार',
      'sugar': 'BP, शुगर',
      'report': 'रिपोर्ट',
      'followUp': 'दोबारा जाँच',
      'private': 'निजी',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get deskWhichDoctor => 'कौन से डॉक्टर?';

  @override
  String get deskGiveToken => 'टोकन दें';

  @override
  String deskGiveTokenWait(Object n) {
    return 'टोकन दें, $n मिनट';
  }

  @override
  String get deskChildrenOnly => 'केवल बच्चे';

  @override
  String deskWaitAbout(Object n) {
    return 'लगभग $n मिनट';
  }

  @override
  String get deskTokenGone => 'यह टोकन चालू नहीं है';

  @override
  String deskAboutMinutes(Object n) {
    return 'लगभग $n मिनट';
  }

  @override
  String deskTokenQr(Object token) {
    return '$token का लाइव इंतज़ार दिखाने वाला कोड';
  }

  @override
  String get deskTokenScan => 'कतार देखने के लिए स्कैन करें';

  @override
  String get deskNewNumber => 'नया नंबर';

  @override
  String get deskNumberChanged => 'नंबर बदला गया';

  @override
  String get deskCopy => 'रिकॉर्ड की कॉपी';

  @override
  String get deskCopyWhat => 'इसे मालिक भेजते हैं, डेस्क नहीं।';

  @override
  String get deskCopyAsk => 'कॉपी माँगें';

  @override
  String get deskCopyTime => '72 घंटे के अंदर';

  @override
  String get deskCopyOwner => 'मालिक जाँचते हैं';

  @override
  String get deskCopyAsked => 'मालिक को अनुरोध मिल गया';

  @override
  String get deskBookVisit => 'मुलाकात बुक करें';

  @override
  String get deskSamePhone => 'इसी फ़ोन पर';

  @override
  String get deskVisits => 'मुलाकातें';

  @override
  String get deskFee => 'फ़ीस';

  @override
  String deskFeeFor(Object doctor) {
    return '$doctor से मुलाकात';
  }

  @override
  String deskGot(Object fee) {
    return '$fee मिले';
  }

  @override
  String get deskRunningLate => 'देर हो रही है';

  @override
  String get deskHowLate => 'कितनी देर?';

  @override
  String get deskOnTimeShort => 'समय पर';

  @override
  String get deskOnTimeAgain => 'फिर से समय पर';

  @override
  String deskMinutes(Object n) {
    return '$n मिनट';
  }

  @override
  String get deskTellWhom => 'किसे बताएँ?';

  @override
  String get deskWaitingHere => 'यहाँ इंतज़ार में';

  @override
  String get deskComing => 'आने वाले';

  @override
  String deskPeople(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लोग', one: '1 व्यक्ति');
    return '$_temp0';
  }

  @override
  String get deskTheyRead => 'वे यह पढ़ेंगे';

  @override
  String deskLateText(Object doctor, Object n, Object time) {
    return '$doctor को लगभग $n मिनट देर है। आपका नया समय $time के आसपास है।';
  }

  @override
  String deskTell(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लोगों', one: '1 व्यक्ति');
    return '$_temp0 को बताएँ';
  }

  @override
  String deskTold(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लोगों', one: '1 व्यक्ति');
    return '$_temp0 को बताया गया';
  }

  @override
  String get deskWeek => 'बुकिंग';

  @override
  String get deskFreeTimes => 'खाली समय';

  @override
  String get deskNoneFree => 'इस दिन कुछ खाली नहीं';

  @override
  String deskFreeCount(Object n) {
    return '$n खाली';
  }

  @override
  String deskBooked(Object n) {
    return 'बुक, $n';
  }

  @override
  String get deskNoneBooked => 'अभी कोई बुकिंग नहीं';

  @override
  String get deskBook => 'बुक करें';

  @override
  String get deskMoveTo => 'यहाँ ले जाएँ';

  @override
  String get deskMoveHere => 'यहाँ ले जाएँ';

  @override
  String deskMovedTo(Object name, Object time) {
    return '$name की मुलाकात अब $time';
  }

  @override
  String get deskCalls => 'कॉल';

  @override
  String get deskNoCalls => 'किसी को कॉल नहीं करना';

  @override
  String get deskNoCallsWhat => 'जिनके पास ऐप नहीं, वे यहाँ दिखते हैं।';

  @override
  String get deskThenCall => 'फिर';

  @override
  String deskCallWhy(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'worse': 'तबीयत बिगड़ी, दिन $about',
      'late': 'डॉक्टर को देर, बुकिंग $about',
      'tomorrow': 'कल मुलाकात, $about',
      'followUp': 'दिन $about का सवाल',
      'missed': 'आज नहीं आए, $about',
      'due': '$about बाकी हैं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String deskCallSay(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'worse': '“डॉक्टर को पता है, वे आपको फ़ोन करेंगे। अभी कैसी तबीयत है?”',
      'late': '“डॉक्टर को 25 मिनट देर है। थोड़ी देर से आएँगे?”',
      'tomorrow': '“क्या आप कल $about पर आ रहे हैं?”',
      'followUp': '“मुलाकात के बाद तबीयत कैसी है?”',
      'missed': '“क्या नया समय देखें?”',
      'due': '“$about बाकी हैं। UPI से दे सकते हैं।”',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskNoAnswer => 'जवाब नहीं';

  @override
  String deskNoAnswerTimes(num n) {
    return '$n बार जवाब नहीं';
  }

  @override
  String deskTryLater(Object name) {
    return '$name बाद में फिर दिखेंगे';
  }

  @override
  String deskReachedToday(Object n) {
    return 'आज $n से बात हुई';
  }

  @override
  String deskAskedBy(Object doctor) {
    return '$doctor ने कहा';
  }

  @override
  String get deskBed => 'बेड';

  @override
  String get deskWhoPays => 'भुगतान कौन करेगा?';

  @override
  String get deskConsent => 'मरीज़ सहमत है';

  @override
  String get deskConsentWhat => 'उनकी भाषा में पढ़ा, फिर हस्ताक्षर।';

  @override
  String get deskAdmitNow => 'बेड दें';

  @override
  String deskAdmitted(Object bed) {
    return 'बेड $bed उनका है';
  }

  @override
  String deskTvLate(Object n) {
    return 'लगभग $n मिनट देर';
  }

  @override
  String get deskTvAsk => 'टोकन दिखाएँ. Please show your token.';

  @override
  String get deskTvFree => 'खाली';

  @override
  String deskTvNext(Object token) {
    return 'अगला $token';
  }

  @override
  String get deskMore => 'और';

  @override
  String get deskBookings => 'बुकिंग';

  @override
  String get deskCallList => 'कॉल सूची';

  @override
  String get deskHomeVisits => 'घर पर मुलाकातें';

  @override
  String get deskClaims => 'क्लेम';

  @override
  String get deskReceipt => 'रसीद';

  @override
  String get deskPartOnly => 'एक हिस्सा लें';

  @override
  String get deskVisitToday => 'आज की मुलाकात';

  @override
  String deskCancelPaid(Object sum) {
    return '$sum मिले थे। मालिक से लौटाने को पूछा जाएगा।';
  }

  @override
  String get deskNewTime => 'नया समय';

  @override
  String get deskFind => 'मरीज़ खोजें';

  @override
  String get deskFindHint => 'नाम, फ़ोन या टोकन';

  @override
  String get deskFoundNobody => 'कोई नहीं मिला';

  @override
  String get deskHereNow => 'अभी यहाँ';

  @override
  String deskFound(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लोग', one: '1 व्यक्ति');
    return '$_temp0';
  }

  @override
  String deskInQueue(Object token) {
    return 'कतार में, $token';
  }

  @override
  String get deskOnWard => 'वार्ड में';

  @override
  String deskWardBed(Object ward, Object bed) {
    return '$ward, बेड $bed';
  }

  @override
  String get deskPassPrint => 'पास छापें';

  @override
  String deskPassPrinted(Object name) {
    return '$name का पास छपा';
  }

  @override
  String get deskPassAsk => 'पहले पूछें कि वे कौन हैं';

  @override
  String get deskPassWho => 'मिलने वाले का नाम';

  @override
  String get deskPassHours => 'मिलने का समय';

  @override
  String deskPassFromTo(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String get deskPassPeople => 'एक बार में लोग';

  @override
  String get deskPatient => 'मरीज़';

  @override
  String get deskOpenBooking => 'बुक है';

  @override
  String deskFileNo(Object no) {
    return 'फ़ाइल $no';
  }

  @override
  String get deskComesWith => 'साथ आते हैं';

  @override
  String deskCopyFor(Object name) {
    return '$name के रिकॉर्ड की कॉपी';
  }

  @override
  String get deskCopyAtDesk => 'डेस्क पर माँगी';

  @override
  String get deskOneBooking => 'पहले से बुक है';

  @override
  String deskBookedAlready(Object day, Object time) {
    return '$day, $time। यह नए समय पर जाएगी।';
  }

  @override
  String get deskMoveVisit => 'मुलाकात बदलें';

  @override
  String deskCancelOf(Object name) {
    return '$name की मुलाकात रद्द करें?';
  }

  @override
  String get deskWhichDay => 'कौन सा दिन?';

  @override
  String get deskBookedTitle => 'बुक हो गई';

  @override
  String get deskSlotFree => 'यह समय फिर खाली है';

  @override
  String get deskSlipQr => 'बुकिंग का कोड';

  @override
  String get deskMoveOrCancel => 'बदलें या रद्द करें';

  @override
  String get deskOtherDay => 'दूसरा दिन';

  @override
  String get deskBookingFor => 'इनके लिए समय चुनें';

  @override
  String get deskBookingForOther => 'किसी और के लिए बुक करें';

  @override
  String get deskClosedThen => 'इस दिन बंद';

  @override
  String deskCallEnd(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'reached': 'बात हुई',
      'coming': 'आ रहे हैं',
      'notComing': 'नहीं आएँगे',
      'newTime': 'नया समय',
      'better': 'बेहतर',
      'same': 'वैसा ही',
      'worse': 'बदतर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskCallSaved => 'लिख लिया';

  @override
  String deskFreed(Object time) {
    return 'कल $time फिर खाली है';
  }

  @override
  String deskByPhone(Object phone) {
    return 'फ़ोन पर, +91 $phone';
  }

  @override
  String get deskDoctorKnows => 'डॉक्टर उन्हें कॉल करेंगे';

  @override
  String deskWorseTitle(Object name) {
    return '$name की तबीयत बिगड़ी';
  }

  @override
  String get deskWorseTell => 'डॉक्टर को बताएँ';

  @override
  String get deskWorseDanger => 'साँस या होश नहीं? 112';

  @override
  String get deskWorseNoAdvice => 'खुद सलाह न दें';

  @override
  String get deskWorseWords => 'उनके शब्दों में';

  @override
  String get deskNobodyToAdmit => 'बेड के लिए कोई नहीं';

  @override
  String get deskNobodyToAdmitWhat => 'डॉक्टर अपने ऐप से बेड माँगते हैं।';

  @override
  String get deskPapersMissing => 'कागज़ बाकी';

  @override
  String get deskPapersWhat => 'परिवार और भुगतान बाकी';

  @override
  String get deskEmergency => 'बिना अनुरोध आपातकाल';

  @override
  String get deskEmergencyRoom => 'आपातकालीन कक्ष';

  @override
  String get deskEmergencyName => 'नाम, जितना पता हो';

  @override
  String get deskEmergencyNameHint => 'या: अज्ञात पुरुष';

  @override
  String get deskEmergencyAge => 'उम्र, लगभग';

  @override
  String get deskEmergencyWhy => 'क्या हुआ, लिखें';

  @override
  String deskStep(Object n, Object all) {
    return '$all में से चरण $n';
  }

  @override
  String deskWardFull(Object ward) {
    return '$ward में कोई बेड खाली नहीं। दूसरा वार्ड चुनें।';
  }

  @override
  String deskBedNo(Object no) {
    return 'बेड $no';
  }

  @override
  String get deskADay => 'एक दिन';

  @override
  String get deskPapersLater => 'कागज़ बाद में';

  @override
  String get deskAdmitDone => 'भर्ती करें';

  @override
  String get deskRelative => 'साथ कौन है';

  @override
  String get deskRelativePhone => 'उनका फ़ोन नंबर';

  @override
  String get deskCardSeen => 'मैंने पहचान पत्र देखा';

  @override
  String get deskCardSeenWhat => 'नंबर नहीं रखा जाता।';

  @override
  String get deskPolice => 'पुलिस का मामला';

  @override
  String get deskPoliceWhat => 'हादसा, ज़हर, जलना या हिंसा।';

  @override
  String get deskPoliceNext => 'डॉक्टर पुलिस नोट लिखते हैं। इलाज चलता रहता है।';

  @override
  String deskPayer(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'family': 'परिवार',
      'insurer': 'बीमा',
      'government': 'PM-JAY',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskAdvance => 'एडवांस, रुपये में';

  @override
  String get deskAdvanceWhat => 'इलाज इसके लिए नहीं रुकता।';

  @override
  String get deskWhichInsurer => 'कौन सी बीमा कंपनी';

  @override
  String get deskPolicy => 'पॉलिसी नंबर';

  @override
  String get deskPolicyNeeded => 'बीमा चुनें और नंबर लिखें';

  @override
  String get deskSchemeWhat => 'योजना कार्ड देखें।';

  @override
  String deskCopySent(Object when) {
    return '$when भेजी गई';
  }

  @override
  String get deskCopyNo => 'मालिक ने मना किया';

  @override
  String deskOpenToken(Object token) {
    return '$token खोलें';
  }

  @override
  String deskDueToday(num n) {
    return '$n लोगों का बाकी है';
  }

  @override
  String get deskDueNone => 'किसी का कुछ बाकी नहीं';

  @override
  String deskCallAloud(Object token, Object room) {
    return 'खुद पुकारें: $token, कमरा $room';
  }

  @override
  String get deskTellYourself => 'इंटरनेट नहीं। अभी जाकर डॉक्टर को बताएँ।';

  @override
  String get entryApp => 'EMD Clinic';

  @override
  String get entryWelcome => 'काम पर स्वागत है';

  @override
  String get entryPasskey => 'पासकी';

  @override
  String get entryEmail => 'ईमेल';

  @override
  String get entryNewClinic => 'क्लिनिक या अस्पताल शुरू करें';

  @override
  String get entryHaveInvite => 'मेरे पास निमंत्रण है';

  @override
  String get entrySamples => 'सभी नमूना ऐप';

  @override
  String get entryYourEmail => 'आपका ईमेल';

  @override
  String get entryEmailWrong => 'सही ईमेल पता लिखें';

  @override
  String get entrySendCode => 'कोड भेजें';

  @override
  String get entryCheckEmail => 'अपना ईमेल देखें';

  @override
  String get entryCodeSent => '6 अंक लिखें';

  @override
  String entryCodeTo(Object email) {
    return '$email पर भेजा गया';
  }

  @override
  String get entryCodeLabel => '6 अंकों का कोड';

  @override
  String get entryCodeRules => 'EMD इसे कभी फ़ोन पर नहीं पूछता।';

  @override
  String entryCodeWrong(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n कोशिशें', one: '1 कोशिश');
    return 'यह कोड सही नहीं है। $_temp0 बची हैं।';
  }

  @override
  String get entryLocked => 'बहुत ज़्यादा कोशिशें। नया कोड भेजें।';

  @override
  String get entrySendAgain => 'नया कोड भेजें';

  @override
  String get entryNewCode => 'नया कोड भेजा जा रहा है';

  @override
  String entrySampleCode(Object code) {
    return 'नमूना कोड: $code';
  }

  @override
  String get entryWhich => 'आप कहाँ काम करते हैं?';

  @override
  String get entryShared => 'साझा कंप्यूटर';

  @override
  String get entryLockedScreen => 'स्क्रीन लॉक है';

  @override
  String get entryWhoAreYou => 'आप कौन हैं?';

  @override
  String get entryPin => 'आपका PIN';

  @override
  String get entryPinWrong => 'यह PIN सही नहीं है। फिर कोशिश करें।';

  @override
  String entrySamplePin(Object pin) {
    return 'नमूना PIN: $pin';
  }

  @override
  String get entryInvite => 'आपको बुलाया गया है';

  @override
  String entryInvitedAs(Object role) {
    return 'आपको इस काम के लिए जोड़ना चाहता है: $role';
  }

  @override
  String get entryAccept => 'जुड़ें';

  @override
  String get entryNotMe => 'यह मेरे लिए नहीं है';

  @override
  String get entryTold => 'हमने उन्हें बता दिया';

  @override
  String get entryLogged => 'आप जो करते हैं वह आपके नाम से सेव होता है।';

  @override
  String get entryMe => 'मैं';

  @override
  String get entrySwitch => 'मेरे काम की जगह';

  @override
  String get entryLock => 'यह स्क्रीन लॉक करें';

  @override
  String get entryLanguage => 'भाषा';

  @override
  String get entryLook => 'रूप';

  @override
  String get entryAuto => 'ऑटो';

  @override
  String get entryLight => 'हल्का';

  @override
  String get entryDark => 'गहरा';

  @override
  String get entrySignOut => 'साइन आउट करें';

  @override
  String get entrySignOutSure => 'साइन आउट करें?';

  @override
  String get entrySignedOut => 'आप साइन आउट हो गए';

  @override
  String get entryOnDuty => 'ड्यूटी पर';

  @override
  String entryUntil(Object time) {
    return '$time तक';
  }

  @override
  String get entryOffDuty => 'ड्यूटी ख़त्म';

  @override
  String get entryCheckedIn => 'आप ड्यूटी पर हैं';

  @override
  String entryCheckedOut(Object time) {
    return '$time पर ड्यूटी ख़त्म';
  }

  @override
  String get entryEdges => 'साफ़ किनारे';

  @override
  String get entryWhichApp => 'अपना ऐप चुनें';

  @override
  String get entryOtherJobs => 'दूसरे काम';

  @override
  String get entryBeside => 'ऐप के साथ';

  @override
  String entrySettings(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {'doctor': 'क्लिनिक सेटिंग', 'other': 'मेरी मुलाकातें और समय'});
    return '$_temp0';
  }

  @override
  String entryMay(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'बेड और ड्यूटी',
      'desk': 'कतार देखें',
      'clinicDoctor': 'कतार देखें',
      'consultant': 'वार्ड देखें',
      'nurse': 'वार्ड देखें',
      'clinicNurse': 'कतार देखें',
      'billing': 'बिल बनाएँ',
      'pharmacy': 'दवा दें',
      'lab': 'सैंपल जाँचें',
      'scan': 'स्कैन देखें',
      'store': 'सामान मँगाएँ',
      'other': 'अपना काम देखें',
    });
    return '$_temp0';
  }

  @override
  String entryMayToo(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'बेड दें',
      'desk': 'फ़ीस लें',
      'clinicDoctor': 'पर्चे पर हस्ताक्षर करें',
      'consultant': 'पर्चे पर हस्ताक्षर करें',
      'nurse': 'दवा दें',
      'clinicNurse': 'वाइटल लिखें',
      'billing': 'भुगतान लें',
      'pharmacy': 'स्टॉक गिनें',
      'lab': 'नतीजे लिखें',
      'scan': 'रिपोर्ट लिखें',
      'store': 'स्टॉक गिनें',
      'other': 'अपना हिस्सा लिखें',
    });
    return '$_temp0';
  }

  @override
  String entryNever(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'पर्चे नहीं दिखते',
      'desk': 'पर्चे नहीं दिखते',
      'clinicDoctor': 'पैसों के पेज नहीं',
      'consultant': 'पैसों के पेज नहीं',
      'nurse': 'बिल नहीं दिखते',
      'clinicNurse': 'बिल नहीं दिखते',
      'billing': 'पर्चे नहीं दिखते',
      'pharmacy': 'हस्ताक्षर नहीं',
      'store': 'मरीज़ नहीं दिखते',
      'other': 'बिल नहीं दिखते',
    });
    return '$_temp0';
  }

  @override
  String get entryOwn => 'मेरी जानकारी';

  @override
  String get entryHelp => 'मदद';

  @override
  String get entryName => 'नाम';

  @override
  String get entryNameNeeded => 'अपना नाम लिखें';

  @override
  String get entryPhone => 'फ़ोन नंबर';

  @override
  String get entryPhoneWho => 'इसे सिर्फ़ साथ काम करने वाले देखते हैं';

  @override
  String get entryPhoneNeeded => '10 अंक चाहिए';

  @override
  String get entryEmailName => 'ईमेल';

  @override
  String get entryEmailNeeded => 'यह ईमेल अधूरा है';

  @override
  String get entryRegistration => 'रजिस्ट्रेशन नंबर';

  @override
  String get entryRegistrationHow => 'जाँचा हुआ। बदलने के लिए हमें कॉल करें।';

  @override
  String get entryHelpSearch => 'पूछें कि यह कैसे काम करता है';

  @override
  String get entryNoAnswer => 'इसका जवाब नहीं है';

  @override
  String get entryNoAnswerWhat => 'कॉल करें या लिखें, एक इंसान जवाब देगा।';

  @override
  String get entryPerson => 'किसी इंसान से बात करें';

  @override
  String get entryCallEmd => 'EaseMyDisease को कॉल करें';

  @override
  String get entryWriteEmd => 'हमें लिखें';

  @override
  String get entryNoNames => 'कृपया मरीज़ का नाम न लिखें।';

  @override
  String get entrySentEmd => 'मिल गया। हम ईमेल से जवाब देंगे।';

  @override
  String get entryWhatHappened => 'क्या हुआ?';

  @override
  String entryAsk(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'correct': 'पर्चा सुधारें',
      'print': 'लेटरहेड पर प्रिंट करें',
      'away': 'मुझे देर है या मैं नहीं हूँ',
      'team': 'टीम में किसी को जोड़ें',
      'find': 'मरीज़ खोजें',
      'late': 'डॉक्टर को देर है',
      'share': 'रिकॉर्ड की कॉपी दें',
      'price': 'क़ीमत बदलें',
      'who': 'कौन क्या देख सकता है',
      'doctor': 'डॉक्टर को बुलाएँ',
      'wrong': 'मैंने गलत माप लिखा',
      'place': 'दूसरी जगह काम',
      'noNet': 'इंटरनेट नहीं है',
      'offline': 'इंटरनेट नहीं है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryAnswer(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'correct': 'मरीज़ खोलें, फिर मुलाकात, फिर सुधारें। पुराना पर्चा रहता है, मरीज़ को नया दिखता है।',
      'print': 'हस्ताक्षर करें, फिर प्रिंट। अपने काग़ज़ के लिए लेटरहेड बंद कर सकते हैं।',
      'away': 'आज के नीचे देर या छुट्टी दबाएँ। जिनकी मुलाकात है, उन्हें बताया जाता है।',
      'team': 'टीम खोलें, फिर न्योता दें। वे एक कोड से आते हैं।',
      'find': 'कतार के ऊपर नाम, फ़ोन नंबर या टोकन लिखें।',
      'late': 'कतार के ऊपर डॉक्टर को दबाएँ, फिर देर।',
      'share': 'मरीज़ खोलें, फिर रिकॉर्ड की कॉपी। मरीज़ की हाँ ज़रूरी है।',
      'price': 'क़ीमतें खोलें और लाइन दबाएँ। पुराने बिल वैसे ही रहते हैं।',
      'who': 'टीम खोलें, फिर व्यक्ति। रिकॉर्ड कब किसने देखा, सब दर्ज है।',
      'doctor': 'मरीज़ खोलें और डॉक्टर को बुलाएँ दबाएँ। दिखेगा कि वे कब आ रहे हैं।',
      'wrong': 'वाइटल फिर खोलें और सही माप सेव करें। डॉक्टर ने गलत देखा हो तो बताएँ।',
      'place': 'मैं खोलें, फिर जगह बदलें। हर जगह की अपनी सूची है।',
      'noNet': 'बुलाना, टोकन और नकद जारी रखें। सब यहाँ रहता है और बाद में भेजा जाता है। UPI, बुकिंग और चेतावनी के लिए इंटरनेट चाहिए।',
      'offline': 'इंटरनेट के बिना कुछ सेव नहीं होता। पेज खुला रखें और बाद में फिर कोशिश करें।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get entryWeek => 'मेरा हफ़्ता';

  @override
  String get entryLeave => 'छुट्टी माँगें';

  @override
  String entryCanYou(Object day) {
    return 'क्या आप $day को आ सकते हैं?';
  }

  @override
  String get entryOnLeave => 'छुट्टी';

  @override
  String get entryDayOff => 'ख़ाली';

  @override
  String entryAskedFor(Object day, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'open': 'पूछा गया, जवाब बाक़ी',
      'yes': 'मंज़ूर',
      'no': 'संभव नहीं',
      'other': '',
    });
    return '$day: $_temp0';
  }

  @override
  String get entrySaidYes => 'यह अब आपके हफ़्ते में है';

  @override
  String get entrySaidNo => 'मैनेजर को पता है';

  @override
  String get entryLastDay => 'आख़िरी दिन';

  @override
  String get entryFirstDay => 'पहला दिन';

  @override
  String get entryLeaveAsked => 'मैनेजर को मिल गया';

  @override
  String get entrySwap => 'कोई और यह शिफ़्ट ले';

  @override
  String get entryWhoTakes => 'कौन लेगा';

  @override
  String get entryWrongSent => 'धन्यवाद, लिख लिया गया';

  @override
  String get entryWrongReads => 'अस्पताल इसे सुरक्षा बढ़ाने के लिए पढ़ता है। किसी को दोष नहीं दिया जाता।';

  @override
  String get entryWrongWhat => 'क्या था';

  @override
  String get entryWrongHurt => 'किसी को चोट लगी?';

  @override
  String get entryWrongDoctor => 'पहले डॉक्टर को बुलाएँ।';

  @override
  String get entryWrongWhere => 'कहाँ';

  @override
  String get entryWrongWhereHint => 'जैसे वार्ड 3';

  @override
  String get entryWrongHow => 'क्या हुआ';

  @override
  String get entryAskManager => 'मैनेजर से पूछें';

  @override
  String get entryInviteCode => 'आपके निमंत्रण का कोड';

  @override
  String get entryInviteUnknown => 'यह कोड काम नहीं करता। नया कोड माँगें।';

  @override
  String entryInviteOther(Object app) {
    return 'यह जगह $app ऐप में है।';
  }

  @override
  String entrySampleInvite(Object code) {
    return 'नमूना कोड: $code';
  }

  @override
  String get entryStartWhat => 'क्या शुरू करना है?';

  @override
  String entryPinWait(Object n) {
    return 'पाँच बार गलत। $n सेकंड रुकें।';
  }

  @override
  String get hospitalLeaving => 'आज छुट्टी';

  @override
  String get hospitalTheatre => 'ऑपरेशन थिएटर';

  @override
  String get hospitalWaste => 'कचरा राउंड';

  @override
  String get hospitalNoWards => 'अभी कोई वार्ड नहीं';

  @override
  String get hospitalFull => 'भरा';

  @override
  String get hospitalFree => 'अभी खाली';

  @override
  String get hospitalLeave => 'आज छुट्टी';

  @override
  String get hospitalBedsWord => 'बेड';

  @override
  String get hospitalWard => 'वार्ड';

  @override
  String get hospitalBeds => 'बेड';

  @override
  String get hospitalFreeHead => 'खाली';

  @override
  String hospitalWardSay(Object ward, Object taken, Object free) {
    return '$ward, $taken भरे, $free खाली';
  }

  @override
  String get hospitalNeeds => 'ध्यान दें';

  @override
  String get hospitalNoNeeds => 'कुछ बाकी नहीं';

  @override
  String hospitalNeed(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bed': '$about को बेड चाहिए',
      'clean': 'बेड $about साफ़ नहीं',
      'insurer': '$about, बीमा का इंतज़ार',
      'nurse': '$about, रात में 1 नर्स कम',
      'machine': '$about की जाँच बाकी',
      'order': '$about का ऑर्डर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalMin(Object n) {
    return '$n मिनट';
  }

  @override
  String get hospitalCleanerCalled => 'सफ़ाई वाले आ रहे हैं';

  @override
  String hospitalOrderOf(Object sum) {
    return '$sum का ऑर्डर?';
  }

  @override
  String get hospitalYes => 'हाँ, मँगाएँ';

  @override
  String get hospitalNo => 'नहीं';

  @override
  String get hospitalOrderYes => 'स्टोर मँगा सकता है';

  @override
  String get hospitalOrderNo => 'स्टोर को बता दिया';

  @override
  String hospitalBed(Object no) {
    return 'बेड $no';
  }

  @override
  String hospitalBedGiven(Object name, Object no) {
    return '$name को बेड $no';
  }

  @override
  String hospitalIsClean(Object no) {
    return 'बेड $no खाली है';
  }

  @override
  String hospitalGiveBed(Object name) {
    return '$name को दें';
  }

  @override
  String get hospitalItIsClean => 'साफ़ हो गया';

  @override
  String hospitalBedFree(Object no) {
    return 'बेड $no साफ़ करें';
  }

  @override
  String get hospitalNoLeavers => 'आज कोई छुट्टी नहीं';

  @override
  String hospitalToldFor(Object span) {
    return '$span पहले बताया: आज छुट्टी';
  }

  @override
  String hospitalHold(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'summary': 'सार', 'bill': 'बिल', 'medicines': 'दवाएँ', 'other': ''});
    return '$_temp0';
  }

  @override
  String get hospitalReminded => 'याद दिलाया';

  @override
  String get hospitalGone => 'वे चले गए';

  @override
  String hospitalHoldsLeft(num n) {
    return '$n बाकी';
  }

  @override
  String get hospitalAlso => 'और छुट्टी';

  @override
  String get hospitalReady => 'जाने को तैयार';

  @override
  String get hospitalNoTheatre => 'आज कोई ऑपरेशन नहीं';

  @override
  String hospitalRoom(Object n) {
    return 'कमरा $n';
  }

  @override
  String hospitalStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'ward': 'वार्ड में',
      'theatre': 'ऑपरेशन में',
      'recovery': 'होश में आ रहे',
      'back': 'वार्ड में वापस',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalOps(num n) {
    return '$n ऑपरेशन';
  }

  @override
  String get hospitalDuty => 'ड्यूटी पर';

  @override
  String get hospitalShift => 'पाली';

  @override
  String hospitalShiftName(String shift) {
    String _temp0 = intl.Intl.selectLogic(shift, {'morning': 'सुबह', 'evening': 'शाम', 'night': 'रात', 'other': ''});
    return '$_temp0';
  }

  @override
  String get hospitalAllHere => 'सब मौजूद हैं';

  @override
  String hospitalShort(Object ward) {
    return '$ward रात में, 1 कम';
  }

  @override
  String get hospitalAsked => 'पूछा गया';

  @override
  String get hospitalFirstYes => 'पहली हाँ को मिलेगा';

  @override
  String hospitalAskAll(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'सभी $n से पूछें', one: 'उनसे पूछें');
    return '$_temp0';
  }

  @override
  String hospitalHere(Object here, Object need) {
    return '$need में से $here मौजूद';
  }

  @override
  String get hospitalMachines => 'मशीनें';

  @override
  String get hospitalMachine => 'मशीन';

  @override
  String get hospitalNoMachines => 'अभी कोई मशीन नहीं';

  @override
  String get hospitalDays => 'दिन';

  @override
  String hospitalMachineWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pressure': 'प्रेशर जाँच',
      'calibration': 'कैलिब्रेशन',
      'contract': 'सालाना अनुबंध',
      'broken': 'मरम्मत',
      'daily': 'सालाना जाँच',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalMachineState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'stopped': 'इस्तेमाल न करें',
      'repair': 'मरम्मत में',
      'ready': 'तैयार',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalLate(Object n) {
    return '$n दिन देर';
  }

  @override
  String hospitalIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन में', zero: 'आज');
    return '$_temp0';
  }

  @override
  String get hospitalEngineer => 'इंजीनियर';

  @override
  String get hospitalNotBooked => 'बुक नहीं';

  @override
  String get hospitalOutOfUse => 'इस्तेमाल न करें';

  @override
  String get hospitalBookEngineer => 'इंजीनियर बुलाएँ';

  @override
  String get hospitalWasteDone => 'राउंड सेव हुआ';

  @override
  String hospitalKilos(Object n) {
    return '$n किलो गया';
  }

  @override
  String get hospitalKiloWord => 'किलोग्राम';

  @override
  String get hospitalSlip => 'गाड़ी की पर्ची';

  @override
  String get hospitalTakePhoto => 'फ़ोटो लें';

  @override
  String get hospitalSaveRound => 'राउंड सेव करें';

  @override
  String hospitalBag(String bag) {
    String _temp0 = intl.Intl.selectLogic(bag, {
      'yellow': 'पीला',
      'red': 'लाल',
      'white': 'सफ़ेद',
      'blue': 'नीला',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get hospitalAPatient => 'एक मरीज़';

  @override
  String hospitalWardFree(Object ward, Object free) {
    return '$ward, $free ख़ाली';
  }

  @override
  String get hospitalOxygen => 'ऑक्सीजन';

  @override
  String get hospitalMove => 'दूसरे बेड पर ले जाएँ';

  @override
  String hospitalMoveTo(Object name) {
    return '$name कहाँ जाएँगे?';
  }

  @override
  String hospitalMoved(Object name, Object no) {
    return '$name अब बेड $no में हैं';
  }

  @override
  String get hospitalWeek => 'यह हफ़्ता';

  @override
  String get hospitalDay => 'दिन';

  @override
  String get hospitalPerson => 'व्यक्ति';

  @override
  String get hospitalOff => 'खाली';

  @override
  String get hospitalOnLeave => 'छुट्टी';

  @override
  String hospitalLeaveAsks(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'छुट्टी, $n अनुरोध', zero: 'छुट्टी');
    return '$_temp0';
  }

  @override
  String get hospitalLeaveTitle => 'छुट्टी कौन माँग रहा है?';

  @override
  String get hospitalNoLeave => 'कोई छुट्टी नहीं माँग रहा';

  @override
  String hospitalTakes(Object name) {
    return '$name यह शिफ़्ट करेंगे';
  }

  @override
  String hospitalRest(Object n) {
    return 'सिर्फ़ $n घंटे का आराम';
  }

  @override
  String get hospitalRestWhat => 'दो शिफ़्टों के बीच ग्यारह घंटे सामान्य हैं।';

  @override
  String get hospitalPlanAnyway => 'फिर भी रखें';

  @override
  String get hospitalQuality => 'गुणवत्ता';

  @override
  String get hospitalLicences => 'लाइसेंस';

  @override
  String get hospitalNothingWrong => 'कोई रिपोर्ट नहीं';

  @override
  String hospitalCount(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'fall': 'गिरना', 'medicine': 'दवाएँ', 'needle': 'सुई', 'other': ''});
    return '$_temp0';
  }

  @override
  String get hospitalThisMonth => 'इस महीने';

  @override
  String get hospitalNeedsAnswer => 'क्या बदलेगा?';

  @override
  String get hospitalAllAnswered => 'सबका जवाब है';

  @override
  String get hospitalChanged => 'बदला गया';

  @override
  String get hospitalHurt => 'चोट';

  @override
  String get hospitalWhatChanges => 'अब से क्या बदलेगा';

  @override
  String get hospitalNewPaper => 'नया आ गया है';

  @override
  String get hospitalPaperAsked => 'नया माँगा गया है';

  @override
  String get hospitalEnds => 'मान्य तिथि';

  @override
  String get hospitalAddPaper => 'लाइसेंस जोड़ें';

  @override
  String get hospitalNoPapers => 'अभी कोई लाइसेंस नहीं';

  @override
  String get hospitalPaperName => 'किस चीज़ का है?';

  @override
  String get hospitalPaperNo => 'नंबर';

  @override
  String get hospitalChooseDay => 'दिन चुनें';

  @override
  String get hospitalAddMachine => 'मशीन जोड़ें';

  @override
  String get hospitalMachineName => 'मशीन का नाम';

  @override
  String get hospitalPlace => 'कहाँ रखी है';

  @override
  String get hospitalNextCheck => 'अगली जाँच';

  @override
  String get hospitalServiced => 'इंजीनियर आ चुका है';

  @override
  String get hospitalServicedBy => 'किसने किया?';

  @override
  String get hospitalPast => 'पहले क्या हुआ';

  @override
  String get hospitalRounds => 'पिछले चक्कर';

  @override
  String get hospitalDropPaper => 'कागज़ यहाँ छोड़ें';

  @override
  String hospitalWithPaper(String day) {
    return '$day, कागज़ के साथ';
  }

  @override
  String get hospitalAddScan => 'कागज़ जोड़ें';

  @override
  String get hospitalStaysOut => 'इंजीनियर की जाँच पास होने तक बंद';

  @override
  String get hospitalBackInUse => 'फिर इस्तेमाल करें?';

  @override
  String get hospitalBackInUseYes => 'इस्तेमाल कर सकते हैं';

  @override
  String hospitalCheckResult(String passed) {
    String _temp0 = intl.Intl.selectLogic(passed, {'yes': 'पास', 'no': 'फ़ेल', 'other': ''});
    return '$_temp0';
  }

  @override
  String get hospitalCheckAsk => 'नतीजा क्या रहा?';

  @override
  String get hospitalCheckDay => 'जाँच का दिन';

  @override
  String get hospitalCheckPaper => 'प्रमाणपत्र का नंबर';

  @override
  String get hospitalOther => 'कोई और';

  @override
  String get hospitalCompany => 'कंपनी का नाम';

  @override
  String hospitalRestHours(Object n) {
    return '$n घंटे आराम';
  }

  @override
  String get hospitalRestDays => 'कल कोई शिफ़्ट नहीं';

  @override
  String get hospitalNobodyRested => 'इस वार्ड का कोई खाली और आराम किया हुआ नहीं है।';

  @override
  String get labSamples => 'सैंपल';

  @override
  String get labOpen => 'लैब में';

  @override
  String get labToSign => 'हस्ताक्षर बाकी';

  @override
  String get labLate => 'देर';

  @override
  String get labScanTube => 'ट्यूब स्कैन करें';

  @override
  String get labNoTubes => 'अभी कोई सैंपल नहीं';

  @override
  String get labShow => 'दिखाएँ';

  @override
  String get labInLab => 'लैब में';

  @override
  String get labReleased => 'जारी';

  @override
  String get labTube => 'ट्यूब';

  @override
  String get labPatient => 'मरीज़';

  @override
  String get labTests => 'जाँच';

  @override
  String get labWhere => 'कहाँ';

  @override
  String get labDue => 'कब तक';

  @override
  String labTrouble(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {'clotted': 'जम गया', 'little': 'खून कम', 'other': ''});
    return '$_temp0';
  }

  @override
  String get labTroubleWhat => 'दोबारा लेना होगा।';

  @override
  String labStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'collected': 'लिया गया',
      'received': 'लैब में पहुँचा',
      'running': 'मशीन पर',
      'checked': 'पहली जाँच हुई',
      'released': 'जारी',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labNoTube => 'इस नंबर की ट्यूब नहीं';

  @override
  String labTubeNo(Object no) {
    return 'ट्यूब $no';
  }

  @override
  String get labAgain => 'दोबारा लें';

  @override
  String get labAgainAsked => 'वार्ड दोबारा लेगा';

  @override
  String get labReceive => 'पहुँच गया';

  @override
  String get labStart => 'मशीन पर लगाएँ';

  @override
  String get labEnter => 'नतीजे देखें';

  @override
  String get labType => 'नतीजे लिखें';

  @override
  String labTypeFrom(Object machine) {
    return '$machine जो दिखाए, वही लिखें।';
  }

  @override
  String get labInWords => 'नतीजा शब्दों में';

  @override
  String get labGrownUps => 'ये सीमाएँ बड़ों के लिए हैं।';

  @override
  String labNoneDoes(Object test) {
    return 'यहाँ कोई मशीन $test नहीं करती';
  }

  @override
  String labControlFirst(Object machine) {
    return '$machine: पहले कंट्रोल चलाएँ';
  }

  @override
  String get labWaitsSign => 'पैथोलॉजिस्ट बाकी';

  @override
  String get labPrintReport => 'रिपोर्ट प्रिंट करें';

  @override
  String get labFirstDone => 'पहली जाँच हुई, एक बाकी';

  @override
  String get labResults => 'नतीजे';

  @override
  String labFromMachine(Object machine) {
    return '$machine से। केवल ग़लत को बदलें।';
  }

  @override
  String get labFirstCheck => 'पहली जाँच पूरी';

  @override
  String labRange(Object lo, Object hi) {
    return 'सामान्य सीमा $lo से $hi';
  }

  @override
  String get labToSignTitle => 'हस्ताक्षर बाकी';

  @override
  String get labAllSigned => 'आपके लिए कुछ बाकी नहीं';

  @override
  String labCritical(Object name) {
    return '$name: अभी कॉल करें';
  }

  @override
  String labOffIn(Object n, Object tests) {
    return '$n सीमा से बाहर, $tests';
  }

  @override
  String get labDoctorKnows => 'डॉक्टर को पता है';

  @override
  String get labCallFirst => 'पहले डॉक्टर को कॉल करें';

  @override
  String labFirstBy(Object name) {
    return 'पहली जाँच: $name';
  }

  @override
  String labLast(Object value) {
    return 'पिछली बार $value';
  }

  @override
  String get labRunAgain => 'फिर चलाएँ';

  @override
  String get labRunsAgain => 'फिर से चल रहा है';

  @override
  String get labSign => 'हस्ताक्षर करें';

  @override
  String get labIsReleased => 'डॉक्टर को भेजा गया';

  @override
  String get labCallNow => 'अभी कॉल करें';

  @override
  String get labOnDuty => 'ड्यूटी पर';

  @override
  String get labCallPretend => 'यह नमूना कॉल नहीं करता';

  @override
  String get labIfNoAnswer => 'जवाब न मिले तो';

  @override
  String get labReadBack => 'डॉक्टर ने मान दोहराया';

  @override
  String get labReached => 'डॉक्टर को पता है';

  @override
  String get labCallNoted => 'कॉल समय के साथ दर्ज';

  @override
  String get labRound => 'सैंपल राउंड';

  @override
  String get labNoRound => 'कुछ लेना बाकी नहीं';

  @override
  String labRoundSay(Object done, Object all) {
    return '$all में से $done लिए गए';
  }

  @override
  String get labBox => 'डिब्बा 5 °C, सबसे पुरानी ट्यूब 25 मिनट';

  @override
  String get labCollect => 'सैंपल लें';

  @override
  String get labWhyNot => 'क्यों नहीं?';

  @override
  String labReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'away': 'बेड पर नहीं',
      'vein': 'नस नहीं मिली',
      'food': 'खा लिया है',
      'no': 'नहीं देना चाहते',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labWardTold => 'वार्ड को पता है';

  @override
  String get labCollected => 'सभी ट्यूब ली गईं';

  @override
  String labNote(String note) {
    String _temp0 = intl.Intl.selectLogic(note, {'bleeds': 'खून जल्दी नहीं रुकता। 5 मिनट दबाएँ।', 'other': ''});
    return '$_temp0';
  }

  @override
  String get labPerson => 'मरीज़';

  @override
  String get labPersonRight => 'सही मरीज़';

  @override
  String get labPersonAsk => 'नाम पूछें';

  @override
  String get labScan => 'स्कैन';

  @override
  String labColour(String colour) {
    String _temp0 = intl.Intl.selectLogic(colour, {
      'yellow': 'पीली ट्यूब',
      'purple': 'बैंगनी ट्यूब',
      'grey': 'धूसर ट्यूब',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labCouldNot => 'नहीं ले पाए';

  @override
  String get labMachines => 'मशीनें';

  @override
  String get labNoMachines => 'अभी कोई मशीन नहीं';

  @override
  String get labControlOk => 'कंट्रोल सही';

  @override
  String get labOut => 'बाहर';

  @override
  String get labRunning => 'चल रहे';

  @override
  String labControlSay(Object values) {
    return 'पिछले कंट्रोल: $values';
  }

  @override
  String get labControlDue => 'कंट्रोल बाकी है';

  @override
  String get labRunControl => 'कंट्रोल चलाएँ';

  @override
  String labPickup(Object time) {
    return 'अगली बार $time';
  }

  @override
  String labControlPassed(Object time) {
    return 'कंट्रोल सही $time';
  }

  @override
  String get labScans => 'स्कैन रूम';

  @override
  String get labNoScans => 'आज कोई स्कैन नहीं';

  @override
  String get labFormFirst => 'पहले फ़ॉर्म F';

  @override
  String get labToday => 'आज';

  @override
  String labScanState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'इंतज़ार में',
      'inside': 'अभी अंदर',
      'toReport': 'रिपोर्ट बाकी',
      'signed': 'हस्ताक्षर हुआ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labFillForm => 'फ़ॉर्म F भरें';

  @override
  String get labCallIn => 'अंदर बुलाएँ';

  @override
  String get labScanDone => 'स्कैन हो गया';

  @override
  String get labSeeReport => 'रिपोर्ट देखें';

  @override
  String get labWriteReport => 'रिपोर्ट लिखें';

  @override
  String get labForm => 'फ़ॉर्म F';

  @override
  String get labFormSaved => 'फ़ॉर्म F पूरा है';

  @override
  String get labWeek => 'हफ़्ता';

  @override
  String get labReasonFor => 'कारण';

  @override
  String get labAskedBy => 'किसने कहा';

  @override
  String get labPatientSays => 'मरीज़: मुझे लिंग नहीं जानना।';

  @override
  String get labDoctorSays => 'डॉक्टर: मैंने लिंग नहीं बताया।';

  @override
  String get labRegister => 'फ़ॉर्म F रजिस्टर';

  @override
  String get labNoForms => 'अभी कोई फ़ॉर्म नहीं';

  @override
  String get labFormsWhole => 'सभी फ़ॉर्म पूरे';

  @override
  String labFormGaps(num n) {
    return '$n फ़ॉर्म अधूरे';
  }

  @override
  String get labReportDue => 'मासिक रिपोर्ट 5 जुलाई तक';

  @override
  String get labMakeReport => 'रिपोर्ट प्रिंट करें';

  @override
  String get labNo => 'नं.';

  @override
  String get labDay => 'दिन';

  @override
  String get labFormShort => 'फ़ॉर्म';

  @override
  String get labWhole => 'पूरा';

  @override
  String get labSignMissing => 'हस्ताक्षर नहीं';

  @override
  String get labReport => 'स्कैन रिपोर्ट';

  @override
  String get labReportSigned => 'हस्ताक्षर हुए, भेजा गया';

  @override
  String labPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'lungs': 'फेफड़े',
      'heart': 'दिल',
      'bones': 'हड्डियाँ',
      'liver': 'लिवर',
      'gallbladder': 'पित्त की थैली',
      'kidneys': 'किडनी',
      'spleen': 'तिल्ली',
      'bladder': 'पेशाब की थैली',
      'bone': 'हड्डी',
      'joint': 'जोड़',
      'soft': 'हड्डी के आसपास',
      'right': 'दायाँ स्तन',
      'left': 'बायाँ स्तन',
      'armpits': 'बगल',
      'heartbeat': 'धड़कन',
      'growth': 'बढ़त',
      'water': 'बच्चे के आसपास का पानी',
      'placenta': 'प्लेसेंटा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labUsual => 'सामान्य';

  @override
  String get labWhatYouSee => 'क्या दिखता है';

  @override
  String get labInShort => 'संक्षेप में';

  @override
  String labControlFailed(Object time) {
    return 'कंट्रोल फेल $time। मशीन बंद है।';
  }

  @override
  String get labControlAgain => 'कंट्रोल फिर चलाएँ';

  @override
  String labControlStops(Object name) {
    return '$name अभी कोई ट्यूब नहीं लेगी';
  }

  @override
  String get labControlValue => 'कंट्रोल में क्या आया?';

  @override
  String labControlRange(Object lo, Object hi) {
    return '$lo से $hi होना चाहिए';
  }

  @override
  String get labWhichMachine => 'किस मशीन पर?';

  @override
  String get labAddPerson => 'व्यक्ति जोड़ें';

  @override
  String labAdded(Object name) {
    return '$name सूची में हैं';
  }

  @override
  String get labCounter => 'लैब काउंटर';

  @override
  String get labPickTest => 'जाँच चुनें';

  @override
  String labAgainType(Object name) {
    return '$name: फिर से लिखें';
  }

  @override
  String get labAgainWhy => 'यह सीमा से बहुत बाहर है।';

  @override
  String get labAgainSame => 'यह वही है';

  @override
  String get labNotSame => 'पहले जैसा नहीं। मशीन पर देखें।';

  @override
  String get labComment => 'टिप्पणी';

  @override
  String get labCommentAdd => 'टिप्पणी जोड़ें';

  @override
  String get labCommentChange => 'टिप्पणी बदलें';

  @override
  String get labCorrect => 'रिपोर्ट सुधारें';

  @override
  String get labCorrectWhat => 'डॉक्टर को दोनों नतीजे मिलते हैं।';

  @override
  String get labCorrectSign => 'नई रिपोर्ट पर हस्ताक्षर करें';

  @override
  String get labCorrectedSent => 'डॉक्टर को नई रिपोर्ट मिलेगी';

  @override
  String labCorrectedWas(Object name, Object value) {
    return '$name सुधारा गया, पहले $value';
  }

  @override
  String get labWhichValue => 'कौन सा नतीजा?';

  @override
  String labRightValue(Object name, Object unit) {
    return 'सही नतीजा: $name, $unit';
  }

  @override
  String labWas(Object value) {
    return 'लिखा है $value';
  }

  @override
  String get labWhyWrong => 'क्या गलत था?';

  @override
  String labPictures(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n तस्वीरें',
      one: '1 तस्वीर',
      zero: 'अभी कोई तस्वीर नहीं',
    );
    return '$_temp0';
  }

  @override
  String get labCannotWait => 'यह रुक नहीं सकता। डॉक्टर को अभी पता चले।';

  @override
  String labToldTo(Object name) {
    return '$name को पता है';
  }

  @override
  String get labSaidBack => 'डॉक्टर ने इसे दोहराया';

  @override
  String labCallWho(Object name) {
    return '$name को कॉल करें';
  }

  @override
  String labFormOf(Object no, Object week, Object day) {
    return 'नं. $no, हफ़्ता $week, $day';
  }

  @override
  String labFormSignedBy(Object name, Object day) {
    return '$name के हस्ताक्षर, $day';
  }

  @override
  String get labFormNever => 'बच्चे का लिंग न पूछा जाता है, न लिखा जाता है।';

  @override
  String get labRelative => 'पति या पिता';

  @override
  String get labAddress => 'पूरा पता';

  @override
  String get labChildren => 'जीवित बच्चे';

  @override
  String labChildrenSay(Object sons, Object daughters) {
    return '$sons बेटे, $daughters बेटियाँ';
  }

  @override
  String get labSons => 'बेटे';

  @override
  String get labDaughters => 'बेटियाँ';

  @override
  String get labNotAsked => 'अभी पूछा नहीं';

  @override
  String get labNone => 'कोई नहीं';

  @override
  String labNoneOf(Object name) {
    return '$name: कोई नहीं';
  }

  @override
  String labFormReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'dates': 'गर्भ के हफ़्ते',
      'growth': 'बच्चे की बढ़त',
      'bleeding': 'खून आना',
      'position': 'बच्चा कैसे लेटा है',
      'water': 'बच्चे के आसपास का पानी',
      'pain': 'दर्द',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labNeeded => 'अभी बाकी है';

  @override
  String get labSignForm => 'फ़ॉर्म F पर हस्ताक्षर करें';

  @override
  String get labPrintForm => 'फ़ॉर्म प्रिंट करें';

  @override
  String labAskToSign(Object name) {
    return '$name से हस्ताक्षर माँगें';
  }

  @override
  String labAskedToSign(Object name) {
    return '$name से हस्ताक्षर माँगे गए';
  }

  @override
  String labGapsIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लाइनें बाकी', one: '1 लाइन बाकी');
    return '$_temp0';
  }

  @override
  String get linkPagesMessage => 'मैसेज';

  @override
  String get linkPagesSend => 'भेजें';

  @override
  String linkPagesCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get linkPagesSample => 'नमूना चैट';

  @override
  String get linkPagesNothingSent => 'यहाँ से कुछ भेजा नहीं जाता';

  @override
  String get linkPagesNobodyCalled => 'सिर्फ़ नमूना है। किसी को कॉल नहीं होती।';

  @override
  String get linkPagesAnswers => 'जवाब';

  @override
  String linkPagesFromDoctor(String time) {
    return '$time, डॉक्टर की ओर से';
  }

  @override
  String linkPagesAutomatic(String time) {
    return '$time, अपने आप';
  }

  @override
  String linkPagesDayAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'मुलाकात के बाद दिन $n',
      zero: 'मुलाकात का दिन',
    );
    return '$_temp0';
  }

  @override
  String get linkPagesChat => 'चैट';

  @override
  String get linkPagesNoChat => 'यह चैट यहाँ नहीं है';

  @override
  String get linkPagesNoChatNote => 'शायद यह फ़ॉलो-अप की सूची से पुरानी है।';

  @override
  String get linkPagesMessagesOff => 'इन्होंने मैसेज बंद किए हैं। कॉल करें।';

  @override
  String get linkPagesYourVisit => 'आपकी मुलाकात';

  @override
  String get linkPagesNoVisit => 'इस लिंक पर कोई मुलाकात नहीं है';

  @override
  String get linkPagesNoVisitNote => 'क्लिनिक से लिंक फिर भेजने को कहें।';

  @override
  String get linkPagesDailyTablets => 'गोलियाँ';

  @override
  String get linkPagesMedicines => 'दवाएँ';

  @override
  String get linkPagesReminders => 'रिमाइंडर';

  @override
  String get linkPagesOn => 'चालू';

  @override
  String get linkPagesOff => 'बंद';

  @override
  String linkPagesSomeOn(int n, int all) {
    return '$all में से $n';
  }

  @override
  String get linkPagesAskAmount => 'मात्रा यहाँ नहीं लिखी है। क्लिनिक से पूछें।';

  @override
  String get linkPagesClose => 'बंद करें';

  @override
  String get linkPagesRemindMe => 'मुझे याद दिलाएँ';

  @override
  String get linkPagesNoNotifications => 'फ़ोन ने नोटिफ़िकेशन की इजाज़त नहीं दी, इसलिए कुछ चालू नहीं हुआ।';

  @override
  String get linkPagesOpenSettings => 'फ़ोन की सेटिंग खोलें';

  @override
  String get linkPagesNext => 'अगली मुलाकात';

  @override
  String get linkPagesBooked => 'बुक है';

  @override
  String get linkPagesCallToChange => 'बदलने के लिए कॉल करें';

  @override
  String get linkPagesCheckIn => 'हाल-चाल';

  @override
  String get linkPagesSent => 'भेज दिया';

  @override
  String linkPagesLog(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {'glucose': 'शुगर लिखें', 'other': 'माप लिखें'});
    return '$_temp0';
  }

  @override
  String get linkPagesTests => 'जाँच';

  @override
  String linkPagesInMonths(int n) {
    return '$n महीने में';
  }

  @override
  String linkPagesTestsBy(String date) {
    return 'जाँच, $date तक';
  }

  @override
  String get linkPagesAnyLab => 'आपकी पसंद की लैब में';

  @override
  String get linkPagesMyRecord => 'आपका रिकॉर्ड';

  @override
  String linkPagesDoctorGets(String doctor) {
    return 'हाल-चाल $doctor को मिलता है।';
  }

  @override
  String get linkPagesAdvice => 'सलाह';

  @override
  String linkPagesTranslated(String original) {
    return 'मशीन का अनुवाद। असल में लिखा है: $original';
  }

  @override
  String linkPagesSignedBy(String doctor) {
    return '$doctor के हस्ताक्षर';
  }

  @override
  String get linkPagesPrescription => 'पर्चा';

  @override
  String get linkPagesDownload => 'पर्चा डाउनलोड करें';

  @override
  String get linkPagesValue => 'माप';

  @override
  String linkPagesValueIn(String unit) {
    return 'माप, $unit में';
  }

  @override
  String get linkPagesNumberNeeded => 'नंबर लिखें';

  @override
  String linkPagesNumberBetween(String low, String high) {
    return '$low से $high के बीच का नंबर लिखें';
  }

  @override
  String get linkPagesOnlyHere => 'सिर्फ़ इसी फ़ोन पर रहेगा';

  @override
  String get linkPagesSavedHere => 'इस फ़ोन पर सेव हुआ';

  @override
  String linkPagesDayCheckIn(int n) {
    return 'दिन $n का हाल-चाल';
  }

  @override
  String linkPagesStep(int at, int of) {
    return '$of में से चरण $at';
  }

  @override
  String get linkPagesHowAreYou => 'अब तबीयत कैसी है?';

  @override
  String linkPagesDaysOn(int n, String medicine) {
    return '$medicine के $n दिन';
  }

  @override
  String linkPagesSinceVisit(String date) {
    return '$date की मुलाकात के बाद से';
  }

  @override
  String get linkPagesAnyOfThese => 'इनमें से कुछ हुआ?';

  @override
  String get linkPagesAllThatFit => 'जो भी हुआ हो, चुनें';

  @override
  String get linkPagesNoneOfThese => 'इनमें से कोई नहीं';

  @override
  String linkPagesAnythingElse(String doctor) {
    return '$doctor से और कुछ कहना है?';
  }

  @override
  String get linkPagesCanBeEmpty => 'खाली छोड़ सकते हैं';

  @override
  String get linkPagesYourWords => 'अपने शब्दों में';

  @override
  String get linkPagesUnwell => 'बेहोशी या बहुत ख़राब हाल?';

  @override
  String get linkPagesUnwellNow => 'अभी 112 पर कॉल करें या पास के अस्पताल जाएँ।';

  @override
  String get linkPagesUnwellNoWait => '112 पर कॉल करें या पास के अस्पताल जाएँ। जवाब का इंतज़ार न करें।';

  @override
  String get linkPagesNextStep => 'आगे';

  @override
  String linkPagesSendTo(String doctor) {
    return '$doctor को भेजें';
  }

  @override
  String linkPagesSentTo(String doctor) {
    return '$doctor को भेजा गया';
  }

  @override
  String get linkPagesNotRead => 'हो सकता है डॉक्टर ने अभी न पढ़ा हो।';

  @override
  String get linkPagesWhoCanSee => 'रिकॉर्ड कौन देखता है';

  @override
  String linkPagesUntil(String date) {
    return '$date तक';
  }

  @override
  String get linkPagesNeverOpened => 'अभी तक नहीं खोला';

  @override
  String linkPagesKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'मुलाकातें',
      'prescription': 'पर्चे',
      'diagnosticReport': 'लैब रिपोर्ट',
      'wellness': 'घर की माप',
      'immunization': 'टीके',
      'invoice': 'बिल',
      'dischargeSummary': 'अस्पताल में भर्ती',
      'other': 'दूसरे काग़ज़',
    });
    return '$_temp0';
  }

  @override
  String get linkPagesNobody => 'अब कोई नहीं देख सकता';

  @override
  String get linkPagesNobodyNote => 'जो देखा या सेव किया जा चुका है, वह उनके पास रहेगा।';

  @override
  String get linkPagesWhoSaw => 'आपके रिकॉर्ड किसने देखे';

  @override
  String get linkPagesLastTimeOnly => 'यहाँ सिर्फ़ आख़िरी बार का समय है';

  @override
  String get linkPagesIfYouAgree => 'केवल आपकी सहमति से';

  @override
  String linkPagesCheckInsUntil(String date) {
    return 'हाल-चाल, $date तक';
  }

  @override
  String get linkPagesSayFollowUp => 'क्लिनिक के रिमाइंडर और हाल-चाल';

  @override
  String get linkPagesImprove => 'EMD को बेहतर बनाना';

  @override
  String get linkPagesAnonymised => 'आपके डेटा से, नाम हटाकर';

  @override
  String get linkPagesSayImprove => 'आपके डेटा से, नाम हटाकर, EMD को बेहतर बनाना';

  @override
  String linkPagesNowSees(String name, int n, int all) {
    return '$name अब $all में से $n तरह के रिकॉर्ड देख सकता है';
  }

  @override
  String linkPagesStop(String name) {
    return '$name को रोकें?';
  }

  @override
  String get linkPagesStopNote => 'आगे वे कुछ नहीं देख पाएँगे। जो देखा या सेव किया जा चुका है, वह उनके पास रहेगा।';

  @override
  String get linkPagesWithdrawAccess => 'पहुँच वापस लें';

  @override
  String get linkPagesKeepSharing => 'साझा रखें';

  @override
  String linkPagesStopped(String name) {
    return '$name अब आपका रिकॉर्ड नहीं देख सकता';
  }

  @override
  String get linkPagesChange => 'बदलें';

  @override
  String get linkPagesWithdraw => 'वापस लें';

  @override
  String get linkPagesOrderOnly => 'सिर्फ़ जाँच का ऑर्डर';

  @override
  String get linkPagesWhy => 'क्यों';

  @override
  String get linkPagesEnds => 'कब तक';

  @override
  String get linkPagesLastUsed => 'आख़िरी बार खोला';

  @override
  String get linkPagesTreatment => 'इस क्लिनिक में आपका इलाज';

  @override
  String linkPagesToRun(String tests) {
    return 'डॉक्टर की लिखी जाँच करने के लिए: $tests';
  }

  @override
  String get linkPagesWhatCanTheySee => 'वे क्या देख सकते हैं?';

  @override
  String get linkPagesNothingChosen => 'कुछ भी साझा न करना हो तो पीछे जाकर वापस लें।';

  @override
  String get linkPagesBook => 'मुलाकात बुक करें';

  @override
  String get linkPagesPickTime => 'समय चुनें';

  @override
  String get linkPagesFreeTimes => 'खाली समय';

  @override
  String get linkPagesNoTimes => 'कोई खाली समय नहीं';

  @override
  String get linkPagesNoTimesNote => 'कृपया क्लिनिक को कॉल करें।';

  @override
  String get linkPagesEmergency => 'आपात स्थिति? 112 पर कॉल करें।';

  @override
  String get linkPagesWhoFor => 'मुलाकात किसके लिए है?';

  @override
  String get linkPagesName => 'नाम';

  @override
  String get linkPagesNameNeeded => 'नाम लिखें';

  @override
  String get linkPagesPhone => 'फ़ोन';

  @override
  String get linkPagesPhoneWhy => 'सिर्फ़ इस मुलाकात के लिए';

  @override
  String get linkPagesPhoneNeeded => '10 अंक लिखें';

  @override
  String get linkPagesBookIt => 'बुक करें';

  @override
  String linkPagesBookFor(String fee) {
    return 'बुक करें, $fee';
  }

  @override
  String get linkPagesTimeTaken => 'यह समय अभी किसी ने ले लिया। दूसरा चुनें।';

  @override
  String linkPagesPayThere(String fee) {
    return '$fee, क्लिनिक में दें';
  }

  @override
  String linkPagesCallsYou(String phone) {
    return 'क्लिनिक $phone पर कॉल करेगा';
  }

  @override
  String get linkPagesShareRecords => 'अपने रिकॉर्ड साझा करें';

  @override
  String get linkPagesShareRecordsNote => 'इस क्लिनिक से, इस मुलाकात के लिए। कभी भी वापस लें।';

  @override
  String get linkPagesSignInFirst => 'सिर्फ़ झलक। पहले साइन इन करना होगा।';

  @override
  String linkPagesPayNow(String fee) {
    return 'अभी $fee दें';
  }

  @override
  String get linkPagesUpiSample => 'सिर्फ़ झलक। यहाँ आपका UPI ऐप खुलेगा।';

  @override
  String get linkPagesCancel => 'मुलाकात रद्द करें';

  @override
  String get linkPagesCancelAsk => 'यह मुलाकात रद्द करें?';

  @override
  String get linkPagesKeep => 'रहने दें';

  @override
  String get linkPagesCancelled => 'रद्द हुआ। कुछ बुक नहीं है।';

  @override
  String get linkPagesBirthYear => 'आपका जन्म कब हुआ?';

  @override
  String get linkPagesBirthYearWhy => 'ताकि यह मुलाकात सिर्फ़ आप खोलें।';

  @override
  String get linkPagesYear => 'जन्म का साल';

  @override
  String get linkPagesWrongYear => 'क्लिनिक के पास यह साल नहीं है।';

  @override
  String get linkPagesOpen => 'मुलाकात खोलें';

  @override
  String get linkPagesCodeEnded => 'यह कोड अब नहीं चलता';

  @override
  String get linkPagesCodeEndedNote => 'यह एक दिन में एक बार खुलता है। क्लिनिक से नया माँगें।';

  @override
  String get linkPagesToCalendar => 'अपने कैलेंडर में जोड़ें';

  @override
  String linkPagesVisitWith(String doctor) {
    return 'मुलाकात, $doctor';
  }

  @override
  String get linkPagesGetApp => 'ऐप लें';

  @override
  String get linkPagesNoStoreYet => 'ऐप अभी स्टोर में नहीं है';

  @override
  String linkPagesFirstLine(Object name) {
    return '$name को लिखें';
  }

  @override
  String get linkPagesNotUrgent => 'पढ़ने में समय लग सकता है। ज़रूरी हो तो कॉल करें।';

  @override
  String get linkPagesQuick => 'झटपट जवाब';

  @override
  String get linkPagesQuickGood => 'अच्छा है, ऐसे ही जारी रखें';

  @override
  String get linkPagesQuickCome => 'कृपया कल आएँ';

  @override
  String get linkPagesQuickCall => 'मैं आज आपको कॉल करूँगा';

  @override
  String get linkPagesYouAre => 'आपका नंबर';

  @override
  String linkPagesAboutMinutes(Object n) {
    return 'लगभग $n मिनट';
  }

  @override
  String linkPagesYourTurn(Object n) {
    return 'आपकी बारी है। कमरा $n';
  }

  @override
  String get linkPagesWasCalled => 'आपको बुलाया गया था। काउंटर पर पूछें';

  @override
  String get linkPagesOver => 'यह मुलाकात हो चुकी है';

  @override
  String get linkPagesInside => 'अभी अंदर';

  @override
  String get linkPagesBefore => 'आपसे पहले';

  @override
  String get linkPagesRoom => 'कमरा';

  @override
  String linkPagesLate(Object n) {
    return 'डॉक्टर $n मिनट देर से हैं।';
  }

  @override
  String get linkPagesCallClinic => 'क्लिनिक को फ़ोन करें';

  @override
  String get linkPagesWayThere => 'वहाँ का रास्ता';

  @override
  String get linkPagesOldToken => 'यह नंबर आज का नहीं है';

  @override
  String get linkPagesOldTokenNote => 'काउंटर पर नया नंबर माँगें।';

  @override
  String get noticesWhich => 'कौन सी सूचनाएँ';

  @override
  String get noticesNone => 'आज कुछ नया नहीं';

  @override
  String get noticesNow => 'अभी';

  @override
  String noticesTitle(String kind, Object name, num n) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'danger': '$name, ख़तरनाक नतीजा',
      'call': '$name को अभी आपकी ज़रूरत है',
      'reply': '$name ने जवाब दिया',
      'wrote': '$name ने आपको लिखा',
      'reports': '$n नई रिपोर्ट',
      'task': '$name का नया काम',
      'coming': '$name आ रहे हैं',
      'order': '$name के लिए डॉक्टर का नया आदेश',
      'arrived': '$name अब वार्ड में हैं',
      'booked': '$name ने मुलाकात बुक की',
      'cancelled': '$name ने मुलाकात रद्द की',
      'late': '$name को देर हो रही है',
      'worse': '$name की तबीयत और खराब है',
      'claim': 'बीमा कंपनी $name के बारे में पूछ रही है',
      'bedReady': 'बेड $name तैयार है',
      'approve': '$n काम आपकी हाँ के लिए रुके हैं',
      'joined': '$name टीम में आए',
      'paper': '$name पर हस्ताक्षर बाकी हैं',
      'low': '$name कम हो रहा है',
      'urgent': '$n ज़रूरी सैंपल',
      'again': '$name, नया सैंपल चाहिए',
      'register': 'रजिस्टर में $n जगह खाली',
      'refill': '$name रिफ़िल माँग रहे हैं',
      'away': '$name कल नहीं आ सकते',
      'clinic': '$name जुड़ना चाहता है',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String noticesKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'danger': 'ख़तरनाक नतीजे',
      'call': 'ज़रूरी कॉल',
      'reply': 'मुलाकात के बाद के जवाब',
      'wrote': 'संदेश',
      'reports': 'नई रिपोर्ट',
      'task': 'नए काम',
      'coming': 'डॉक्टर आ रहे हैं',
      'order': 'डॉक्टर के नए आदेश',
      'arrived': 'वार्ड में नए',
      'booked': 'नई बुकिंग',
      'cancelled': 'रद्द मुलाकातें',
      'late': 'डॉक्टर को देर',
      'worse': 'तबीयत और खराब',
      'claim': 'बीमा कंपनी के सवाल',
      'bedReady': 'तैयार बेड',
      'approve': 'आपकी हाँ बाकी',
      'joined': 'टीम में नए',
      'paper': 'बाकी हस्ताक्षर',
      'low': 'कम स्टॉक',
      'urgent': 'ज़रूरी सैंपल',
      'again': 'दोबारा सैंपल',
      'register': 'रजिस्टर में खाली जगह',
      'refill': 'रिफ़िल',
      'away': 'जो नहीं आ सकते',
      'clinic': 'नए क्लिनिक',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get noticesAlways => 'हमेशा चालू';

  @override
  String get noticesQuiet => 'ड्यूटी के बाद शांत';

  @override
  String get noticesQuietWhat => 'ज़रूरी कॉल फिर भी बजेगी';

  @override
  String get noticesCall => 'अभी ज़रूरत है';

  @override
  String get noticesNoCall => 'यह कॉल पूरी हो गई';

  @override
  String get noticesWhere => 'कहाँ';

  @override
  String get noticesFrom => 'किसने बुलाया';

  @override
  String get noticesSince => 'कब';

  @override
  String noticesKnows(Object name) {
    return '$name को पता है कि आप आ रहे हैं';
  }

  @override
  String get noticesComing => 'मैं आ रहा हूँ';

  @override
  String get noticesOpenBed => 'बेड देखें';

  @override
  String get noticesCallBack => 'मैं अभी वापस कॉल करता हूँ';

  @override
  String get nurseWard => 'वार्ड 3';

  @override
  String get nurseInUse => 'भरे';

  @override
  String get nurseFree => 'खाली';

  @override
  String get nurseLeaving => 'जा रहे';

  @override
  String get nurseSupplies => 'सामान';

  @override
  String get nurseNoBeds => 'अभी कोई बेड नहीं';

  @override
  String get nurseShow => 'दिखाएँ';

  @override
  String nurseMine(Object n) {
    return 'मेरे $n';
  }

  @override
  String nurseAll(Object n) {
    return 'वार्ड $n';
  }

  @override
  String nurseBed(Object no) {
    return 'बेड $no';
  }

  @override
  String get nurseCleaning => 'सफ़ाई हो रही है';

  @override
  String get nurseIsClean => 'साफ़ हो गया';

  @override
  String nurseBedFree(Object no) {
    return 'बेड $no खाली है';
  }

  @override
  String get nurseNobody => 'इस बेड पर कोई नहीं';

  @override
  String nurseDay(Object n) {
    return 'दिन $n';
  }

  @override
  String get nurseVitals => 'वाइटल';

  @override
  String get nurseGive => 'दवाएँ';

  @override
  String nurseDue(num n) {
    return '$n खुराक बाकी';
  }

  @override
  String get nurseUsed => 'लगा सामान';

  @override
  String get nurseToDo => 'करना है';

  @override
  String get nurseCallDoctor => 'डॉक्टर को बुलाएँ';

  @override
  String get nurseCalling => 'डॉक्टर को बुला रहे हैं';

  @override
  String nurseNoAnswer(Object time) {
    return 'जवाब नहीं, $time';
  }

  @override
  String get nurseRings => 'घंटी बज रही है';

  @override
  String get nurseIn5 => '5 मिनट में';

  @override
  String get nurseDoctorCame => 'डॉक्टर आ गए';

  @override
  String get nurseVitalsSaved => 'वाइटल सेव हुए';

  @override
  String get nurseSaveAndCall => 'सेव करें, डॉक्टर बुलाएँ';

  @override
  String get nurseLastTime => 'धूसर में: पिछली बार';

  @override
  String nurseRound(Object time) {
    return '$time राउंड';
  }

  @override
  String get nurseNoDoses => 'कोई खुराक बाकी नहीं';

  @override
  String nurseOf(Object n) {
    return '/ $n हुई';
  }

  @override
  String nurseBarSay(Object done, Object all) {
    return '$all में से $done खुराक हुईं';
  }

  @override
  String get nurseHeldOne => 'एक रोकी';

  @override
  String get nurseBedDone => 'यह बेड पूरा';

  @override
  String nurseReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'sick': 'उल्टी हो रही है',
      'low': 'BP या नब्ज़ बहुत कम',
      'away': 'बेड पर नहीं',
      'out': 'स्टॉक में नहीं',
      'no': 'लेना नहीं चाहते',
      'taste': 'निगल नहीं पाते',
      'enough': 'इससे तबीयत बिगड़ती है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseGiven(Object name) {
    return '$name दी गई';
  }

  @override
  String nurseNotGiven(Object name) {
    return '$name नहीं दी, दर्ज है';
  }

  @override
  String nurseLateBy(Object n) {
    return '$n मिनट देर';
  }

  @override
  String get nurseWrist => 'कलाई पट्टी';

  @override
  String get nurseStrip => 'दवा की पत्ती';

  @override
  String get nurseRightPerson => 'सही मरीज़';

  @override
  String get nurseRightMedicine => 'सही दवा';

  @override
  String get nurseScan => 'स्कैन';

  @override
  String get nurseGivenNow => 'दे दी';

  @override
  String get nurseHold => 'रोकें';

  @override
  String get nurseRefused => 'मना किया';

  @override
  String nurseUsedSaved(num n) {
    return '$n सामान सेव हुआ';
  }

  @override
  String nurseLeftHere(Object n) {
    return '$n बचे';
  }

  @override
  String nurseLess(Object name) {
    return 'एक $name कम';
  }

  @override
  String nurseMore(Object name) {
    return 'एक $name ज़्यादा';
  }

  @override
  String get nurseScanOther => 'कुछ और स्कैन करें';

  @override
  String get nurseScanPretend => 'इस नमूने में कैमरा नहीं';

  @override
  String get nurseAsked => 'स्टोर को अनुरोध मिल गया';

  @override
  String get nurseLow => 'कम बचा';

  @override
  String get nurseOnItsWay => 'रास्ते में';

  @override
  String nurseHereOf(Object n, Object usual) {
    return '$usual में से $n';
  }

  @override
  String get nurseAskStore => 'स्टोर से माँगें';

  @override
  String get nurseNoSupplies => 'अभी कोई सामान नहीं';

  @override
  String get nurseEnough => 'पर्याप्त';

  @override
  String get nurseQueue => 'पहले वाइटल';

  @override
  String get nurseQueueDone => 'सभी वाइटल हो गए';

  @override
  String get nurseTakeVitals => 'वाइटल लें';

  @override
  String get nurseThen => 'फिर';

  @override
  String get nurseWithDoctor => 'हो गया';

  @override
  String get nurseTheatre => 'ऑपरेशन';

  @override
  String get nurseNoTheatre => 'आज कोई ऑपरेशन नहीं';

  @override
  String nurseStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'ward': 'अभी वार्ड में',
      'theatre': 'ऑपरेशन में',
      'recovery': 'होश में आ रहे',
      'back': 'वार्ड में वापस',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseWardCheck(String check) {
    String _temp0 = intl.Intl.selectLogic(check, {
      'fasting': '6 AM से कुछ नहीं खाया',
      'consent': 'सहमति पर हस्ताक्षर',
      'band': 'कलाई पट्टी है',
      'rings': 'अंगूठी, नकली दाँत निकाले',
      'line': 'IV लाइन चालू',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseChecksLeft(num n) {
    return '$n जाँच बाकी';
  }

  @override
  String get nurseToTheatre => 'ऑपरेशन के लिए जाएँ';

  @override
  String get nurseOpenStops => 'जाँच सूची खोलें';

  @override
  String get nurseToday => 'आज';

  @override
  String nurseStop(String stop) {
    String _temp0 = intl.Intl.selectLogic(stop, {
      'sleep': 'बेहोशी से पहले',
      'cut': 'चीरे से पहले',
      'out': 'बाहर जाने से पहले',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseStopSay(Object n, Object all) {
    return '$all में से पड़ाव $n';
  }

  @override
  String get nurseReadAloud => 'ज़ोर से पढ़ें';

  @override
  String nurseStopLine(String line) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'person': 'नाम, ऑपरेशन, तरफ़',
      'consent': 'सहमति पर हस्ताक्षर',
      'mark': 'तरफ़ पर निशान',
      'allergy': 'एलर्जी पता है',
      'airway': 'साँस की नली जाँची',
      'names': 'नाम और काम बताए',
      'side': 'मरीज़, ऑपरेशन, तरफ़',
      'antibiotic': 'एंटीबायोटिक दी',
      'scans': 'स्कैन पर्दे पर',
      'blood': 'खून तैयार',
      'count': 'पट्टी, सुई गिनी',
      'label': 'सैंपल पर नाम',
      'machine': 'ख़राब मशीन दर्ज',
      'plan': 'होश में आने की योजना',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get nurseYes => 'हाँ';

  @override
  String get nurseNo => 'नहीं';

  @override
  String get nurseNotNeeded => 'ज़रूरी नहीं';

  @override
  String get nurseBackOnWard => 'वार्ड में वापस';

  @override
  String nurseBackAt(Object time) {
    return 'ऑपरेशन से वापस, $time';
  }

  @override
  String get nurseStopsClosed => 'तीनों पड़ाव पूरे';

  @override
  String get nurseSolveFirst => 'पहले इसे ठीक करें';

  @override
  String nurseAnswersLeft(num n) {
    return '$n जवाब बाकी';
  }

  @override
  String get nurseStopTeam => 'टीम, रुकें';

  @override
  String get nurseCloseStop => 'आगे बढ़ें';

  @override
  String nurseStopClosed(Object stop) {
    return '$stop: पूरा';
  }

  @override
  String get nurseHandover => 'ज़िम्मेदारी सौंपना';

  @override
  String nurseHandoverSay(Object watch, Object changed, Object same) {
    return '$watch पर नज़र, $changed बदले, $same वैसे ही';
  }

  @override
  String get nurseWatch => 'पास से देखें';

  @override
  String get nurseNothingNew => 'कुछ नया नहीं';

  @override
  String nurseReadNext(Object name) {
    return 'अगला: $name';
  }

  @override
  String get nurseAllRead => 'सब पढ़ लिया';

  @override
  String nurseCalledAt(Object time) {
    return 'डॉक्टर को $time बजे बुलाया';
  }

  @override
  String nurseTheatreAt(Object time) {
    return 'ऑपरेशन $time पर';
  }

  @override
  String nurseMissed(Object names) {
    return 'नहीं दी: $names';
  }

  @override
  String nurseNewOrders(Object names) {
    return 'नया: $names';
  }

  @override
  String nurseStopped(Object names) {
    return 'बंद: $names';
  }

  @override
  String get nurseNote => 'नोट';

  @override
  String get nurseAddNote => 'नोट जोड़ें';

  @override
  String get nurseLeftForYou => 'आपके लिए बाकी';

  @override
  String get nurseHandedOver => 'सौंप दिया';

  @override
  String get nurseMeasureMore => 'और मापें';

  @override
  String nurseBmi(Object value) {
    return 'BMI $value';
  }

  @override
  String nurseSteadyAt(Object time) {
    return 'वाइटल ठीक, $time';
  }

  @override
  String get nurseNeverMeasured => 'अभी मापा नहीं गया';

  @override
  String get nurseMeasuredBefore => 'आज से पहले मापा गया';

  @override
  String nurseMeasuredAt(Object when) {
    return 'मापा गया: $when';
  }

  @override
  String get nurseNeedsYou => 'अभी आपकी ज़रूरत है';

  @override
  String nurseIsComing(Object name) {
    return '$name आ रहे हैं';
  }

  @override
  String nurseSaidComing(Object time) {
    return 'आ रहे हैं, $time पर कहा';
  }

  @override
  String get nurseIn10 => '10 मिनट में';

  @override
  String get nurseWithPain => 'सिरदर्द या सीने में दर्द';

  @override
  String nurseToken(Object id) {
    return 'टोकन $id, क्लिनिक';
  }

  @override
  String get nurseNothingHigh => 'कोई ख़तरनाक माप नहीं है';

  @override
  String nurseTell(Object doctor) {
    return '$doctor को बताएँ';
  }

  @override
  String get nurseMeasureAgain => 'फिर से मापें';

  @override
  String get nurseTellNow => 'डॉक्टर को अभी बताएँ';

  @override
  String nurseSitsDown(Object name) {
    return '$name को बिठाएँ और साथ रहें।';
  }

  @override
  String get nurseAskPain => 'सिरदर्द या सीने में दर्द?';

  @override
  String nurseIsTold(Object name) {
    return '$name को बताया गया';
  }

  @override
  String nurseGoesNext(Object name, Object room) {
    return 'अगली बारी $name की, कमरा $room।';
  }

  @override
  String get nurseDoctorTold => 'डॉक्टर को बताया';

  @override
  String get nurseNoJobs => 'अभी कुछ करने को नहीं';

  @override
  String nurseJobsSay(Object done, Object all) {
    return '$all में से $done पूरे';
  }

  @override
  String nurseJobsLeft(num n) {
    return '$n काम बाकी';
  }

  @override
  String nurseAskedBy(Object doctor) {
    return '$doctor ने कहा';
  }

  @override
  String nurseJobGiven(Object name) {
    return 'दे दिया। $name 15 मिनट रुकें।';
  }

  @override
  String nurseJobDone(Object what) {
    return '$what: पूरा';
  }

  @override
  String get nurseNameAsked => 'नाम और उम्र पूछी';

  @override
  String get nurseAllergyAsked => 'एलर्जी पूछी, इससे कोई नहीं';

  @override
  String nurseBatch(Object batch) {
    return 'बैच $batch';
  }

  @override
  String nurseAgrees(Object name) {
    return '$name सहमत हैं';
  }

  @override
  String nurseWaits15(Object name) {
    return 'इसके बाद $name 15 मिनट रुकें';
  }

  @override
  String get nurseWhere => 'कहाँ?';

  @override
  String nursePlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'left': 'बाईं बाँह',
      'right': 'दाईं बाँह',
      'hip': 'कूल्हा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get nurseWhyHold => 'क्यों रोकें?';

  @override
  String get nurseWhyRefused => 'उन्होंने मना क्यों किया?';

  @override
  String get nurseOrders => 'आदेश';

  @override
  String get nurseByPhone => 'फ़ोन पर';

  @override
  String get nurseNoOrders => 'कोई आदेश नहीं';

  @override
  String nurseFrom(Object place) {
    return 'यहाँ से: $place';
  }

  @override
  String get nurseTakeIn => 'बेड पर लें';

  @override
  String get nurseTakeInVitals => 'बेड पर लें, फिर वाइटल्स';

  @override
  String nurseTakenIn(Object name) {
    return '$name अब बेड पर हैं';
  }

  @override
  String get nurseFirstCheck => 'पहली जाँच';

  @override
  String get nurseAskFirst => 'पहले यह पूछें';

  @override
  String get nursePain => 'दर्द';

  @override
  String nursePainOf(Object n) {
    return '10 में से $n';
  }

  @override
  String get nurseFalls => 'गिरने का ख़तरा?';

  @override
  String get nurseMayFall => 'उठते समय पास रहें।';

  @override
  String get nurseSore => 'त्वचा पर घाव';

  @override
  String get nurseSoreWhere => 'घाव कहाँ है?';

  @override
  String get nurseThings => 'साथ लाए सामान';

  @override
  String get nurseBedMore => 'और';

  @override
  String get nurseMoveTo => 'किस बेड पर?';

  @override
  String nurseMoved(Object no) {
    return 'अब बेड $no पर';
  }

  @override
  String get nurseOtherBed => 'दूसरे बेड पर';

  @override
  String get nurseNoFreeBed => 'कोई बेड ख़ाली नहीं';

  @override
  String get nurseHasLeft => 'चले गए';

  @override
  String get nurseNotSentHome => 'डॉक्टर ने अभी घर नहीं भेजा';

  @override
  String nurseStillOpen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n चीज़ें बाक़ी हैं', one: '1 चीज़ बाक़ी है');
    return '$_temp0';
  }

  @override
  String nurseLeftAsk(Object name) {
    return 'क्या $name चले गए?';
  }

  @override
  String nurseLeftDone(Object no) {
    return 'बेड $no की सफ़ाई हो रही है';
  }

  @override
  String nurseLastGiven(Object time) {
    return 'आख़िरी बार $time पर दी';
  }

  @override
  String nurseAgainFrom(Object time) {
    return 'फिर $time से';
  }

  @override
  String get nurseDayFull => 'एक दिन की पूरी मात्रा दी जा चुकी';

  @override
  String get nurseNotYetToday => 'आज अभी नहीं दी';

  @override
  String get nurseWhenNeeded => 'सिर्फ़ ज़रूरत पर';

  @override
  String nurseGiveTo(Object name) {
    return '$name को सौंपें';
  }

  @override
  String nurseWaitsFor(Object name) {
    return '$name का इंतज़ार';
  }

  @override
  String get nurseYoursStill => 'तब तक बेड आपके हैं।';

  @override
  String nurseReadsIt(Object name) {
    return '$name यहाँ पढ़ें';
  }

  @override
  String nurseTookAt(Object name, Object n, Object time) {
    return '$name ने $time पर $n बेड लिए।';
  }

  @override
  String nurseTakeOver(Object name) {
    return '$name: ज़िम्मा लें';
  }

  @override
  String get nurseITake => 'ये बेड अब मेरे हैं';

  @override
  String nurseReadLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n बेड', one: '1 बेड');
    return '$_temp0 पढ़ने बाक़ी';
  }

  @override
  String get ownerClinic => 'क्लिनिक';

  @override
  String get ownerSettings => 'क्लिनिक सेटिंग';

  @override
  String get ownerTaken => 'आज मिले';

  @override
  String get ownerSeen => 'देखे गए';

  @override
  String get ownerWaiting => 'इंतज़ार में';

  @override
  String get ownerMissed => 'नहीं आए';

  @override
  String ownerNeedYou(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n कामों को आपकी हाँ चाहिए',
      one: '1 काम को आपकी हाँ चाहिए',
    );
    return '$_temp0';
  }

  @override
  String ownerAsk(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'refund': 'रिफ़ंड',
      'discount': 'छूट',
      'access': 'EMD देखना चाहता है',
      'stock': 'स्टॉक सुधार',
      'copy': 'रिकॉर्ड की कॉपी',
      'price': 'नई क़ीमत',
      'order': 'स्टोर का ऑर्डर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerDue => 'अभी बाकी';

  @override
  String get ownerWeek => 'इस हफ़्ते';

  @override
  String ownerWeekSay(Object days) {
    return 'पिछले 7 दिन की आय, हज़ार रुपये में: $days';
  }

  @override
  String get ownerThousands => 'हज़ार रुपये रोज़';

  @override
  String get ownerWait => 'अभी इंतज़ार';

  @override
  String ownerSeenBy(Object n) {
    return '$n देखे गए';
  }

  @override
  String get ownerMin => 'मिनट';

  @override
  String get ownerYesOrNo => 'हाँ या नहीं';

  @override
  String get ownerNothing => 'आपके लिए कुछ नहीं रुका';

  @override
  String get ownerNothingWhat => 'रिफ़ंड और अनुमति के अनुरोध यहाँ दिखते हैं।';

  @override
  String get ownerThen => 'फिर';

  @override
  String ownerAllowed(Object name) {
    return '$name आगे बढ़ सकते हैं';
  }

  @override
  String ownerRefused(Object name) {
    return '$name को मना किया गया';
  }

  @override
  String get ownerAccessWhat => 'मरीज़ को यह दिखता है';

  @override
  String get ownerPeople => 'लोग';

  @override
  String get ownerPeopleWord => 'लोग';

  @override
  String get ownerHereNow => 'अभी यहाँ';

  @override
  String get ownerInvite => 'किसी को बुलाएँ';

  @override
  String get ownerRights => 'हर काम के अधिकार';

  @override
  String get ownerName => 'नाम';

  @override
  String get ownerJob => 'काम';

  @override
  String get ownerNow => 'अभी';

  @override
  String get ownerSignIn => 'साइन इन';

  @override
  String get ownerPasskey => 'पासकी चालू';

  @override
  String get ownerNoPasskey => 'पासकी नहीं';

  @override
  String get ownerInvited => 'बुलाया गया, अभी नहीं जुड़े';

  @override
  String get ownerHere => 'यहाँ';

  @override
  String get ownerAway => 'यहाँ नहीं';

  @override
  String ownerUntil(Object time) {
    return '$time तक';
  }

  @override
  String get ownerSendInvite => 'निमंत्रण भेजें';

  @override
  String get ownerDoctorCheck => 'हस्ताक्षर से पहले EMD पंजीकरण जाँचता है।';

  @override
  String ownerRemoveSure(Object name) {
    return '$name को हटाएँ?';
  }

  @override
  String get ownerSignedOutNow => 'तुरंत साइन आउट';

  @override
  String get ownerWorkStays => 'उनका काम रहेगा';

  @override
  String get ownerRemove => 'हटाएँ';

  @override
  String ownerRemoved(Object name) {
    return '$name की पहुँच बंद हुई';
  }

  @override
  String get ownerInvitedWhat => 'वे अभी नहीं जुड़े।';

  @override
  String get ownerNoPasskeyWhat => 'ईमेल के कोड से साइन इन';

  @override
  String get ownerRegistered => 'पंजीकरण जाँचा गया';

  @override
  String get ownerRegisteredWhat => 'EMD ने जाँचा, हस्ताक्षर कर सकते हैं';

  @override
  String get ownerDevice => 'फ़ोन';

  @override
  String get ownerDeviceSeen => 'आज इस्तेमाल हुआ';

  @override
  String get ownerSignOutThere => 'साइन आउट';

  @override
  String get ownerSignedOutThere => 'वह फ़ोन साइन आउट हुआ';

  @override
  String get ownerEnds => 'आख़िरी दिन';

  @override
  String get ownerNotHere => 'यह व्यक्ति अब यहाँ नहीं';

  @override
  String get ownerCanThey => 'क्या वे कर सकते हैं';

  @override
  String ownerRight(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      'book': 'मुलाकात बुक और बदलना',
      'vitals': 'वाइटल लिखना',
      'readRx': 'पर्चे पढ़ना',
      'signRx': 'पर्चे पर हस्ताक्षर',
      'takeFee': 'फ़ीस लेना',
      'refund': 'रिफ़ंड तैयार करना',
      'dayTotal': 'दिन की आय देखना',
      'invite': 'लोगों को बुलाना',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerSaveChanges(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n बदलाव', one: '1 बदलाव');
    return '$_temp0 सेव करें';
  }

  @override
  String get ownerAlways => 'हमेशा';

  @override
  String get ownerNever => 'कभी नहीं';

  @override
  String get ownerLocked => 'हमेशा और कभी नहीं EMD ने तय किया है।';

  @override
  String get ownerHours => 'समय';

  @override
  String get ownerFees => 'फ़ीस, UPI';

  @override
  String get ownerPrices => 'क़ीमतें';

  @override
  String get ownerSite => 'वेब पेज';

  @override
  String get ownerPoster => 'पोस्टर';

  @override
  String get ownerLog => 'किसने क्या किया';

  @override
  String get ownerPlan => 'EMD योजना और डेटा';

  @override
  String get ownerImport => 'पुराने मरीज़ लाएँ';

  @override
  String get ownerCheck => 'पंजीकरण की जाँच';

  @override
  String ownerPriceFrom(Object price) {
    return 'नए बिल पर $price';
  }

  @override
  String get ownerRateCard => 'दर सूची प्रिंट करें';

  @override
  String get ownerNoPrices => 'अभी कोई क़ीमत नहीं';

  @override
  String ownerPriceGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'visits': 'मुलाकातें',
      'care': 'देखभाल',
      'tests': 'जाँचें',
      'beds': 'बेड',
      'theatre': 'ऑपरेशन',
      'packages': 'पैकेज',
      'papers': 'काग़ज़',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerPriceWas(Object price) {
    return 'पहले $price, दर सूची फिर प्रिंट करें';
  }

  @override
  String get ownerCardTitle => 'एक सूची, हर जगह';

  @override
  String get ownerPriceWhen => 'शुरू हो चुके बिल पर पुरानी क़ीमत रहेगी।';

  @override
  String get ownerSeePage => 'पेज देखें';

  @override
  String get ownerSeePageWhat => 'नमूना पेज मरीज़ के पेज में है';

  @override
  String get ownerLive => 'चालू';

  @override
  String get ownerOpened => 'खोला गया';

  @override
  String get ownerTapped => 'बुक दबाया';

  @override
  String get ownerBooked => 'बुक हुआ';

  @override
  String get ownerWordTitle => 'एक शब्द हटाना है';

  @override
  String ownerWordBad(Object word) {
    return '“$word” यहाँ मना है।';
  }

  @override
  String get ownerWordFix => 'ठीक करें';

  @override
  String get ownerOnPage => 'पेज पर';

  @override
  String get ownerAbout => 'डॉक्टर के बारे में';

  @override
  String get ownerReady => 'तैयार';

  @override
  String get ownerOneWord => 'एक शब्द ज़्यादा';

  @override
  String get ownerLanguages => 'भाषाएँ';

  @override
  String get ownerShow => 'दिखाएँ';

  @override
  String get ownerAll => 'सभी';

  @override
  String ownerLogKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'records': 'रिकॉर्ड',
      'money': 'पैसा',
      'access': 'पहुँच',
      'house': 'अस्पताल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerWhen => 'कब';

  @override
  String get ownerWho => 'कौन';

  @override
  String get ownerWhat => 'क्या';

  @override
  String ownerTrial(Object n) {
    return 'आज़माने के $n दिन बाकी';
  }

  @override
  String get ownerTrialWhat => 'आपकी हाँ से पहले कोई पैसा नहीं लगेगा।';

  @override
  String ownerDoctors(num n) {
    return '$n डॉक्टर';
  }

  @override
  String ownerBranches(num n) {
    return '$n शाखा';
  }

  @override
  String get ownerTax => 'GST, 18%';

  @override
  String get ownerAMonth => 'हर महीने';

  @override
  String get ownerPayBy => 'भुगतान का तरीक़ा';

  @override
  String get ownerPayByWhat => 'तय नहीं';

  @override
  String get ownerExport => 'अपना सारा डेटा लें';

  @override
  String get ownerLook => 'देखने लायक';

  @override
  String get ownerHouse => 'अस्पताल';

  @override
  String get ownerBeds => 'बेड';

  @override
  String ownerBedsFree(Object n) {
    return '$n ख़ाली';
  }

  @override
  String get ownerTheatre => 'थिएटर';

  @override
  String get ownerDuty => 'ड्यूटी';

  @override
  String get ownerMachines => 'मशीनें';

  @override
  String get ownerStore => 'स्टोर';

  @override
  String get ownerWaste => 'कचरा';

  @override
  String get ownerRightsShort => 'अधिकार';

  @override
  String get ownerOrders => 'ऑर्डर';

  @override
  String get ownerRequests => 'वार्ड के अनुरोध';

  @override
  String get ownerEachPayment => 'हर भुगतान';

  @override
  String get ownerWhereFrom => 'कहाँ से आया';

  @override
  String get ownerParts => 'विभाग के हिसाब से';

  @override
  String ownerPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'visits': 'ओपीडी',
      'stays': 'वार्ड',
      'pharmacy': 'फ़ार्मेसी',
      'lab': 'लैब, स्कैन',
      'insurers': 'बीमा कंपनियाँ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerClaims => 'क्लेम जिनका पैसा बाकी है';

  @override
  String get ownerLate => 'देरी';

  @override
  String get ownerTakenPage => 'मिले पैसे';

  @override
  String get ownerFile => 'फ़ाइल में सेव करें';

  @override
  String get ownerFileMade => 'फ़ाइल बन गई, Excel में खुलेगी';

  @override
  String ownerThanBefore(String by, Object sum, String long) {
    String _temp0 = intl.Intl.selectLogic(long, {
      'day': 'पिछले हफ़्ते के इसी दिन से',
      'week': 'पिछले हफ़्ते से',
      'other': 'पिछले महीने से',
    });
    String _temp1 = intl.Intl.selectLogic(by, {'less': '$sum कम', 'other': '$sum ज़्यादा'});
    return '$_temp0 $_temp1';
  }

  @override
  String get ownerNoPayments => 'कोई भुगतान नहीं';

  @override
  String ownerTimes(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n बार', one: 'एक बार');
    return '$_temp0';
  }

  @override
  String get ownerWhoTook => 'किसने लिया';

  @override
  String get ownerTookIt => 'इन्होंने लिया';

  @override
  String ownerMoreOf(Object n) {
    return '$n और';
  }

  @override
  String get ownerWentBack => 'वापस गए';

  @override
  String get ownerHowLong => 'कितना समय';

  @override
  String get ownerSpanWeek => 'हफ़्ता';

  @override
  String get ownerEarlier => 'पहले';

  @override
  String get ownerLater => 'बाद में';

  @override
  String ownerFromTo(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String get ownerNoDue => 'किसी का कुछ बाकी नहीं';

  @override
  String ownerOwing(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लोग', one: '1 व्यक्ति');
    return '$_temp0';
  }

  @override
  String ownerSinceDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन से', one: 'कल से');
    return '$_temp0';
  }

  @override
  String ownerBillNo(Object no) {
    return 'बिल $no';
  }

  @override
  String get ownerDeskCalls => 'डेस्क उन्हें कॉल करेगा';

  @override
  String get ownerRemindOld => 'डेस्क से कॉल कराएँ';

  @override
  String ownerDaysSoFar(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'अब तक $n दिन', one: 'अब तक 1 दिन');
    return '$_temp0';
  }

  @override
  String get ownerAccountant => 'अकाउंटेंट के लिए फ़ाइल';

  @override
  String get ownerLeft => 'अब तक बचा';

  @override
  String get ownerShort => 'अब तक कम';

  @override
  String get ownerCameIn => 'आए';

  @override
  String get ownerWentOut => 'गए';

  @override
  String get ownerCameInFrom => 'कहाँ से आए';

  @override
  String get ownerWentOutFor => 'कहाँ गए';

  @override
  String get ownerShares => 'आने वाले डॉक्टरों का हिस्सा';

  @override
  String ownerShareOf(Object name) {
    return '$name का हिस्सा';
  }

  @override
  String ownerShareLine(Object percent, Object n) {
    return '$n मुलाकातों का $percent%';
  }

  @override
  String get ownerDecided => 'फ़ैसले';

  @override
  String get ownerNoDecided => 'अभी कोई फ़ैसला नहीं';

  @override
  String get ownerYes => 'हाँ';

  @override
  String get ownerNo => 'नहीं';

  @override
  String ownerAskedIt(Object name) {
    return '$name ने पूछा';
  }

  @override
  String get ownerYouYes => 'आपने हाँ कहा';

  @override
  String get ownerYouNo => 'आपने मना किया';

  @override
  String ownerDid(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'refund': 'पैसे वापस गए',
      'discount': 'बिल कम हुआ',
      'access': 'EMD 30 मिनट देख सका',
      'stock': 'स्टॉक ठीक किया गया',
      'copy': 'कॉपी मरीज़ को भेजी गई',
      'price': 'नई क़ीमत लागू है',
      'order': 'ऑर्डर भेजा गया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerDaysOff => 'छुट्टी';

  @override
  String ownerLeaveYes(Object name) {
    return '$name को छुट्टी मिली';
  }

  @override
  String get ownerFirstDay => 'पहला दिन';

  @override
  String get ownerLastDay => 'आख़िरी दिन';

  @override
  String get ownerTakesOver => 'शिफ़्ट लेंगे';

  @override
  String get ownerPerson => 'स्टाफ़ में से एक';

  @override
  String get ownerPhone => 'फ़ोन';

  @override
  String ownerCalls(Object name) {
    return '$name को कॉल';
  }

  @override
  String ownerHereSince(Object time) {
    return '$time से यहाँ';
  }

  @override
  String ownerWeekHere(num here, num away) {
    String _temp0 = intl.Intl.pluralLogic(
      away,
      locale: localeName,
      other: '$away दिन नहीं आए',
      zero: 'कोई दिन नहीं छूटा',
    );
    return 'इस हफ़्ते $here दिन यहाँ, $_temp0';
  }

  @override
  String get ownerWhichDays => 'कौन से दिन';

  @override
  String get ownerFrom => 'कब से';

  @override
  String get ownerTo => 'कब तक';

  @override
  String get ownerHeld => 'साइन इन रुका है';

  @override
  String ownerHeldNow(Object name) {
    return '$name अभी ऐप नहीं खोल सकते';
  }

  @override
  String ownerBackIn(Object name) {
    return '$name फिर साइन इन कर सकते हैं';
  }

  @override
  String get ownerLetIn => 'अनुमति दें';

  @override
  String get ownerStopSignIn => 'साइन इन रोकें';

  @override
  String get ownerPriceAdd => 'क़ीमत जोड़ें';

  @override
  String ownerPriceSoon(Object price, Object day) {
    return '$day से $price';
  }

  @override
  String ownerAgreed(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n तय दरें', one: '1 तय दर');
    return '$_temp0';
  }

  @override
  String ownerAgreedWith(Object payer) {
    return '$payer देता है';
  }

  @override
  String ownerPriceOff(Object name) {
    return '$name को सूची से हटाएँ?';
  }

  @override
  String get ownerPriceOffWhat => 'पुराने बिल वैसे ही रहेंगे।';

  @override
  String get ownerPriceTakeOff => 'सूची से हटाएँ';

  @override
  String get ownerPriceThere => 'यह सूची में पहले से है';

  @override
  String ownerPriceNow(Object price) {
    return 'अभी $price';
  }

  @override
  String get ownerPriceOnPage => 'वेब पेज पर दिखाएँ';

  @override
  String get ownerKind => 'प्रकार';

  @override
  String get ownerEveryone => 'सब लोग';

  @override
  String get ownerAnyDay => 'कोई भी दिन';

  @override
  String get ownerWhere => 'कहाँ';

  @override
  String get ownerWatchWhy => 'आम से ज़्यादा, और ड्यूटी पर नहीं।';

  @override
  String get ownerNoPriceYet => 'अस्पताल की क़ीमत अभी तय नहीं है।';

  @override
  String get ownerPriceOpen => 'क़ीमतें अंतिम नहीं हैं।';

  @override
  String get ownerFilesComing => 'फ़ाइलें बन रही हैं';

  @override
  String get ownerFilesWhat => 'तैयार होने पर सूचना मिलेगी। 7 दिन रहती हैं।';

  @override
  String get ownerExportTitle => 'सब कुछ, खुलने वाली फ़ाइलों में';

  @override
  String ownerDataPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'patients': 'मरीज़ और मुलाकातें',
      'papers': 'पर्चे, रिपोर्ट',
      'money': 'पैसे',
      'log': 'किसने क्या किया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerDataKind(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'patients': 'FHIR और Excel',
      'papers': 'PDF',
      'money': 'Excel',
      'log': 'Excel',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerMakeFiles => 'फ़ाइलें बनाएँ';

  @override
  String get ownerPayNote => 'आज़माने में कोई पैसा नहीं लगता।';

  @override
  String get ownerHowOften => 'कितनी बार';

  @override
  String get ownerEachMonth => 'हर महीने';

  @override
  String get ownerEachYear => 'हर साल';

  @override
  String get ownerByItself => 'अपने आप जाता है';

  @override
  String get ownerToBeSet => 'तय होना है';

  @override
  String get ownerQuality => 'गुणवत्ता';

  @override
  String get ownerLicences => 'लाइसेंस';

  @override
  String ownerLookUntil(Object time) {
    return 'EMD $time तक देख सकता है';
  }

  @override
  String get ownerLookEnd => 'अभी बंद करें';

  @override
  String get ownerShareInvite => 'निमंत्रण साझा करें';

  @override
  String get ownerInviteCode => 'जुड़ने का कोड';

  @override
  String ownerInviteText(Object place, Object code) {
    return 'EMD पर $place से जुड़ें। कोड $code। https://clinic.example.com/join/$code';
  }

  @override
  String ownerSaid(String say, Object who) {
    String _temp0 = intl.Intl.selectLogic(say, {'yes': '$who ने हाँ कहा', 'other': '$who ने मना किया'});
    return '$_temp0';
  }

  @override
  String get ownerMonthWeb => 'इस महीने';

  @override
  String get ownerSiteOff => 'वेब पेज बंद है';

  @override
  String get ownerSiteOn => 'वेब पेज चालू है';

  @override
  String get papersPrescription => 'पर्चा';

  @override
  String papersSignedAt(Object when) {
    return 'हस्ताक्षर $when';
  }

  @override
  String get papersNotFound => 'यह पर्चा नहीं मिला';

  @override
  String get papersCorrect => 'सुधारें';

  @override
  String get papersDiagnosis => 'बीमारी';

  @override
  String papersSuspected(Object name) {
    return '$name, शक है';
  }

  @override
  String get papersTests => 'जाँच';

  @override
  String papersTestsIn(num n) {
    return 'जाँच, $n महीने में';
  }

  @override
  String get papersAdvice => 'सलाह';

  @override
  String get papersNext => 'अगली मुलाकात';

  @override
  String get papersVersions => 'पर्चे के रूप';

  @override
  String papersVersion(Object n) {
    return 'रूप $n';
  }

  @override
  String papersWas(Object text) {
    return 'पहले $text';
  }

  @override
  String papersRegistration(Object no) {
    return 'रजि. नं. $no';
  }

  @override
  String papersReplaces(Object n, Object when) {
    return 'रूप $n। $when वाले की जगह।';
  }

  @override
  String get papersPaper => 'काग़ज़';

  @override
  String get papersRoll => 'छोटा रोल';

  @override
  String get papersLanguage => 'भाषा';

  @override
  String get papersLetterhead => 'लेटरहेड';

  @override
  String papersSignVersionSure(Object n, Object name) {
    return '$name के लिए रूप $n पर हस्ताक्षर करें?';
  }

  @override
  String papersTakenOff(Object name) {
    return '$name, हटाई';
  }

  @override
  String papersSignVersion(Object n) {
    return 'रूप $n पर हस्ताक्षर करें';
  }

  @override
  String papersWrong(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'dose': 'खुराक',
      'medicine': 'दवा',
      'days': 'दिन',
      'missing': 'कुछ छूटा',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String papersNewVersion(Object n) {
    return 'रूप $n पर हस्ताक्षर हुए';
  }

  @override
  String get papersAllSeeIt => 'मरीज़ और फ़ार्मेसी को नया दिखता है';

  @override
  String get papersWhatWrong => 'क्या गलत था?';

  @override
  String get papersMedicines => 'दवाएँ';

  @override
  String get papersAdd => 'दवा जोड़ें';

  @override
  String papersCallToo(Object name) {
    return '$name को कॉल भी करें।';
  }

  @override
  String papersPharmacyOpened(Object when) {
    return 'फ़ार्मेसी ने खोला, $when';
  }

  @override
  String get papersOff => 'हटाई';

  @override
  String get papersNew => 'नई';

  @override
  String papersAllergic(Object allergy) {
    return '$allergy से एलर्जी';
  }

  @override
  String get papersLetters => 'पत्र';

  @override
  String papersLetter(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'बीमारी का प्रमाणपत्र',
      'fit': 'फ़िटनेस प्रमाणपत्र',
      'referral': 'रेफ़रल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get papersBefore => 'पहले लिखे गए';

  @override
  String get papersNoLetters => 'अभी कोई नहीं';

  @override
  String papersRestUntil(Object day) {
    return '$day तक आराम';
  }

  @override
  String get papersLetterSigned => 'हस्ताक्षर हुए, प्रिंटर को भेजा गया';

  @override
  String get papersRestDays => 'आराम, दिन';

  @override
  String get papersDayLess => 'एक दिन कम';

  @override
  String get papersDayMore => 'एक दिन ज़्यादा';

  @override
  String get papersFrom => 'से';

  @override
  String get papersBack => 'काम पर वापस';

  @override
  String get papersTo => 'किसके लिए';

  @override
  String papersReason(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'कारण',
      'fit': 'किसके लिए ठीक',
      'referral': 'सवाल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String papersReasonHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'इलाज चल रहा है, आराम चाहिए',
      'fit': 'काम, स्कूल या खेल',
      'referral': 'जैसे: कृपया आँखें जाँचें',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get papersSummaryGoes => 'सारांश साथ जाता है';

  @override
  String get papersIllnessNotNamed => 'बीमारी का नाम नहीं, जब तक मरीज़ न कहे';

  @override
  String get papersSignPrint => 'हस्ताक्षर करें और प्रिंट करें';

  @override
  String get papersCode => 'मरीज़ के ऐप के लिए कोड';

  @override
  String get papersRead => 'पढ़ें और हस्ताक्षर करें';

  @override
  String get papersNotSigned => 'अभी हस्ताक्षर नहीं हुए';

  @override
  String get papersThePatient => 'मरीज़';

  @override
  String papersExamined(String name, String day) {
    return 'मैंने $day को $name की जाँच की।';
  }

  @override
  String papersAdviseRest(int n, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन आराम की सलाह है, $from से $to तक।',
      one: '$from को आराम की सलाह है।',
    );
    return '$_temp0';
  }

  @override
  String papersMayReturn(String day) {
    return '$day से काम या स्कूल जाना ठीक है।';
  }

  @override
  String papersFitFor(String name) {
    return 'मेरी राय में $name आज इसके लिए ठीक हैं:';
  }

  @override
  String papersToWhom(String to) {
    return '$to के लिए';
  }

  @override
  String papersPleaseSee(String name) {
    return 'कृपया $name को देखें। मेरा सवाल:';
  }

  @override
  String get papersInDays => 'कितने दिन में';

  @override
  String get papersOneEach => 'हर लाइन में एक';

  @override
  String get papersAlso => 'इस पर यह भी';

  @override
  String get patientsTitle => 'मरीज़';

  @override
  String get patientsReports => 'रिपोर्ट';

  @override
  String patientsReportsNew(num n) {
    return '$n नई रिपोर्ट';
  }

  @override
  String get patientsNone => 'अभी कोई मरीज़ नहीं';

  @override
  String get patientsNoneWhat => 'पहली मुलाकात के बाद वे यहाँ दिखते हैं।';

  @override
  String get patientsSearch => 'नाम, फ़ोन या बीमारी';

  @override
  String get patientsShow => 'दिखाएँ';

  @override
  String get patientsAll => 'सभी';

  @override
  String patientsLateBack(Object n) {
    return 'दोबारा नहीं आए $n';
  }

  @override
  String get patientsNoMatch => 'कोई नहीं मिला';

  @override
  String patientsShouldBe(Object day) {
    return '$day को आना था';
  }

  @override
  String patientsLast(Object day) {
    return 'पिछली बार $day';
  }

  @override
  String get patientsShared => 'घर की माप';

  @override
  String get patientsTakes => 'अभी लेते हैं';

  @override
  String get patientsHappened => 'अब तक';

  @override
  String patientsLastVisits(Object n) {
    return 'पिछली $n मुलाकातें';
  }

  @override
  String get patientsRecord => 'मरीज़';

  @override
  String patientsTold(Object name) {
    return '$name को बताया गया';
  }

  @override
  String get patientsMarkedRead => 'पढ़ा हुआ माना गया';

  @override
  String get patientsNoReports => 'सभी रिपोर्ट पढ़ी गईं';

  @override
  String patientsLabCalled(Object time) {
    return 'लैब का कॉल, $time';
  }

  @override
  String get patientsRead => 'देख लिया';

  @override
  String get patientsTell => 'मरीज़ को बताएँ';

  @override
  String get patientsThen => 'फिर';

  @override
  String get patientsAllInRange => 'सब सीमा में';

  @override
  String patientsOff(Object n) {
    return '$n सीमा से बाहर';
  }

  @override
  String get patientsRound => 'वार्ड राउंड';

  @override
  String get patientsBeds => 'मरीज़';

  @override
  String get patientsSeen => 'देखे गए';

  @override
  String get patientsLeaving => 'घर जा रहे';

  @override
  String get patientsNoBeds => 'आपका कोई मरीज़ वार्ड में नहीं';

  @override
  String patientsBed(Object bed) {
    return 'बेड $bed';
  }

  @override
  String patientsDay(Object n) {
    return 'दिन $n';
  }

  @override
  String patientsWeek(Object n) {
    return 'हफ़्ता $n';
  }

  @override
  String get patientsOrders => 'निर्देश';

  @override
  String get patientsAddOrder => 'जोड़ें';

  @override
  String patientsSignOrders(num n) {
    return '$n निर्देश पर हस्ताक्षर करें';
  }

  @override
  String get patientsOrdersSigned => 'वार्ड को मिल गया';

  @override
  String get patientsHome => 'घर भेजें';

  @override
  String get patientsSeenDone => 'दर्ज है';

  @override
  String get patientsWasHere => 'आज देखा';

  @override
  String get patientsNoted => 'राउंड दर्ज हुआ';

  @override
  String patientsOpenLines(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लाइनें', one: '1 लाइन');
    return '$_temp0 आपके लिए बाकी';
  }

  @override
  String patientsLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'operation': 'ऑपरेशन',
      'stay': 'अस्पताल में',
      'medicines': 'घर पर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsNotWritten => 'लिखा नहीं';

  @override
  String get patientsTwoAnswers => '4 या 6 हफ़्ते?';

  @override
  String patientsWeeks(Object n) {
    return '$n हफ़्ते';
  }

  @override
  String get patientsFromOrder => 'निर्देश से';

  @override
  String get patientsFromNote => 'ऑपरेशन नोट से';

  @override
  String get patientsAiDraft => 'AI का मसौदा। हस्ताक्षर आपके।';

  @override
  String get patientsSignSummary => 'हस्ताक्षर करें';

  @override
  String patientsLinesLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n लाइनें', one: '1 लाइन');
    return 'पहले $_temp0 भरें';
  }

  @override
  String get patientsAfterHome => 'घर जाने के बाद';

  @override
  String get patientsAfter3 => 'दर्द और बुखार पूछेंगे';

  @override
  String get patientsAfter14 => 'मुलाकात, 10:30 AM';

  @override
  String get patientsAfter42 => 'एक्स-रे';

  @override
  String patientsBarSay(Object seen, Object all) {
    return '$all में से $seen देखे गए';
  }

  @override
  String get patientsAsk => 'पूछें';

  @override
  String get patientsWrite => 'लिखें';

  @override
  String get patientsLetter => 'पत्र';

  @override
  String get patientsGrowth => 'बढ़त';

  @override
  String get patientsStart => 'मुलाकात शुरू करें';

  @override
  String patientsQueue(Object name) {
    return '$name को कतार में रखें';
  }

  @override
  String patientsInQueue(Object time) {
    return 'कतार में, $time';
  }

  @override
  String get patientsAdd => 'मरीज़ जोड़ें';

  @override
  String get patientsNew => 'नए';

  @override
  String get patientsActNow => 'अभी कुछ करें';

  @override
  String get patientsChild => 'बच्चा';

  @override
  String patientsAnswersFor(Object relation, Object name) {
    return '$name की ओर से, $relation';
  }

  @override
  String patientsCall(Object name) {
    return '$name को कॉल करें';
  }

  @override
  String get patientsWeighedToday => 'आज वज़न लिया';

  @override
  String get patientsNotWeighed => 'आज वज़न नहीं लिया';

  @override
  String get patientsDoseNeeds => 'खुराक वज़न से तय होती है';

  @override
  String get patientsGrew => 'वज़न, साल दर साल';

  @override
  String patientsGrewSay(Object n) {
    return '$n साल का वज़न';
  }

  @override
  String get patientsClinician => 'ये सीमाएँ नमूना हैं। डॉक्टर को पुष्टि करनी है।';

  @override
  String patientsVaccines(num n) {
    return 'टीके, $n लगे';
  }

  @override
  String patientsGivenOn(Object day) {
    return '$day को लगा';
  }

  @override
  String get patientsDue => 'बाकी';

  @override
  String get patientsVaccine => 'टीका लगाएँ';

  @override
  String get patientsNoVaccine => 'यह टीका लग चुका है';

  @override
  String patientsNotDue(Object when) {
    return 'अभी समय नहीं: $when';
  }

  @override
  String get patientsBatch => 'बैच नंबर';

  @override
  String get patientsBatchNeeded => 'बैच नंबर लिखें';

  @override
  String get patientsWhere => 'कहाँ';

  @override
  String patientsArm(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'left': 'बायाँ हाथ',
      'right': 'दायाँ हाथ',
      'thigh': 'जाँघ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsWell => 'आज ठीक है, बुखार नहीं';

  @override
  String patientsParentYes(Object name) {
    return '$name की हाँ है';
  }

  @override
  String get patientsGiven => 'लगा दिया';

  @override
  String patientsOnCard(Object vaccine) {
    return '$vaccine कार्ड पर है';
  }

  @override
  String get patientsNow => 'अभी';

  @override
  String get patientsNothingNow => 'यहाँ कुछ बाकी नहीं';

  @override
  String get patientsAllValues => 'सभी नतीजे';

  @override
  String get patientsAmbulance => 'एम्बुलेंस';

  @override
  String get patientsWriteDone => 'लिखें कि क्या किया';

  @override
  String get patientsStays => 'जब तक आप नहीं लिखते, यह आज पर रहेगा';

  @override
  String patientsDid(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'sent': 'इमरजेंसी भेजा',
      'again': 'आज नई जाँच',
      'stopped': 'दवा रोकी',
      'talked': 'मरीज़ से बात हुई',
      'nobody': 'किसी ने नहीं उठाया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsClosed => 'दर्ज हुआ';

  @override
  String get patientsWhatDone => 'क्या किया';

  @override
  String get patientsWhichStopped => 'कौन सी दवा रुकेगी?';

  @override
  String get patientsOneLine => 'एक लाइन';

  @override
  String patientsWhatTold(Object name) {
    return 'आपने $name को क्या बताया';
  }

  @override
  String get patientsCloseAlert => 'बंद करें';

  @override
  String get patientsNoOrders => 'अभी कोई आदेश नहीं';

  @override
  String get patientsRoundNote => 'आज के लिए एक पंक्ति';

  @override
  String get patientsNothingNew => 'कुछ नया नहीं';

  @override
  String get patientsWhyHold => 'क्यों रोकें?';

  @override
  String get patientsWhyStop => 'क्यों बंद करें?';

  @override
  String get patientsHold => 'अभी रोकें';

  @override
  String get patientsStop => 'बंद करें';

  @override
  String get patientsGoOn => 'जारी रखें';

  @override
  String get patientsNewDose => 'मात्रा बदलें';

  @override
  String patientsDoseNow(Object dose) {
    return 'अब $dose';
  }

  @override
  String patientsOrderWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pressure': 'BP या नब्ज़ बहुत कम',
      'better': 'अब ज़रूरत नहीं',
      'reaction': 'बुरा असर हुआ',
      'theatre': 'ऑपरेशन से पहले',
      'instead': 'इसकी जगह दूसरी दवा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsNext => 'आगे क्या';

  @override
  String get patientsOtherWard => 'दूसरे वार्ड में';

  @override
  String get patientsSecond => 'दूसरे डॉक्टर से पूछें';

  @override
  String get patientsOtherHospital => 'दूसरे अस्पताल में';

  @override
  String get patientsAgainst => 'सलाह के ख़िलाफ़ जाना';

  @override
  String get patientsDied => 'मृत्यु हो गई';

  @override
  String get patientsQuestion => 'आपका सवाल';

  @override
  String patientsAskedDoctor(Object name) {
    return '$name को आपका सवाल मिल गया';
  }

  @override
  String patientsAskedNote(Object name, Object question) {
    return '$name से पूछा: $question';
  }

  @override
  String patientsPaper(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'घर जाना',
      'refer': 'दूसरे अस्पताल में',
      'against': 'सलाह के ख़िलाफ़',
      'died': 'मृत्यु के बाद',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsPaperSigned(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'हस्ताक्षर हो गए, जा सकते हैं',
      'refer': 'हस्ताक्षर हो गए, जा सकते हैं',
      'other': 'हस्ताक्षर हो गए',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveNews(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'घर जा रहे हैं',
      'refer': 'दूसरे अस्पताल जा रहे हैं',
      'against': 'सलाह के ख़िलाफ़ जा रहे हैं',
      'died': 'मृत्यु हो गई',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'stitches': 'टाँके निकालना',
      'frame': 'वॉकर',
      'found': 'क्या था',
      'advice': 'घर पर क्या करें',
      'again': 'वापस कब',
      'where': 'कौन सा अस्पताल',
      'whyThere': 'वहाँ क्यों',
      'travel': 'कैसे जाएँगे',
      'risk': 'जो ख़तरे आपने समझाए',
      'signer': 'किसने हस्ताक्षर किए',
      'hour': 'मृत्यु का समय',
      'cause': 'कारण',
      'family': 'किसे बताया गया',
      'police': 'पुलिस केस',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'found': 'जैसे छाती का संक्रमण, इलाज हुआ',
      'advice': 'आराम, और कब फ़ोन करें',
      'where': 'नाम और शहर',
      'whyThere': 'जैसे दिल का ऑपरेशन चाहिए',
      'risk': 'आपके अपने शब्दों में',
      'cause': 'जैसा प्रमाणपत्र पर है',
      'family': 'नाम और रिश्ता',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveAnswer(String a) {
    String _temp0 = intl.Intl.selectLogic(a, {
      'patient': 'मरीज़ ने',
      'family': 'परिवार ने',
      'refused': 'हस्ताक्षर से मना किया',
      'ambulance': 'एम्बुलेंस',
      'own': 'अपनी गाड़ी',
      'yes': 'हाँ',
      'no': 'नहीं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsWardChart => 'वार्ड चार्ट';

  @override
  String patientsRunning(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ', one: '1 दवा', zero: 'कोई दवा नहीं');
    return '$_temp0';
  }

  @override
  String get patientsOperations => 'ऑपरेशन';

  @override
  String get patientsNoOperations => 'आज कोई ऑपरेशन नहीं';

  @override
  String patientsOperationState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'consent': 'मरीज़ के हस्ताक्षर बाक़ी',
      'ready': 'मरीज़ ने हस्ताक्षर किए',
      'now': 'ऑपरेशन थिएटर में',
      'note': 'आपका नोट बाक़ी है',
      'done': 'नोट लिखा गया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsAgreed => 'लिख लिया। वार्ड को दिखेगा।';

  @override
  String get patientsHasAgreed => 'मरीज़ ने हस्ताक्षर किए हैं';

  @override
  String get patientsHasSigned => 'मरीज़ ने हस्ताक्षर किए';

  @override
  String get patientsTalk => 'आपने बात की';

  @override
  String patientsTalkedOf(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'what': 'क्या किया जाएगा',
      'risks': 'ख़तरे',
      'instead': 'और क्या हो सकता है',
      'questions': 'उनके सवाल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsNoteLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'did': 'क्या किया गया',
      'found': 'क्या मिला',
      'blood': 'कितना ख़ून गया',
      'plan': 'इसके बाद',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsNoteHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'did': 'जैसे अपेंडिक्स निकाला, छोटे छेद से',
      'found': 'जैसे सूजा हुआ, फटा नहीं',
      'blood': 'जैसे 50 ml',
      'plan': 'जैसे 6 घंटे बाद पानी',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsSignNote => 'नोट पर हस्ताक्षर करें';

  @override
  String get patientsNoteSigned => 'नोट पर हस्ताक्षर हो गए';

  @override
  String patientsNoteSignedAt(Object when) {
    return 'हस्ताक्षर: $when';
  }

  @override
  String get patientsMetByPerson => 'परिवार से कोई ख़ुद मिलेगा।';

  @override
  String patientsVisitFor(Object what) {
    return 'मुलाकात, $what';
  }

  @override
  String get patientsVisitPlain => 'मुलाकात';

  @override
  String patientsSeenBy(Object who, Object when) {
    return '$who ने देखा, $when';
  }

  @override
  String get patientsWasTold => 'मरीज़ को बताया गया';

  @override
  String patientsFromDay(Object day) {
    return '$day से';
  }

  @override
  String patientsNewReport(Object name) {
    return '$name, अभी नहीं देखी';
  }

  @override
  String patientsInstead(Object dose) {
    return '$dose की जगह';
  }

  @override
  String get patientsSignAll => 'हस्ताक्षर करें';

  @override
  String get patientsOffRound => 'राउंड से हटे';

  @override
  String get patientsNotOnRound => 'आपके राउंड पर नहीं';

  @override
  String patientsSignedBy(Object name, Object when) {
    return '$name ने हस्ताक्षर किए, $when';
  }

  @override
  String patientsSignFor(Object name) {
    return '$name के लिए हस्ताक्षर करें?';
  }

  @override
  String patientsEnds(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'died': 'सारे निर्देश अभी ख़त्म',
      'other': 'बेड छोड़ने पर निर्देश ख़त्म होंगे',
    });
    return '$_temp0';
  }

  @override
  String get patientsComesOff => 'आपके राउंड से हटेगा';

  @override
  String get pharmacyCounter => 'काउंटर';

  @override
  String get pharmacyWards => 'वार्ड से';

  @override
  String pharmacyWardsAsk(num n) {
    return '$n वार्ड इंतज़ार में';
  }

  @override
  String get pharmacyScanRx => 'पर्चा स्कैन करें';

  @override
  String get pharmacyNobody => 'कोई इंतज़ार में नहीं';

  @override
  String pharmacyLines(num n) {
    return '$n दवाएँ';
  }

  @override
  String pharmacyMin(Object n) {
    return '$n मिनट';
  }

  @override
  String get pharmacyGive => 'दवाएँ दें';

  @override
  String pharmacyLineAct(String act) {
    String _temp0 = intl.Intl.selectLogic(act, {
      'part': 'कुछ हिस्सा दें',
      'home': 'घर पर है',
      'swap': 'दूसरा ब्रांड',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String pharmacyLineActWhat(String act) {
    String _temp0 = intl.Intl.selectLogic(act, {
      'part': 'बाकी खुला रहेगा',
      'home': 'बिल में नहीं',
      'swap': 'पहले डॉक्टर की हाँ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyAskedDoctor => 'डॉक्टर को सवाल मिल गया';

  @override
  String get pharmacyPartNoted => 'बाकी खुला रहेगा';

  @override
  String get pharmacyGiven => 'दे दिया';

  @override
  String pharmacySignedBy(Object doctor) {
    return 'हस्ताक्षर, $doctor';
  }

  @override
  String get pharmacyAtHome => 'घर पर पहले से है';

  @override
  String pharmacyOf(Object n, Object need) {
    return '$need में से $n';
  }

  @override
  String get pharmacyScan => 'स्कैन';

  @override
  String get pharmacyToPay => 'देना है';

  @override
  String get pharmacyRegisterH1 => 'H1 रजिस्टर';

  @override
  String get pharmacyWritesItself => 'अपने आप';

  @override
  String get pharmacyClashes => 'आपस में असर: जाँचा नहीं';

  @override
  String get pharmacyExplained => 'कैसे लें, समझाया';

  @override
  String get pharmacyLabels => 'लेबल लगे हैं';

  @override
  String get pharmacyGiveNow => 'दे दें';

  @override
  String pharmacyGivenTo(Object name) {
    return '$name को दवाएँ मिलीं';
  }

  @override
  String get pharmacyHandOver => 'दे दें';

  @override
  String pharmacyLeft(Object n) {
    return '$n दवा स्कैन बाकी';
  }

  @override
  String get pharmacyRefills => 'रिफ़िल';

  @override
  String get pharmacyNoRefills => 'कोई अनुरोध नहीं';

  @override
  String pharmacyPackedTold(Object name) {
    return '$name ले जा सकते हैं';
  }

  @override
  String pharmacyRefillSay(Object given, Object asks, Object allowed) {
    return '$given दी गईं, $asks माँगीं, $allowed की अनुमति';
  }

  @override
  String get pharmacyGivenWord => 'दी गईं';

  @override
  String get pharmacyAsks => 'अभी माँगीं';

  @override
  String get pharmacyAllowed => 'अनुमति';

  @override
  String pharmacyFits(Object day) {
    return '$day तक अनुमति';
  }

  @override
  String get pharmacyUsedUp => 'पर्चा पूरा हो चुका';

  @override
  String pharmacyRefillState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'packed': 'पैक, काउंटर पर',
      'toDoctor': 'डॉक्टर का इंतज़ार',
      'given': 'दे दिया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyPacked => 'पैक हो गया';

  @override
  String get pharmacyAskDoctor => 'डॉक्टर से पूछें';

  @override
  String get pharmacyThen => 'फिर';

  @override
  String get pharmacyStock => 'स्टॉक';

  @override
  String get pharmacyCount => 'शेल्फ़ गिनें';

  @override
  String get pharmacyNoStock => 'अभी स्टॉक में कुछ नहीं';

  @override
  String get pharmacyShow => 'दिखाएँ';

  @override
  String pharmacyLow(Object n) {
    return 'कम $n';
  }

  @override
  String pharmacyEnding(Object n) {
    return 'एक्सपायरी $n';
  }

  @override
  String get pharmacyAll => 'सभी';

  @override
  String get pharmacyAllGood => 'यहाँ कुछ नहीं करना';

  @override
  String pharmacyOrder(num n) {
    return '$n दवा मँगाएँ';
  }

  @override
  String pharmacyOrdered(num n) {
    return '$n ऑर्डर सूची में';
  }

  @override
  String pharmacyOnItsWay(Object n) {
    return '$n रास्ते में';
  }

  @override
  String pharmacyEnds(Object when) {
    return '$when तक';
  }

  @override
  String get pharmacyOut => 'ख़त्म';

  @override
  String pharmacyHave(Object n) {
    return '$n बचीं';
  }

  @override
  String get pharmacyDays => 'दिन';

  @override
  String get pharmacyMedicine => 'दवा';

  @override
  String pharmacyHoldSure(Object batch) {
    return '$batch शेल्फ़ से हटाएँ?';
  }

  @override
  String get pharmacyHoldWhat => 'इसका बिल नहीं बनेगा।';

  @override
  String get pharmacyHold => 'हटाएँ';

  @override
  String pharmacyIsHeld(Object batch) {
    return '$batch शेल्फ़ से हटा';
  }

  @override
  String pharmacyShelf(Object name) {
    return 'शेल्फ़ $name';
  }

  @override
  String get pharmacyOnShelf => 'शेल्फ़ पर';

  @override
  String get pharmacyADay => 'रोज़';

  @override
  String get pharmacyHeldBack => 'शेल्फ़ से हटा';

  @override
  String get pharmacyOrderMonth => 'एक महीने का मँगाएँ';

  @override
  String get pharmacyWhyGap => 'अंतर क्यों?';

  @override
  String pharmacyGapReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'broken': 'टूटी पत्ती',
      'unbilled': 'दी, बिल नहीं बना',
      'unknown': 'पता नहीं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyCounted => 'शेल्फ़ गिन लिया';

  @override
  String pharmacyCountSay(Object n, Object all) {
    return '$all में से $n गिने';
  }

  @override
  String pharmacyBatchOn(Object batch, Object shelf) {
    return 'बैच $batch, शेल्फ़ $shelf';
  }

  @override
  String get pharmacyHowMany => 'कितनी हैं?';

  @override
  String get pharmacyInBook => 'किताब में';

  @override
  String get pharmacyGap => 'अंतर';

  @override
  String get pharmacyChoose => 'चुनें';

  @override
  String get pharmacyRegister => 'H1 रजिस्टर';

  @override
  String get pharmacyNoRegister => 'अभी कोई लाइन नहीं';

  @override
  String get pharmacyNoGaps => 'कोई कमी नहीं';

  @override
  String pharmacyGaps(num n) {
    return '$n लाइन अधूरी';
  }

  @override
  String get pharmacyNo => 'नं.';

  @override
  String get pharmacyDay => 'दिन';

  @override
  String get pharmacyPatient => 'मरीज़';

  @override
  String get pharmacyDoctor => 'डॉक्टर';

  @override
  String get pharmacyState => 'हाल';

  @override
  String get pharmacyWhole => 'पूरी';

  @override
  String get pharmacyNoAddress => 'पता नहीं';

  @override
  String pharmacySentTo(Object ward) {
    return '$ward के लिए भेजा';
  }

  @override
  String get pharmacyNoWards => 'कोई वार्ड इंतज़ार में नहीं';

  @override
  String get pharmacyUrgent => 'ज़रूरी';

  @override
  String get pharmacySend => 'भेजें';

  @override
  String get pharmacySale => 'बिना पर्चे बेचें';

  @override
  String get pharmacySaleHint => 'खोजें';

  @override
  String get pharmacyNeedsRx => 'इसके लिए पर्चा चाहिए';

  @override
  String get pharmacyNeedsRxWhat => 'यहाँ नहीं बेचा जा सकता।';

  @override
  String pharmacyEach(Object sum) {
    return '$sum प्रति';
  }

  @override
  String get pharmacyFewer => 'एक कम';

  @override
  String get pharmacyMore => 'एक और';

  @override
  String get pharmacyOnlySimple => 'केवल वही जो बिना पर्चे बिक सकता है।';

  @override
  String get pharmacyWalkIn => 'काउंटर बिक्री';

  @override
  String get pharmacySold => 'बिक गया, शेल्फ़ अपडेट हुआ';

  @override
  String pharmacyTake(Object sum) {
    return '$sum लें';
  }

  @override
  String get pharmacyPaper => 'काग़ज़ का पर्चा';

  @override
  String get pharmacyRegNo => 'डॉक्टर का पंजीकरण नंबर';

  @override
  String get pharmacyRegNoNeeded => 'यह पर्चे पर लिखा होता है';

  @override
  String get pharmacyOnPaper => 'पर्चे पर';

  @override
  String get pharmacyAddMedicine => 'दवा जोड़ें';

  @override
  String get pharmacySigned => 'हस्ताक्षर और तारीख़ है';

  @override
  String get pharmacySignedWhat => 'मैंने असली पर्चा देखा।';

  @override
  String get pharmacyPaperHint => 'पर्चे पर लिखा नाम';

  @override
  String get pharmacyNotHere => 'हमारे शेल्फ़ पर नहीं';

  @override
  String get pharmacyTimes => 'कैसे लेनी है';

  @override
  String get pharmacyTimesWhat => 'जैसा डॉक्टर ने लिखा';

  @override
  String get pharmacyHowManyWord => 'कितनी';

  @override
  String get pharmacyScanFirst => 'जो अभी दे रहे हैं, स्कैन करें';

  @override
  String pharmacyFrom(Object batch) {
    return '$batch';
  }

  @override
  String get pharmacyReturn => 'कुछ वापस लें';

  @override
  String get pharmacyReturnHint => 'नाम या बिल का नंबर';

  @override
  String get pharmacyNoSale => '7 दिन में ऐसी बिक्री नहीं';

  @override
  String get pharmacySealed => 'सील बंद, और फ़्रिज की नहीं';

  @override
  String get pharmacySealedWhat => 'यह फिर शेल्फ़ पर नहीं जाती।';

  @override
  String get pharmacyAddedLater => 'बाद में जोड़ा';

  @override
  String pharmacyLineWhole(Object no) {
    return 'लाइन $no पूरी है';
  }

  @override
  String pharmacyH1Kind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'antibiotic': 'एंटीबायोटिक',
      'controlled': 'नियंत्रित दवाएँ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyAskAllergy => 'एलर्जी के बारे में पूछें';

  @override
  String get pharmacyShelfEmpty => 'शेल्फ़ पर और नहीं';

  @override
  String pharmacyBill(Object no) {
    return 'बिल $no';
  }

  @override
  String get pharmacyBills => 'बिल';

  @override
  String get pharmacyNoBills => 'अभी कोई बिल नहीं';

  @override
  String pharmacyBillLine(Object n, Object batch, Object when) {
    return '$n, बैच $batch, $when तक';
  }

  @override
  String pharmacyLicence(Object no) {
    return 'लाइसेंस $no';
  }

  @override
  String get pharmacyPaid => 'भुगतान';

  @override
  String get pharmacyDoctorAddress => 'डॉक्टर का पता';

  @override
  String get pharmacyDoctorAddressNeeded => 'H1 रजिस्टर के लिए ज़रूरी';

  @override
  String get pharmacyCountAgain => 'फिर से गिनें';

  @override
  String get pharmacyCountedWord => 'गिनी';

  @override
  String pharmacyCountGaps(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n अंतर सेव हुए', zero: 'सब ठीक है');
    return '$_temp0';
  }

  @override
  String pharmacyCountLess(Object n) {
    return '$n कम';
  }

  @override
  String pharmacyCountMore(Object n) {
    return '$n ज़्यादा';
  }

  @override
  String get pharmacyPackedShort => 'पैक';

  @override
  String pharmacyTakeFrom(Object n, Object batch) {
    return 'बैच $batch से $n लें';
  }

  @override
  String get pharmacyToCounter => 'काउंटर पर';

  @override
  String get pharmacySendPart => 'जो है वह भेजें';

  @override
  String pharmacyOrderedBy(Object doctor) {
    return '$doctor का आदेश';
  }

  @override
  String get pharmacyBillsHint => 'नाम, नंबर या बैच';

  @override
  String get setupTitle => 'आपका क्लिनिक';

  @override
  String setupStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'you': 'आप',
      'clinic': 'क्लिनिक',
      'hours': 'समय',
      'fee': 'फ़ीस',
      'poster': 'बुकिंग पोस्टर',
      'helper': 'सहायक',
      'patients': 'पुराने मरीज़',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get setupOpen => 'क्लिनिक खोलें';

  @override
  String get setupStart => 'शुरू करें';

  @override
  String setupNext(Object step) {
    return 'आगे: $step';
  }

  @override
  String setupDone(Object n, Object all) {
    return '$all में से $n कदम पूरे';
  }

  @override
  String get setupReady => 'पहले मरीज़ के लिए तैयार';

  @override
  String get setupFirstDay => 'आज ही मरीज़ देखें';

  @override
  String setupMinutes(Object n) {
    return '$n मिनट';
  }

  @override
  String get setupLater => 'बाद में भी चलेगा';

  @override
  String get setupChecking => 'पंजीकरण की जाँच';

  @override
  String get setupCheckingWhat => 'इसके बाद हस्ताक्षर चालू होंगे';

  @override
  String get setupYourName => 'आपका नाम';

  @override
  String get setupYourNameHint => 'डॉ. …';

  @override
  String get setupCouncil => 'मेडिकल काउंसिल';

  @override
  String get setupChoose => 'चुनें';

  @override
  String get setupNumber => 'पंजीकरण संख्या';

  @override
  String get setupPhoto => 'प्रमाणपत्र की फ़ोटो';

  @override
  String get setupPhotoWhat => 'अभी लें';

  @override
  String get setupPhotoTaken => 'ले ली';

  @override
  String get setupCallEmd => 'EMD को कॉल करें';

  @override
  String get setupCallPretend => 'यह नमूना कॉल नहीं करता';

  @override
  String get setupSent => 'आपने भेजा';

  @override
  String get setupFound => 'नंबर रजिस्टर में है';

  @override
  String get setupMatches => 'नाम मेल खाता है';

  @override
  String get setupPerson => 'EMD देख रहा है';

  @override
  String get setupPersonWhen => 'अभी, आम तौर पर उसी दिन';

  @override
  String get setupMaySign => 'आप हस्ताक्षर कर सकते हैं';

  @override
  String get setupMeanwhile => 'तब तक';

  @override
  String get setupQueue => 'कतार और बुकिंग चालू';

  @override
  String get setupDrafts => 'ड्राफ़्ट चालू';

  @override
  String get setupSigning => 'हस्ताक्षर बंद';

  @override
  String get setupClinicName => 'क्लिनिक का नाम';

  @override
  String get setupCity => 'शहर';

  @override
  String get setupAddress => 'पता';

  @override
  String get setupPlaces => 'जगह रोज़';

  @override
  String setupPlacesSay(Object n) {
    return 'एक दिन में $n जगह';
  }

  @override
  String get setupDays => 'इन दिनों खुला';

  @override
  String setupWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'सोम',
      'd2': 'मंगल',
      'd3': 'बुध',
      'd4': 'गुरु',
      'd5': 'शुक्र',
      'd6': 'शनि',
      'd7': 'रवि',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get setupMorning => 'सुबह';

  @override
  String get setupEvening => 'शाम';

  @override
  String get setupClosed => 'बंद';

  @override
  String setupFromTo(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String get setupSetTimes => 'खुला';

  @override
  String get setupOpensAt => 'खुलने का समय';

  @override
  String get setupClosesAt => 'बंद होने का समय';

  @override
  String get setupVisitLength => 'एक मुलाकात';

  @override
  String get setupWalkIns => 'बिना बुकिंग';

  @override
  String get setupWalkInsWhat => 'हर 2 बुक मरीज़ों के बाद';

  @override
  String get setupFirstVisit => 'पहली विज़िट, रुपये में';

  @override
  String get setupAgainFree => 'मुफ़्त दोबारा जाँच';

  @override
  String get setupNever => 'मुफ़्त नहीं';

  @override
  String setupWithinDays(Object n) {
    return '$n दिन के अंदर';
  }

  @override
  String get setupLessDays => 'कम दिन';

  @override
  String get setupMoreDays => 'ज़्यादा दिन';

  @override
  String get setupUpi => 'क्लिनिक की UPI ID';

  @override
  String get setupUpiHelp => 'इसे बाद में भी जोड़ सकते हैं।';

  @override
  String get setupToYou => 'सीधे आपके पास आती है';

  @override
  String get setupCashToo => 'नकद भी चलता है';

  @override
  String get setupHelperName => 'सहायक का नाम';

  @override
  String get setupHelperJob => 'काम';

  @override
  String get setupSeesQueue => 'कतार देखें';

  @override
  String get setupTakesFee => 'फ़ीस लें';

  @override
  String get setupNotesVitals => 'वाइटल लिखें';

  @override
  String get setupNeverSigns => 'हस्ताक्षर नहीं';

  @override
  String setupHelperCode(Object name) {
    return '$name के जुड़ने का कोड';
  }

  @override
  String setupHelperScan(Object name) {
    return '$name इसे स्कैन करके जुड़ जाएँ।';
  }

  @override
  String get setupShareLink => 'लिंक साझा करें';

  @override
  String get setupLinkCopied => 'बुकिंग लिंक कॉपी हुआ';

  @override
  String get setupQr => 'बुकिंग पेज खोलने वाला कोड';

  @override
  String setupDoctorReg(Object doctor, Object number) {
    return '$doctor, पंजी. $number';
  }

  @override
  String get setupPosterLanguage => 'पोस्टर की भाषा';

  @override
  String get setupPickFile => 'फ़ाइल चुनें';

  @override
  String get setupOneByOne => 'एक-एक करके जोड़ें';

  @override
  String get setupImportTitle => 'अपनी मरीज़ सूची लाएँ';

  @override
  String get setupOldSoftware => 'पुराना सॉफ़्टवेयर';

  @override
  String get setupPhonebook => 'फ़ोन बुक';

  @override
  String get setupRowsFound => 'पंक्तियाँ मिलीं';

  @override
  String get setupGood => 'नाम और फ़ोन';

  @override
  String get setupNoPhone => 'फ़ोन नंबर नहीं';

  @override
  String get setupTwice => 'शायद दो बार';

  @override
  String get setupMayTell => 'ये इसी क्लिनिक के मरीज़ हैं';

  @override
  String get setupMayTellWhat => 'अगली मुलाकात पर उन्हें सूचना मिलेगी।';

  @override
  String setupBring(Object n) {
    return '$n मरीज़ लाएँ';
  }

  @override
  String setupBrought(Object n) {
    return '$n मरीज़ आ गए';
  }

  @override
  String get setupDegree => 'डिग्री';

  @override
  String get setupField => 'विशेषता';

  @override
  String get setupFind => 'खोजें';

  @override
  String get setupOldPatient => 'मरीज़ जोड़ें';

  @override
  String setupPersonIn(Object name) {
    return '$name सूची में हैं';
  }

  @override
  String get setupOnNumber => 'इस नंबर पर पहले से';

  @override
  String setupTyped(num n) {
    return '$n जोड़े गए';
  }

  @override
  String get setupSaveNext => 'सेव करें, फिर अगला';

  @override
  String get setupDropList => 'सूची यहाँ छोड़ें';

  @override
  String get setupNameFirst => 'पोस्टर पर क्लिनिक का नाम चाहिए।';

  @override
  String get setupHospital => 'नया अस्पताल';

  @override
  String get setupHospitalName => 'अस्पताल का नाम';

  @override
  String get setupHospitalOpen => 'अस्पताल खोलें';

  @override
  String get setupGroup => 'कई शाखाएँ';

  @override
  String get setupGroupName => 'समूह का नाम';

  @override
  String get setupGroupOpen => 'शाखाओं पर जाएँ';

  @override
  String get setupWards => 'वार्ड';

  @override
  String setupWardOff(Object name) {
    return '$name हटाएँ';
  }

  @override
  String get storeStock => 'स्टोर';

  @override
  String storeBasket(num n) {
    return '$n ख़रीदने हैं';
  }

  @override
  String get storeNoItems => 'स्टोर में अभी कुछ नहीं';

  @override
  String get storeFind => 'चीज़ खोजें';

  @override
  String get storeThing => 'चीज़';

  @override
  String get storeShelfWord => 'शेल्फ़';

  @override
  String get storeLeft => 'बचा';

  @override
  String get storeLasts => 'चलेगा';

  @override
  String get storeDays => 'दिन';

  @override
  String storeComing(Object n) {
    return '$n रास्ते में';
  }

  @override
  String storeHave(Object n, Object unit) {
    return '$n $unit';
  }

  @override
  String storeLastsSay(Object n) {
    return '$n दिन चलेगा';
  }

  @override
  String get storeGone => 'एक घटाएँ';

  @override
  String storeGoneWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {'broken': 'टूटा', 'expired': 'एक्सपायर', 'lost': 'खोया', 'other': ''});
    return '$_temp0';
  }

  @override
  String storeWritten(Object name) {
    return '$name, लिख लिया';
  }

  @override
  String storeShelf(Object name) {
    return 'शेल्फ़ $name';
  }

  @override
  String get storeADay => 'रोज़';

  @override
  String get storeFrom => 'किससे';

  @override
  String get storePrice => 'दाम';

  @override
  String get storeOnTheWay => 'रास्ते में';

  @override
  String get storeUseFirst => 'पहले इस्तेमाल, तक';

  @override
  String get storeToBuy => 'ख़रीदना है';

  @override
  String get storeNothingToBuy => 'कुछ नहीं ख़रीदना';

  @override
  String get storeBeforeTax => 'टैक्स से पहले';

  @override
  String storeOverLimit(Object sum) {
    return '$sum से ऊपर मैनेजर की हाँ';
  }

  @override
  String get storeAskManager => 'मैनेजर से पूछें';

  @override
  String get storeSendOrder => 'ऑर्डर भेजें';

  @override
  String get storeManagerAsked => 'मैनेजर को सवाल मिला';

  @override
  String get storeSent => 'ऑर्डर भेज दिए';

  @override
  String get storeOrders => 'ऑर्डर';

  @override
  String storeOrder(Object id) {
    return 'ऑर्डर $id';
  }

  @override
  String get storeNoOrders => 'अभी कोई ऑर्डर नहीं';

  @override
  String get storeClash => 'बिल मेल नहीं खाता';

  @override
  String storeStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'मैनेजर का इंतज़ार',
      'sent': 'रास्ते में',
      'here': 'आ गया',
      'matched': 'भुगतान बाकी',
      'paid': 'भुगतान हुआ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get storeOrdered => 'मँगाया';

  @override
  String get storeCame => 'आया';

  @override
  String get storeBilled => 'बिल में';

  @override
  String storeMissing(Object n) {
    return '$n नहीं आए';
  }

  @override
  String storeDearer(Object sum) {
    return '$sum महँगा';
  }

  @override
  String get storeFits => 'सब सही';

  @override
  String get storeHeld => 'रोका गया';

  @override
  String get storeCredit => 'बिल सुधारने को कहें';

  @override
  String get storeCreditAsked => 'कहा गया, बाकी का भुगतान होगा';

  @override
  String get storeIsHere => 'आ गया';

  @override
  String get storeGoodsIn => 'सामान आया';

  @override
  String get storeOnShelf => 'शेल्फ़ पर, बिल जाँचा जाएगा';

  @override
  String get storeAsOrdered => 'जितना मँगाया';

  @override
  String storeWasOrdered(Object n) {
    return '$n मँगाए थे';
  }

  @override
  String get storeBillPhoto => 'बिल की फ़ोटो';

  @override
  String get storeTakePhoto => 'फ़ोटो लें';

  @override
  String get storePutAway => 'शेल्फ़ पर रखें';

  @override
  String get storeAsks => 'माँगें';

  @override
  String get storeNoAsks => 'कोई वार्ड इंतज़ार में नहीं';

  @override
  String storeUrgent(Object at) {
    return 'ज़रूरी, $at';
  }

  @override
  String get storeSendAll => 'भेजें';

  @override
  String get storeThen => 'फिर';

  @override
  String storeOnItsWay(Object ward) {
    return '$ward के लिए भेजा';
  }

  @override
  String storeLess(Object name) {
    return '$name कम';
  }

  @override
  String storeMore(Object name) {
    return '$name ज़्यादा';
  }

  @override
  String get storeDaysHead => 'दिन';

  @override
  String storeSeeAll(Object n) {
    return 'सभी $n देखें';
  }

  @override
  String get storeNew => 'चीज़ जोड़ें';

  @override
  String get storeName => 'चीज़ का नाम';

  @override
  String get storeTwice => 'यह पहले से स्टोर में है';

  @override
  String get storeUnit => 'किसमें गिनते हैं';

  @override
  String get storeUnitHint => 'नग, डिब्बे, रोल';

  @override
  String get storeUsed => 'एक दिन में लगता है';

  @override
  String get storePriceOne => 'एक की क़ीमत, रुपये में';

  @override
  String get storeNewSupplier => 'नया सप्लायर';

  @override
  String storeAdded(Object name) {
    return '$name सूची में है';
  }

  @override
  String get storeCountIt => 'गिनें';

  @override
  String get storeHowMany => 'कितने आए';

  @override
  String get storeBatch => 'बैच नंबर';

  @override
  String get storeEnds => 'आख़िरी तारीख़';

  @override
  String get storeEndsSoon => '90 दिन से कम बचे हैं। वापस भेज सकते हैं।';

  @override
  String get storeNeverEnds => 'इसकी आख़िरी तारीख़ नहीं है';

  @override
  String get storeRefused => 'जवाब ना था';

  @override
  String storeLowSoon(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n चीज़ें', one: '1 चीज़');
    return '$_temp0 एक हफ़्ते से कम चलेंगी';
  }

  @override
  String get visitsToday => 'घर पर मुलाकातें';

  @override
  String get visitsOne => 'घर पर मुलाकात';

  @override
  String get visitsNone => 'आज कोई मुलाकात नहीं';

  @override
  String get visitsSeeAsks => 'अनुरोध देखें';

  @override
  String get visitsAllDone => 'सभी घर हो गए';

  @override
  String visitsSeen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'आज $n घर', one: 'आज 1 घर');
    return '$_temp0';
  }

  @override
  String get visitsAfterThat => 'इसके बाद';

  @override
  String get visitsDone => 'हो गए';

  @override
  String get visitsOpen => 'मुलाकात खोलें';

  @override
  String visitsStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'planned': 'मैं निकल रहा/रही हूँ',
      'onWay': 'मैं पहुँच गया/गई',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String visitsState(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'planned': 'अभी निकले नहीं',
      'onWay': 'रास्ते में',
      'there': 'घर पर',
      'done': 'हो गया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String visitsDialSay(Object name, Object done, Object all) {
    return 'अगला: $name। $all में से $done घर हुए';
  }

  @override
  String visitsKm(Object km) {
    return '$km किमी';
  }

  @override
  String visitsWaySay(Object name, Object km, Object state) {
    return 'आपसे $name तक, $km। $state';
  }

  @override
  String get visitsYou => 'आप';

  @override
  String get visitsGone => 'यह मुलाकात अब यहाँ नहीं है';

  @override
  String get visitsToDo => 'करना है';

  @override
  String get visitsUsed => 'लगा सामान';

  @override
  String get visitsLast => 'पिछली मुलाकात';

  @override
  String visitsOpensDoor(Object who) {
    return '$who, दरवाज़ा खोलेंगे';
  }

  @override
  String get visitsDirections => 'रास्ता';

  @override
  String get visitsCall => 'कॉल';

  @override
  String get visitsUnsafe => 'सुरक्षित नहीं';

  @override
  String get visitsLeaveFirst => 'पहले बाहर निकलें';

  @override
  String get visitsCall112 => '112 पर कॉल करें';

  @override
  String get visitsTellContact => 'मेरे संपर्क को बताएँ';

  @override
  String get visitsTellTeam => 'मेरी टीम को बताएँ';

  @override
  String get visitsTellWhat => 'उन्हें आपका नाम और यह पता मिलेगा।';

  @override
  String get visitsContactTold => 'आपके संपर्क को बता दिया';

  @override
  String get visitsTeamTold => 'आपकी टीम को बता दिया';

  @override
  String visitsTask(String work) {
    String _temp0 = intl.Intl.selectLogic(work, {
      'vitals': 'वाइटल',
      'injection': 'इंजेक्शन',
      'drip': 'ड्रिप',
      'dressing': 'पट्टी',
      'sample': 'खून का सैंपल',
      'check': 'डॉक्टर की मुलाकात',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWhyNot => 'क्यों नहीं?';

  @override
  String visitsReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'order': 'डॉक्टर का आदेश नहीं',
      'refused': 'मरीज़ ने मना किया',
      'unwell': 'तबीयत ज़्यादा खराब',
      'supplies': 'सामान कम है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsLeaveOut => 'छोड़ दें';

  @override
  String get visitsNoOrder => 'डॉक्टर का आदेश चाहिए';

  @override
  String get visitsOffRange => 'आम सीमा से बाहर';

  @override
  String get visitsOffWhat => 'डॉक्टर के जवाब तक यहीं रुकें।';

  @override
  String get visitsTellDoctor => 'डॉक्टर को बताएँ';

  @override
  String get visitsWhoTold => 'किसे बताया?';

  @override
  String visitsTold(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'doctor': 'डॉक्टर',
      'ambulance': '112',
      'refused': 'मरीज़ ने मना किया',
      'none': 'रुक सकता है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsSaid => 'क्या कहा?';

  @override
  String get visitsAgain => 'फिर नापें';

  @override
  String visitsFirstValue(Object what) {
    return 'पहले $what';
  }

  @override
  String get visitsHow => 'कैसे';

  @override
  String visitsHowHint(String work) {
    String _temp0 = intl.Intl.selectLogic(work, {'drip': '500 ml, 4 घंटे में', 'other': 'मांसपेशी में, एक बार'});
    return '$_temp0';
  }

  @override
  String visitsByPhone(Object name) {
    return 'फ़ोन पर: $name';
  }

  @override
  String get visitsCallDoctor => 'डॉक्टर को कॉल करें';

  @override
  String visitsOrderedBy(Object name) {
    return 'आदेश: $name';
  }

  @override
  String visitsRightPerson(Object name, Object age) {
    return 'ये $name हैं, $age';
  }

  @override
  String get visitsRightStrip => 'नाम, ताकत और तारीख सही हैं';

  @override
  String get visitsGiven => 'दे दिया';

  @override
  String get visitsAskDoctor => 'पहले डॉक्टर से पूछें';

  @override
  String get visitsAskDoctorWhat => 'डॉक्टर के आदेश के बाद यह खुलेगा।';

  @override
  String get visitsStart => 'मुलाकात लिखें';

  @override
  String get visitsFinish => 'मुलाकात पूरी करें';

  @override
  String visitsLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n काम बाकी', one: '1 काम बाकी');
    return '$_temp0';
  }

  @override
  String get visitsTheySee => 'उन्हें पता है आप आ रहे हैं, आप कहाँ हैं यह नहीं';

  @override
  String get visitsNotPossible => 'मुलाकात नहीं हो सकी';

  @override
  String get visitsWhyNone => 'क्या हुआ?';

  @override
  String visitsMiss(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'away': 'घर पर कोई नहीं',
      'refused': 'मुलाकात नहीं चाहिए',
      'address': 'पता नहीं मिला',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String visitsFee(Object sum) {
    return 'फ़ीस: $sum';
  }

  @override
  String visitsWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI से दी',
      'cash': 'नकद दी',
      'later': 'बाद में देंगे',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsFinished => 'मुलाकात पूरी हुई';

  @override
  String get visitsAsks => 'अनुरोध';

  @override
  String get visitsNoAsks => 'अभी कोई अनुरोध नहीं';

  @override
  String get visitsPaused => 'नए अनुरोध रुके हैं';

  @override
  String get visitsMoreAsks => 'और अनुरोध';

  @override
  String get visitsArea => 'इलाका और समय';

  @override
  String get visitsWhen => 'आज';

  @override
  String get visitsYouGet => 'आपको मिलेंगे';

  @override
  String get visitsNoOrderYet => 'डॉक्टर का आदेश नहीं है। पहले माँगें।';

  @override
  String get visitsNameAfter => 'नाम और पता आपकी हाँ के बाद दिखेगा।';

  @override
  String get visitsTake => 'ले लें';

  @override
  String get visitsPass => 'मेरे लिए नहीं';

  @override
  String visitsTaken(Object time) {
    return '$time पर जोड़ा गया';
  }

  @override
  String get visitsTaking => 'नए अनुरोध';

  @override
  String get visitsKmAround => 'किमी तक';

  @override
  String get visitsHowFar => 'आप कितनी दूर जाते हैं';

  @override
  String get visitsDays => 'दिन';

  @override
  String visitsWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'सोम',
      'd2': 'मंगल',
      'd3': 'बुध',
      'd4': 'गुरु',
      'd5': 'शुक्र',
      'd6': 'शनि',
      'other': 'रवि',
    });
    return '$_temp0';
  }

  @override
  String get visitsHours => 'समय';

  @override
  String visitsFromTo(Object from, Object to) {
    return '$from से $to';
  }

  @override
  String get visitsFeeEach => 'फ़ीस';

  @override
  String get visitsFeeLess => 'फ़ीस कम करें';

  @override
  String get visitsFeeMore => 'फ़ीस बढ़ाएँ';

  @override
  String get visitsFirst => 'पहली मुलाकात';

  @override
  String get visitsLastAt => 'आखिरी मुलाकात';

  @override
  String get visitsHoursWrong => 'आखिरी मुलाकात बाद में होनी चाहिए';

  @override
  String get visitsMoney => 'कमाई';

  @override
  String get visitsNoMoney => 'अभी कोई कमाई नहीं';

  @override
  String get visitsThisMonth => 'इस महीने';

  @override
  String visitsWeeksSay(Object sums) {
    return 'हर हफ़्ते: $sums';
  }

  @override
  String get visitsFourWeeks => 'पिछले चार हफ़्ते';

  @override
  String get visitsStillDue => 'बाकी है';

  @override
  String get visitsAsked => 'याद दिलाया';

  @override
  String visitsDaysAgo(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन पहले', one: 'कल', zero: 'आज');
    return '$_temp0';
  }

  @override
  String visitsReminded(Object name) {
    return '$name को याद दिलाया';
  }

  @override
  String get visitsBoard => 'घर पर मुलाकातें';

  @override
  String get visitsWhoGoes => 'कौन जाएगा?';

  @override
  String visitsCount(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n घर बाकी',
      one: '1 घर बाकी',
      zero: 'कोई घर बाकी नहीं',
    );
    return '$_temp0';
  }

  @override
  String visitsGivenTo(Object name) {
    return 'अब $name जाएँगे';
  }

  @override
  String get visitsAllGiven => 'हर मुलाकात किसी के पास है';

  @override
  String get visitsNobodyYet => 'अभी किसी के पास नहीं';

  @override
  String get visitsGive => 'किसे दें';

  @override
  String visitsGiveSay(Object name) {
    return '$name की मुलाकात किसी को दें';
  }

  @override
  String get visitsTeam => 'रास्ते पर';

  @override
  String get visitsWound => 'घाव कैसा दिखता है?';

  @override
  String get visitsWoundDone => 'पट्टी हो गई';

  @override
  String get visitsWoundSizeAsk => 'आकार';

  @override
  String visitsWoundSize(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'smaller': 'पहले से छोटा',
      'same': 'उतना ही बड़ा',
      'bigger': 'पहले से बड़ा',
      'first': 'पहली बार',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWoundLook => 'कैसा दिखता है';

  @override
  String visitsWoundState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'clean': 'साफ़ और सूखा',
      'wet': 'गीला',
      'red': 'आसपास लाल',
      'smells': 'बदबू',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWoundWorse => 'जाने से पहले डॉक्टर को बताएँ।';

  @override
  String get visitsWoundOwn => 'और जो भी दिखे';

  @override
  String get visitsPicture => 'घाव की तस्वीर';

  @override
  String get visitsPictureTaken => 'तस्वीर ली गई।';

  @override
  String get visitsPictureSure => 'क्या मरीज़ तस्वीर के लिए हाँ कहते हैं?';

  @override
  String get visitsPictureWhat => 'सिर्फ़ घाव, चेहरा कभी नहीं। यह रिकॉर्ड में रहती है, आपके फ़ोन में नहीं।';

  @override
  String get visitsPictureYes => 'वे हाँ कहते हैं';

  @override
  String get visitsPeople => 'मेरे मरीज़';

  @override
  String get visitsNoPeople => 'अभी कोई मरीज़ नहीं';

  @override
  String get visitsAddPatient => 'मरीज़ जोड़ें';

  @override
  String visitsNextAt(Object day, Object time) {
    return 'अगली मुलाकात $day, $time';
  }

  @override
  String get visitsBefore => 'क्या किया गया';

  @override
  String get visitsNoneBefore => 'अभी कोई मुलाकात नहीं';

  @override
  String get visitsPlan => 'मुलाकात तय करें';

  @override
  String get visitsWhy => 'किसलिए?';

  @override
  String get visitsStreet => 'मकान और गली';

  @override
  String get visitsAreaOf => 'इलाका';

  @override
  String get visitsAllergyAsk => 'एलर्जी, अगर कोई हो';

  @override
  String get visitsNeeded => 'कृपया इसे भरें';

  @override
  String get visitsTheyPaid => 'उन्होंने पैसे दे दिए';

  @override
  String visitsPaidNoted(Object name) {
    return '$name ने पैसे दे दिए';
  }

  @override
  String get visitsNew => 'मुलाकात जोड़ें';

  @override
  String get visitsWhatFor => 'किस लिए?';

  @override
  String get visitsOrderedWhat => 'नर्स घर पर पर्चा देखेगी';

  @override
  String get visitsNeedsOrder => 'इसके लिए डॉक्टर का आदेश चाहिए';

  @override
  String get visitsWhere => 'कहाँ';

  @override
  String get visitsWhereNeeded => 'पता लिखें';

  @override
  String get visitsNewWhen => 'आज का समय';

  @override
  String get visitsChooseTime => 'चुनें';

  @override
  String get visitsWriteDown => 'लिख लें';

  @override
  String get visitsWritten => 'बोर्ड पर आ गई। किसी को सौंपें।';

  @override
  String get visitsWhoOrdered => 'किस डॉक्टर ने कहा?';

  @override
  String get walkIn => 'बिना बुकिंग';

  @override
  String get thePatient => 'मरीज़';

  @override
  String get thePatientFirst => 'मरीज़';

  @override
  String sex(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'female': 'महिला', 'male': 'पुरुष', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String get agoNow => 'अभी';

  @override
  String agoMinutes(int n) {
    return '$n मिनट पहले';
  }

  @override
  String get hoursShort => 'घंटे';

  @override
  String get minutesShort => 'मिनट';

  @override
  String agoHours(int n) {
    return '$n घंटे पहले';
  }

  @override
  String dayNumber(int n) {
    return 'दिन $n';
  }

  @override
  String allergyTo(String names) {
    return '$names से एलर्जी';
  }

  @override
  String get allergyNone => 'कोई एलर्जी पता नहीं';

  @override
  String get allergyNotAsked => 'एलर्जी दर्ज नहीं';

  @override
  String prescribedUnit(String unit, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'गोलियाँ', one: 'गोली');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'बूँदें', one: 'बूँद');
    String _temp2 = intl.Intl.selectLogic(unit, {
      'tablet': '$_temp0',
      'capsule': 'कैप्सूल',
      'lozenge': 'चूसने की गोली',
      'suppository': 'सपोसिटरी',
      'patch': 'पैच',
      'drop': '$_temp1',
      'puff': 'पफ',
      'spray': 'स्प्रे',
      'ml': 'ml',
      'g': 'g',
      'unit': 'यूनिट',
      'dose': 'खुराक',
      'other': '$unit',
    });
    return '$_temp2';
  }

  @override
  String prescribedFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'beforeFood': 'खाने से पहले',
      'withFood': 'खाने के साथ',
      'afterFood': 'खाने के बाद',
      'other': '$food',
    });
    return '$_temp0';
  }

  @override
  String dayPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'सुबह',
      'midday': 'दोपहर',
      'evening': 'शाम',
      'night': 'रात',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String forDays(int n) {
    return '$n दिन';
  }

  @override
  String get goesOn => 'जारी';

  @override
  String symptom(String symptom) {
    String _temp0 = intl.Intl.selectLogic(symptom, {
      'dizzy': 'चक्कर',
      'shakyOrSweaty': 'कँपकँपी या पसीना',
      'nausea': 'जी मिचलाना',
      'vomiting': 'उल्टी',
      'skippedDose': 'खुराक छूटी',
      'fever': 'बुखार',
      'other': '$symptom',
    });
    return '$_temp0';
  }

  @override
  String feeling(String feeling) {
    String _temp0 = intl.Intl.selectLogic(feeling, {
      'better': 'बेहतर',
      'same': 'वैसा ही',
      'worse': 'और खराब',
      'other': '$feeling',
    });
    return '$_temp0';
  }

  @override
  String get save => 'सेव करें';

  @override
  String get done => 'हो गया';

  @override
  String get notYet => 'अभी नहीं';

  @override
  String sayTabInbox(int n) {
    return 'फ़ॉलो-अप, $n जवाब आपको देखने हैं';
  }

  @override
  String get more => 'और';

  @override
  String roleName(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'doctor': 'डॉक्टर',
      'clinicDoctor': 'क्लिनिक डॉक्टर',
      'consultant': 'अस्पताल डॉक्टर',
      'homeDoctor': 'घर जाने वाले डॉक्टर',
      'desk': 'फ़्रंट डेस्क',
      'hospitalDesk': 'अस्पताल रिसेप्शन',
      'owner': 'मालिक',
      'hospitalOwner': 'अस्पताल मालिक',
      'waitingRoom': 'प्रतीक्षा कक्ष',
      'nurse': 'वार्ड नर्स',
      'clinicNurse': 'क्लिनिक नर्स',
      'ownNurse': 'निजी नर्स',
      'homeNurse': 'होम नर्स',
      'lab': 'लैब',
      'pathologist': 'पैथोलॉजिस्ट',
      'scan': 'स्कैन रूम',
      'pharmacy': 'फ़ार्मेसी',
      'billing': 'बिलिंग',
      'store': 'स्टोर',
      'hospital': 'अस्पताल मैनेजर',
      'headOffice': 'मुख्य कार्यालय',
      'console': 'EMD कंसोल',
      'patientPages': 'मरीज़ के पेज',
      'other': 'साइन इन',
    });
    return '$_temp0';
  }

  @override
  String appName(String app) {
    String _temp0 = intl.Intl.selectLogic(app, {
      'owner': 'EMD Owner',
      'reception': 'EMD Reception',
      'doctor': 'EMD Doctor',
      'nurse': 'EMD Nurse',
      'other': 'EMD Clinic',
    });
    return '$_temp0';
  }

  @override
  String placeOfWork(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'doctor': 'मेरा अपना क्लिनिक',
      'clinicDoctor': 'छोटा क्लिनिक',
      'consultant': 'अस्पताल',
      'homeDoctor': 'घर पर',
      'ownNurse': 'अपने आप',
      'clinicNurse': 'छोटा क्लिनिक',
      'nurse': 'अस्पताल',
      'homeNurse': 'होम-केयर टीम',
      'desk': 'क्लिनिक',
      'hospitalDesk': 'अस्पताल',
      'owner': 'क्लिनिक',
      'hospitalOwner': 'अस्पताल',
      'headOffice': 'कई शाखाएँ',
      'pathologist': 'लैब रिपोर्ट',
      'scan': 'स्कैन',
      'lab': 'लैब',
      'billing': 'बिलिंग',
      'pharmacy': 'फ़ार्मेसी',
      'hospital': 'अस्पताल मैनेजर',
      'store': 'स्टोर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get send => 'भेजें';

  @override
  String get callVerb => 'कॉल करें';

  @override
  String get next => 'आगे';

  @override
  String get continueOn => 'जारी रखें';

  @override
  String get undo => 'वापस लें';

  @override
  String get saved => 'सेव हुआ';

  @override
  String get print => 'प्रिंट';

  @override
  String get printing => 'प्रिंटर को भेजा गया';

  @override
  String get other => 'अन्य';

  @override
  String get search => 'खोजें';

  @override
  String get nothingHere => 'अभी यहाँ कुछ नहीं';

  @override
  String get allDone => 'सब हो गया';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get refuse => 'मना करें';

  @override
  String get remind => 'याद दिलाएँ';

  @override
  String bedState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'taken': 'भरा',
      'free': 'खाली',
      'cleaning': 'सफ़ाई',
      'held': 'रखा हुआ',
      'leaving': 'जा रहे',
      'bad': 'ध्यान चाहिए',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get reasonWhy => 'क्यों';

  @override
  String get reasonOwn => 'अपने शब्दों में';

  @override
  String get vitalPressure => 'BP';

  @override
  String get vitalSlip => 'क्या यह सही है? फिर से लिखें।';

  @override
  String get vitalOff => 'सामान्य सीमा से बाहर';

  @override
  String get vitalOverAge => 'इस उम्र की सीमा से बाहर';

  @override
  String vitalName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'oxygen': 'ऑक्सीजन',
      'pulse': 'नाड़ी',
      'breaths': 'साँसें प्रति मिनट',
      'heat': 'तापमान',
      'upper': 'ऊपरी BP',
      'lower': 'निचला BP',
      'sugar': 'शुगर',
      'weight': 'वज़न',
      'height': 'लंबाई',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get lineAmount => 'हर बार कितनी';

  @override
  String get lineAmountNeeded => 'संख्या लिखें, जैसे 1 या 0.5';

  @override
  String get lineAnythingElse => 'और कुछ';

  @override
  String get lineDays => 'कितने दिन';

  @override
  String get lineDaysNeeded => 'कितने दिन, यह लिखें';

  @override
  String get lineFood => 'खाना';

  @override
  String get lineGoesOn => 'बिना रुके जारी';

  @override
  String get lineGoesOnNote => 'जब तक आप बंद न करें';

  @override
  String get lineMedicine => 'दवा';

  @override
  String get lineNameNeeded => 'नाम लिखें';

  @override
  String get lineStrength => 'ताकत';

  @override
  String get lineStrengthHint => 'जैसे 500 mg';

  @override
  String get lineStrengthNeeded => 'ताकत लिखें';

  @override
  String get lineTimesNeeded => 'कब लेनी है चुनें, या नीचे लिखें';

  @override
  String get lineUnit => 'किसकी';

  @override
  String get lineUnitHint => 'गोली, ml, बूँदें';

  @override
  String get lineUnitNeeded => 'गोली, ml या कुछ और चुनें';

  @override
  String get lineWhen => 'कब';

  @override
  String get allergyNeeded => 'दवा लिखें, या कोई पता नहीं चुनें';

  @override
  String allergyAsk(Object name) {
    return 'क्या $name को किसी दवा से एलर्जी है?';
  }

  @override
  String get allergyMoreThanOne => 'एक से ज़्यादा? बीच में कॉमा लगाएँ।';

  @override
  String get allergyNoneKnown => 'कोई पता नहीं';

  @override
  String get lineRemove => 'हटाएँ';

  @override
  String allergyRemove(Object names) {
    return '$names की एलर्जी हटाएँ?';
  }

  @override
  String get change => 'बदलें';

  @override
  String get open => 'खोलें';

  @override
  String forMinutes(Object n) {
    return '$n मिनट';
  }

  @override
  String relation(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'mother': 'माँ', 'father': 'पिता', 'other': 'रिश्तेदार'});
    return '$_temp0';
  }

  @override
  String reportRange(Object lo, Object hi) {
    return '$lo से $hi';
  }

  @override
  String get personName => 'नाम';

  @override
  String get personNameNeeded => 'नाम लिखें';

  @override
  String get personPhone => 'फ़ोन नंबर';

  @override
  String get personPhoneNeeded => '10 अंक चाहिए';

  @override
  String get personAge => 'उम्र';

  @override
  String get personAgeNeeded => 'उम्र साल में लिखें';

  @override
  String get personSex => 'लिंग';

  @override
  String personSexOf(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'female': 'महिला', 'male': 'पुरुष', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String get personSexNeeded => 'एक चुनें';

  @override
  String get personGuardian => 'माँ, पिता या अभिभावक';

  @override
  String get personGuardianNeeded => 'बच्चे के साथ एक बड़ा चाहिए';

  @override
  String get notices => 'सूचनाएँ';

  @override
  String noticesNew(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नई सूचनाएँ', one: '1 नई सूचना');
    return '$_temp0';
  }

  @override
  String vitalRange(Object lo, Object hi) {
    return 'सामान्य सीमा: $lo से $hi';
  }

  @override
  String orderKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'medicine': 'दवा',
      'drip': 'ड्रिप',
      'test': 'जाँच',
      'care': 'देखभाल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String orderWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'mouth': 'मुँह से',
      'drip': 'ड्रिप में',
      'injection': 'सुई',
      'nebuliser': 'नेबुलाइज़र',
      'skin': 'त्वचा पर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String orderNeeded(Object why) {
    return 'सिर्फ़ इसके लिए: $why';
  }

  @override
  String orderPerDay(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'दिन में $n बार', one: 'दिन में एक बार');
    return '$_temp0';
  }

  @override
  String orderHeld(Object why) {
    return 'रोकी हुई: $why';
  }

  @override
  String orderStopped(Object why) {
    return 'बंद: $why';
  }

  @override
  String get orderByPhone => 'फ़ोन पर';

  @override
  String get orderNotSigned => 'हस्ताक्षर बाक़ी';

  @override
  String get orderPhoneTitle => 'फ़ोन पर आदेश';

  @override
  String get orderNew => 'नया आदेश';

  @override
  String orderBed(Object no) {
    return 'बेड $no';
  }

  @override
  String get orderWriteDown => 'लिख लें';

  @override
  String get orderAdd => 'आदेश जोड़ें';

  @override
  String get orderWhat => 'क्या';

  @override
  String orderWhatHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'medicine': 'जैसे पैरासिटामोल',
      'drip': 'जैसे नॉर्मल सलाइन',
      'test': 'जैसे छाती का एक्स-रे',
      'care': 'जैसे पट्टी',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get orderWhen => 'कब';

  @override
  String orderWhenHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'test': 'आज', 'other': 'हर सुबह'});
    return '$_temp0';
  }

  @override
  String orderTwice(Object name) {
    return '$name का आदेश पहले से है';
  }

  @override
  String get orderAddAnyway => 'फिर भी जोड़ें';

  @override
  String orderAllergyHit(Object allergy) {
    return '$allergy से एलर्जी: यह उसी की दवा है';
  }

  @override
  String get orderAskAllergy => 'अभी पूछें';

  @override
  String orderNotOnList(Object names) {
    return 'जाँचा नहीं गया: $names';
  }

  @override
  String get orderNotByPhone => 'यह आदेश फ़ोन पर नहीं हो सकता।';

  @override
  String get orderWhyAnyway => 'फिर भी क्यों दें?';

  @override
  String get orderWhyAnywayHint => 'वार्ड इसे पढ़ेगा';

  @override
  String orderInSpite(Object why) {
    return 'फिर भी दिया: $why';
  }

  @override
  String get orderDose => 'मात्रा';

  @override
  String get orderRate => 'कितनी तेज़, ml/h';

  @override
  String get orderWayAsk => 'किस तरह';

  @override
  String get orderOften => 'कितनी बार';

  @override
  String get orderOnce => 'एक बार';

  @override
  String get orderIfNeeded => 'सिर्फ़ ज़रूरत पर';

  @override
  String get orderNeededFor => 'ज़रूरत कब?';

  @override
  String get orderNeededHint => 'जैसे दर्द';

  @override
  String get orderDays => 'कितने दिन';

  @override
  String get orderDaysHint => 'ख़ाली: बंद करने तक';

  @override
  String get orderWhoSaid => 'किसने कहा';

  @override
  String get orderReadBack => 'मैंने दोहराया और उन्होंने हाँ कहा';

  @override
  String get admitTitle => 'बेड चाहिए';

  @override
  String get admitMove => 'दूसरे वार्ड में';

  @override
  String get admitAsk => 'बेड माँगें';

  @override
  String get admitAsked => 'फ़्रंट डेस्क को मिल गया';

  @override
  String get admitWard => 'कौन सा वार्ड';

  @override
  String get admitWhy => 'क्यों';

  @override
  String get admitNow => 'अभी तुरंत';

  @override
  String get admitOxygen => 'ऑक्सीजन चाहिए';

  @override
  String get chart => 'चार्ट';

  @override
  String chartPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'results': 'रिपोर्ट',
      'medicines': 'दवाएँ',
      'fluids': 'तरल',
      'notes': 'नोट',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chartNoResults => 'अभी कोई रिपोर्ट नहीं';

  @override
  String get chartNoDoses => 'अभी कुछ नहीं दिया गया';

  @override
  String get chartNoNotes => 'अभी कोई नोट नहीं';

  @override
  String chartDose(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'open': 'देनी है',
      'given': 'दी गई',
      'held': 'रोकी गई',
      'refused': 'मना किया',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chartAddNote => 'नोट जोड़ें';

  @override
  String get chartNote => 'नोट';

  @override
  String get checkShift => 'शिफ़्ट की जाँच';

  @override
  String get checkNoPain => 'दर्द नहीं';

  @override
  String checkFall(String q) {
    String _temp0 = intl.Intl.selectLogic(q, {
      'fell': 'इस साल गिरे थे',
      'walks': 'चलने में मदद चाहिए',
      'confused': 'भ्रम में हैं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String checkPain(Object n) {
    return 'दर्द: 10 में से $n';
  }

  @override
  String checkSore(Object where) {
    return 'त्वचा पर घाव: $where';
  }

  @override
  String get chartNoteHint => 'नया क्या है?';

  @override
  String get fluidsToday => 'आज, अंदर घटा बाहर';

  @override
  String get fluidsIn => 'अंदर';

  @override
  String get fluidsOut => 'बाहर';

  @override
  String get fluidsAdd => 'चार्ट में जोड़ें';

  @override
  String fluidKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'drink': 'पिया',
      'drip': 'ड्रिप',
      'urine': 'पेशाब',
      'vomit': 'उल्टी',
      'drain': 'नली से',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get onCallTonight => 'आज रात बुलाने पर';

  @override
  String onCallRings(Object name) {
    return '$name को फ़ोन लग रहा है';
  }

  @override
  String get operationNew => 'ऑपरेशन तय करें';

  @override
  String get operationMove => 'दूसरा समय';

  @override
  String get operationWho => 'कौन';

  @override
  String get operationWhoHint => 'वार्ड का मरीज़';

  @override
  String get operationWhat => 'ऑपरेशन';

  @override
  String get operationWhatHint => 'जैसे हर्निया, बाईं ओर';

  @override
  String get operationLong => 'कितनी देर';

  @override
  String get operationWhen => 'कब';

  @override
  String get operationWhenHint => 'समय चुनें';

  @override
  String get operationPast => 'यह समय निकल चुका है';

  @override
  String operationTaken(Object what, Object time) {
    return '$time पर कमरा $what के लिए है';
  }

  @override
  String get operationRoomAsk => 'कमरा';

  @override
  String operationRoom(Object n) {
    return 'कमरा $n';
  }

  @override
  String get operationCancel => 'रद्द करें';

  @override
  String get operationCancelAsk => 'यह क्यों रद्द है?';

  @override
  String operationCancelWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'ill': 'मरीज़ को बुख़ार है',
      'no': 'मरीज़ ने मना किया',
      'room': 'कमरा या टीम नहीं है',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get operationCancelled => 'रद्द हुआ। वार्ड को पता है।';

  @override
  String get wentWrong => 'कुछ ग़लत हुआ';

  @override
  String incidentKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fall': 'गिरना',
      'medicine': 'ग़लत दवा',
      'needle': 'सुई से चोट',
      'device': 'कोई मशीन',
      'other': 'कुछ और',
    });
    return '$_temp0';
  }

  @override
  String incidentHurt(String hurt) {
    String _temp0 = intl.Intl.selectLogic(hurt, {
      'no': 'किसी को नहीं',
      'little': 'थोड़ी',
      'badly': 'ज़्यादा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String shiftName(String shift) {
    String _temp0 = intl.Intl.selectLogic(shift, {'morning': 'सुबह', 'evening': 'शाम', 'night': 'रात', 'other': ''});
    return '$_temp0';
  }

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get rupeesWord => 'रुपये';

  @override
  String get spendAdd => 'ख़र्च जोड़ें';

  @override
  String get spendFromDrawer => 'दराज़ से दिया';

  @override
  String get spendWhat => 'किसलिए';

  @override
  String spentOn(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {
      'pay': 'स्टाफ़ का वेतन',
      'supplies': 'दवाएँ, सामान',
      'rent': 'किराया',
      'power': 'बिजली',
      'repair': 'मरम्मत',
      'small': 'छोटे ख़र्च',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get whoPhone => 'फ़ोन नंबर';

  @override
  String get whoIsIt => 'कौन हैं?';

  @override
  String get whoNeverHere => 'पहली बार आए';

  @override
  String whoLastHere(Object day) {
    return 'पिछली बार $day';
  }

  @override
  String get whoNew => 'नया व्यक्ति';

  @override
  String get whoScanAbha => 'ABHA स्कैन करें';

  @override
  String get whoTwice => 'शायद सूची में दो बार';

  @override
  String whoTwiceWhat(Object name) {
    return '$name, वही उम्र, दूसरा फ़ोन';
  }

  @override
  String get whoCompare => 'मिलाएँ';

  @override
  String get whoSame => 'एक ही व्यक्ति?';

  @override
  String get whoAskMerge => 'डॉक्टर से जोड़ने को कहें';

  @override
  String get whoMergeAsked => 'डॉक्टर फ़ैसला करेंगे';

  @override
  String get whoTwoPeople => 'दो अलग लोग';

  @override
  String get whoName => 'नाम';

  @override
  String get whoAge => 'उम्र';

  @override
  String get whoFile => 'फ़ाइल';

  @override
  String payWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI',
      'cash': 'नकद',
      'card': 'कार्ड',
      'bank': 'बैंक',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get payHow => 'कैसे दिया';

  @override
  String payQr(Object sum) {
    return '$sum का UPI कोड';
  }

  @override
  String get payGiven => 'दिए';

  @override
  String get payChange => 'लौटाएँ';

  @override
  String get payWayWhat => 'बैंक की पुष्टि पर बदलेगा।';

  @override
  String payHave(Object sum) {
    return '$sum मिल गए';
  }

  @override
  String get payPretend => 'मान लें कि मिल गया';

  @override
  String get discount => 'छूट';

  @override
  String get discountNone => 'नहीं';

  @override
  String get discountOwner => 'पहले मालिक की हाँ';

  @override
  String discountOf(Object n) {
    return 'छूट, $n%';
  }

  @override
  String get backTitle => 'पैसे लौटाएँ';

  @override
  String get backAsked => 'मालिक से पूछा गया';

  @override
  String get pricePick => 'दर सूची';

  @override
  String get pricePickHint => 'जाँच, मुलाकात या देखभाल';

  @override
  String get pricePickNone => 'दर सूची में नहीं';

  @override
  String get backHow => 'कितना';

  @override
  String backPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'all': 'पूरा', 'half': 'आधा', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String backTooMuch(Object sum) {
    return 'केवल $sum मिले थे';
  }

  @override
  String backReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'notSeen': 'डॉक्टर से नहीं मिले',
      'twice': 'दो बार दिया',
      'wrong': 'ग़लत रकम',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get backAsk => 'मालिक से पूछें';

  @override
  String get backOwner => 'पहले मालिक की हाँ';

  @override
  String get backWaits => 'मालिक का इंतज़ार';

  @override
  String get backWent => 'वापस गए';

  @override
  String discountWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'poor': 'पूरा नहीं दे सकते',
      'staff': 'यहाँ काम करते हैं',
      'often': 'अक्सर आते हैं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tillEnd => 'दिन का हिसाब';

  @override
  String get tillOpenAgain => 'फिर से खोलें';

  @override
  String get tillClosed => 'दिन बंद हुआ';

  @override
  String get tillTaken => 'जमा';

  @override
  String get tillToClear => 'सुलझाएँ';

  @override
  String get tillDrawer => 'दराज़ में नकद';

  @override
  String get tillCountFirst => 'गिनें';

  @override
  String get tillRight => 'सही';

  @override
  String tillList(Object sum) {
    return 'सूची में $sum';
  }

  @override
  String tillGap(Object sum, String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'more': 'ज़्यादा', 'less': 'कम', 'other': ''});
    return '$sum $_temp0';
  }

  @override
  String get tillWhyGap => 'क्यों?';

  @override
  String tillGapReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'change': 'गलत छुट्टा',
      'expense': 'चाय या सामान',
      'unknown': 'पता नहीं',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tillLoose(Object sum) {
    return 'UPI $sum';
  }

  @override
  String get tillNoBill => 'किसी बिल का नहीं';

  @override
  String tillLooseWhat(Object time, Object name) {
    return '$time, नाम के अंत में $name';
  }

  @override
  String get tillClose => 'दिन बंद करें';

  @override
  String tillItIs(Object sum) {
    return '$sum हैं';
  }

  @override
  String get tillNoFit => 'इस रकम का कोई खुला बिल नहीं';

  @override
  String tillLinked(Object name) {
    return 'अब यह $name का है';
  }

  @override
  String get tillDue => 'अभी बाकी';

  @override
  String get tillPassOn => 'दराज़ सौंपें';

  @override
  String get tillPassTo => 'अब किसके पास';

  @override
  String get tillPassBoth => 'हम दोनों ने गिना';

  @override
  String tillPassed(Object name) {
    return 'दराज़ अब $name के पास है';
  }

  @override
  String tillPassLast(Object name, Object time, Object sum) {
    return '$name ने $time पर $sum के साथ ली';
  }

  @override
  String get operationBy => 'ऑपरेशन कौन करेगा';

  @override
  String get fileChoose => 'फ़ाइल चुनें';

  @override
  String fileKinds(String kinds, int mb) {
    return '$kinds, $mb MB तक';
  }

  @override
  String fileSending(int n) {
    return '$n% भेजी गई';
  }

  @override
  String get fileAdded => 'जोड़ दी गई';

  @override
  String get fileOffline => 'नहीं भेजी गई। इंटरनेट नहीं है।';

  @override
  String get fileFault => 'नहीं भेजी गई। काम नहीं हुआ।';

  @override
  String fileWrongKind(String kinds) {
    return 'सिर्फ़ $kinds';
  }

  @override
  String fileTooLarge(int mb) {
    return '$mb MB से बड़ी है';
  }

  @override
  String fileTakeOut(String name) {
    return '$name हटाएँ';
  }

  @override
  String get fileOneOnly => 'एक बार में एक फ़ाइल';

  @override
  String get passkeyTitle => 'क्या यह आप हैं?';

  @override
  String get passkeyUse => 'पासकी से पुष्टि करें';

  @override
  String logWhere(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {'computer': 'कंप्यूटर', 'other': 'फ़ोन'});
    return '$_temp0';
  }

  @override
  String logSaid(String yes, Object what) {
    String _temp0 = intl.Intl.selectLogic(yes, {'yes': 'हाँ कहा', 'other': 'ना कहा'});
    return '$_temp0, $what';
  }

  @override
  String logPrice(Object name, Object price) {
    return 'नई क़ीमत, $name, $price';
  }

  @override
  String logPriceOff(Object name) {
    return '$name क़ीमत सूची से हटाया';
  }

  @override
  String logRemoved(Object name) {
    return '$name को हटाया';
  }

  @override
  String logInvited(Object name) {
    return '$name को निमंत्रण दिया';
  }

  @override
  String logHeld(Object name) {
    return '$name का साइन-इन रोका';
  }

  @override
  String logLetIn(Object name) {
    return '$name को फिर साइन-इन दिया';
  }

  @override
  String logJob(Object name, Object job) {
    return '$name, नया काम, $job';
  }

  @override
  String logHours(Object name) {
    return '$name के नए घंटे';
  }

  @override
  String logRights(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n अधिकार', one: '1 अधिकार');
    return '$_temp0 बदले';
  }

  @override
  String get logExport => 'सारा डेटा फ़ाइलों में माँगा';

  @override
  String get logLookEnded => 'EMD का देखना बंद किया';

  @override
  String logMachineOff(Object name) {
    return '$name बंद';
  }

  @override
  String logMachineOn(Object name) {
    return '$name फिर चालू';
  }

  @override
  String logMachineCheck(Object name, Object result, Object by) {
    return '$name, $result, $by';
  }

  @override
  String logOrder(Object sum, Object from) {
    return '$sum का ऑर्डर, $from';
  }

  @override
  String get wardAdd => 'वार्ड जोड़ें';

  @override
  String get wardWhich => 'नए बेड कहाँ हैं?';

  @override
  String get wardNew => 'नया वार्ड';

  @override
  String get wardName => 'वार्ड का नाम';

  @override
  String get wardTwice => 'यह वार्ड पहले से है';

  @override
  String get wardBeds => 'बेड';

  @override
  String get wardLess => 'कम बेड';

  @override
  String get wardMore => 'ज़्यादा बेड';

  @override
  String get wardFirst => 'पहले बेड का नंबर';

  @override
  String wardTaken(Object no) {
    return 'बेड $no पहले से है';
  }

  @override
  String wardRange(num n, Object from, Object to) {
    return '$n बेड, $from से $to';
  }

  @override
  String wardAdded(Object name, num n) {
    return '$name, $n बेड और';
  }

  @override
  String logWard(num n, Object name) {
    return '$name में $n नए बेड';
  }

  @override
  String logRule(Object rule, Object value) {
    return '$rule: $value माँगा';
  }

  @override
  String logSite(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {'yes': 'वेब पेज चालू', 'other': 'वेब पेज बंद'});
    return '$_temp0';
  }

  @override
  String logDaysOff(Object name) {
    return '$name की छुट्टी';
  }

  @override
  String notSent(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n चीज़ें इंटरनेट का इंतज़ार कर रही हैं',
      one: '1 चीज़ इंटरनेट का इंतज़ार कर रही है',
    );
    return '$_temp0';
  }

  @override
  String get sentAll => 'सब भेज दिया';

  @override
  String get payNeedsInternet => 'UPI और कार्ड के लिए इंटरनेट चाहिए';

  @override
  String reportNotAnswered(Object name, Object value) {
    return '$name $value, अभी जवाब बाक़ी';
  }

  @override
  String get reportAnswer => 'कदम लें';

  @override
  String get personKnown => 'वही व्यक्ति, या परिवार?';

  @override
  String get personElse => 'कोई और';

  @override
  String get seenToday => 'आज देखे गए';

  @override
  String get checkNotKnown => 'नाम पता नहीं, जाँचा नहीं गया';

  @override
  String get checkInside => 'इसमें क्या है?';

  @override
  String get checkInsideHint => 'amoxicillin';

  @override
  String checkTooMuch(Object day, Object most) {
    return 'दिन में $day, ज़्यादा से ज़्यादा $most';
  }

  @override
  String checkPerKg(Object day) {
    return 'दिन में हर किलो पर $day';
  }

  @override
  String checkPerKgMost(Object day, Object most) {
    return 'दिन में हर किलो पर $day, ज़्यादा से ज़्यादा $most';
  }

  @override
  String get checkHigh => 'दिन में बहुत ज़्यादा';

  @override
  String checkHighAsk(Object medicine) {
    return 'इतनी $medicine क्यों?';
  }

  @override
  String checkHighWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'short': 'सिर्फ़ कुछ दिन के लिए',
      'specialist': 'विशेषज्ञ ने कहा है',
      'other': 'पहले भी ली, कोई नुकसान नहीं हुआ',
    });
    return '$_temp0';
  }

  @override
  String get checkGive => 'फिर भी दें';

  @override
  String get checkDayDose => 'दिन की सबसे ज़्यादा खुराक';

  @override
  String checkInsideOf(Object name) {
    return '$name में क्या है?';
  }

  @override
  String get checkIt => 'जाँचें';

  @override
  String get checkGoOn => 'जाँचे बिना आगे बढ़ें';

  @override
  String checkTwice(Object name) {
    return '$name दो बार लिखी है';
  }

  @override
  String get checkKeepBoth => 'दोनों रखें';

  @override
  String get checkNot => 'जाँचा नहीं गया';

  @override
  String get checkClashes => 'दवाओं के आपसी टकराव';

  @override
  String checkDoseOf(Object names) {
    return '$names की खुराक';
  }

  @override
  String get orderUnit => 'इकाई';

  @override
  String orderUnitName(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'units': 'यूनिट', 'puffs': 'पफ़', 'other': '$unit'});
    return '$_temp0';
  }

  @override
  String get orderTakeBack => 'वापस लें';
}
