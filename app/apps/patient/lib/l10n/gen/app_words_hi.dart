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
  String get offlineSaved => 'ऑफ़लाइन, सहेजी हुई कॉपी';

  @override
  String get faultTitle => 'यह नहीं हो पाया';

  @override
  String get faultBody => 'गड़बड़ी हमारी ओर से है। कृपया फिर कोशिश करें।';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'कल';

  @override
  String get yesterday => 'बीता कल';

  @override
  String get tabHome => 'होम';

  @override
  String get tabRecords => 'रिकॉर्ड';

  @override
  String get tabSos => 'SOS';

  @override
  String get tabDoctors => 'डॉक्टर';

  @override
  String get tabYou => 'आप';

  @override
  String get sayTabSos => 'SOS, आपातकालीन मदद';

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
  String get homeMorning => 'सुप्रभात';

  @override
  String get homeAfternoon => 'नमस्ते';

  @override
  String get homeEvening => 'शुभ संध्या';

  @override
  String get homeNotifications => 'सूचनाएँ';

  @override
  String homeNewNotifications(int n) {
    return 'सूचनाएँ, $n नई';
  }

  @override
  String get homeDosesToday => 'आज की खुराकें';

  @override
  String get homeTake => 'लें';

  @override
  String homeDoseDue(String strength, String time) {
    return '$strength, समय $time';
  }

  @override
  String homeSayTake(String medicine, String strength, String time) {
    return '$medicine $strength लें, समय $time';
  }

  @override
  String homeSayTakeLate(String medicine, String strength, String time) {
    return '$medicine $strength लें, $time से बाकी';
  }

  @override
  String get homeUpToDate => 'सब ली हुई';

  @override
  String get homeAllDone => 'आज की सब हो गईं';

  @override
  String homeNextDose(String medicine, String time) {
    return '$medicine, $time';
  }

  @override
  String homeTakenOf(int taken, int all) {
    return '$all में से $taken ली';
  }

  @override
  String get homeNoAmount => 'खुराक दर्ज नहीं, डॉक्टर से पूछें';

  @override
  String get homeNoDoses => 'आपकी दवाएँ यहाँ दिखेंगी';

  @override
  String get homeAddMedicine => 'दवा जोड़ें';

  @override
  String get homeMyHealth => 'मेरी सेहत';

  @override
  String get homeAllMedicines => 'सभी दवाएँ';

  @override
  String homeDoseTaken(String time) {
    return '$time पर ली';
  }

  @override
  String homeDoseLate(String time) {
    return 'देर, $time';
  }

  @override
  String homeDoseLater(String time) {
    return 'समय $time';
  }

  @override
  String get homeReadAll => 'सब पढ़ा हुआ करें';

  @override
  String get homeAllRead => 'सब पढ़ लिया';

  @override
  String get homeNoNews => 'कुछ नया नहीं';

  @override
  String get homeNew => 'नया';

  @override
  String get homeEarlier => 'पहले';

  @override
  String homeNewsResult(String name) {
    return '$name आ गई';
  }

  @override
  String get homeNewsVisit => 'मुलाकात पक्की';

  @override
  String homeNewsAsked(String who) {
    return '$who रिकॉर्ड माँग रहे हैं';
  }

  @override
  String homeNewsSeen(String who) {
    return '$who ने देखा';
  }

  @override
  String get homeNewsSynced => 'रिकॉर्ड अपडेट हैं';

  @override
  String get homeNewsEmergency => 'आपातकालीन पहुँच का उपयोग';

  @override
  String homeNewsBody(String part) {
    return '$part में बदलाव';
  }

  @override
  String get homeNewsCopy => 'आपके डेटा की कॉपी तैयार है';

  @override
  String homeNewsLow(String medicine, String amount) {
    return '$medicine, $amount बची';
  }

  @override
  String homeConsentEnds(String day) {
    return 'सहमति $day तक';
  }

  @override
  String get homeActivity => 'गतिविधि';

  @override
  String get homeNoActivity => 'अभी कुछ नहीं हुआ';

  @override
  String get homeWhoSaw => 'मेरे रिकॉर्ड किसने देखे';

  @override
  String homeEventAdded(String name) {
    return '$name जोड़ी गई';
  }

  @override
  String homeEventFetched(String name) {
    return '$name मँगवाई गई';
  }

  @override
  String homeEventShared(String who) {
    return '$who के साथ साझा';
  }

  @override
  String homeEventRefill(String medicine) {
    return '$medicine रिफ़िल';
  }

  @override
  String get homeEventVisit => 'मुलाकात पक्की';

  @override
  String get homeEventTest => 'SOS जाँच';

  @override
  String get homeEventSynced => 'रिकॉर्ड अपडेट हुए';

  @override
  String get homeSearch => 'खोजें';

  @override
  String get homeSearchAll => 'रिकॉर्ड, डॉक्टर, दवाएँ';

  @override
  String get homeSearchRecords => 'अपने रिकॉर्ड खोजें';

  @override
  String get homeSearchDoctors => 'डॉक्टर या विशेषता';

  @override
  String get homeSearchMedicines => 'दवा का नाम';

  @override
  String get homeRecent => 'हाल की खोज';

  @override
  String get homeForget => 'मिटाएँ';

  @override
  String homeNothingFor(String text) {
    return '“$text” के लिए कुछ नहीं';
  }

  @override
  String get homeCheckSpelling => 'वर्तनी देखें, या दूसरा नाम आज़माएँ।';

  @override
  String get homeSearchEverywhere => 'हर जगह खोजें';

  @override
  String homeAllOf(int n) {
    return 'सभी $n';
  }

  @override
  String homeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'record': 'रिकॉर्ड',
      'doctor': 'डॉक्टर',
      'medicine': 'दवाएँ',
      'speciality': 'विशेषताएँ',
      'bodyPart': 'शरीर का नक्शा',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get homeInApp => 'ऐप में';

  @override
  String get homeBodyMap => 'शरीर का नक्शा';

  @override
  String get homeAddRecord => 'जोड़ें';

  @override
  String get homeSayAddRecord => 'रिकॉर्ड जोड़ें';

  @override
  String get homeCheckIn => 'चेक इन';

  @override
  String get homeSayCheckIn => 'काउंटर पर चेक इन करें';

  @override
  String get homeDoctors => 'डॉक्टर';

  @override
  String get homeMedicines => 'दवाएँ';

  @override
  String get homeMealPlan => 'खाने की योजना';

  @override
  String get homeNotTaking => 'अभी नहीं ले रहे';

  @override
  String homeEventReadings(int n) {
    return '$n माप जोड़े';
  }

  @override
  String get records => 'रिकॉर्ड';

  @override
  String get recordsAdd => 'रिकॉर्ड जोड़ें';

  @override
  String get recordsLoading => 'आपके रिकॉर्ड खुल रहे हैं…';

  @override
  String recordsSearch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n रिकॉर्ड में खोजें',
      one: '1 रिकॉर्ड में खोजें',
    );
    return '$_temp0';
  }

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n रिकॉर्ड', one: '1 रिकॉर्ड');
    return '$_temp0';
  }

  @override
  String get recordsBody => 'शरीर';

  @override
  String get recordsSayBody => 'शरीर, अंगों के हिसाब से रिकॉर्ड';

  @override
  String get recordsFromAbha => 'ABHA से';

  @override
  String get recordsLinkAbha => 'ABHA जोड़ें';

  @override
  String get recordsSayLinkAbha => 'ABHA जोड़ें। इससे दूसरे अस्पतालों के रिकॉर्ड आ जाते हैं';

  @override
  String get recordsNew => 'नया';

  @override
  String get recordsAll => 'सब';

  @override
  String get recordsSayAll => 'सारी गतिविधि';

  @override
  String get recordsInRange => 'सभी नतीजे सीमा में';

  @override
  String recordsSharedWith(String doctor) {
    return '$doctor देख सकते हैं';
  }

  @override
  String recordsEnds(String day) {
    return '$day को बंद';
  }

  @override
  String get recordsMore => 'और';

  @override
  String get recordsCounter => 'काउंटर पर चेक इन करें';

  @override
  String recordsSynced(String moment) {
    return 'ABDM, $moment';
  }

  @override
  String get recordsSyncing => 'ABDM से अपडेट हो रहा है…';

  @override
  String get recordsRefresh => 'अपडेट करें';

  @override
  String get recordsUpToDate => 'सब अपडेट है';

  @override
  String get recordsAbdmSilent => 'ABDM से जवाब नहीं मिला। आपके रिकॉर्ड यहीं हैं';

  @override
  String get recordsFacilitySilent => 'एक अस्पताल से जवाब नहीं मिला। बाद में फिर करें';

  @override
  String get recordsAbhaOff => 'आपका ABHA चालू नहीं है। पहले उसे चालू करें';

  @override
  String get recordsNone => 'अभी यहाँ कुछ नहीं';

  @override
  String get recordsNoneWords => 'किसी कागज़ की फ़ोटो लें और यहाँ रखें।';

  @override
  String get recordsNewest => 'हर एक का सबसे नया';

  @override
  String get recordsSomeFromAbha => 'इनमें से कुछ ABHA से आए';

  @override
  String get recordsOnlyHere => 'सिर्फ़ इसी ऐप में रखा है';

  @override
  String get recordsMenu => 'और';

  @override
  String get recordsSortAz => 'नाम के क्रम में';

  @override
  String get recordsSortNew => 'नया सबसे ऊपर';

  @override
  String get recordsShareAll => 'सब साझा करें';

  @override
  String recordsNeeds(int n) {
    return 'पर ध्यान दें';
  }

  @override
  String recordsNeedsOfThese(int n, String all) {
    return 'इन $all में से, ध्यान दें';
  }

  @override
  String recordsNeedOf(int n, String all) {
    return '$all में से $n पर ध्यान दें';
  }

  @override
  String get recordsLog => 'रीडिंग लिखें';

  @override
  String get recordsNoReadings => 'अभी कोई रीडिंग नहीं';

  @override
  String get recordsNoReadingsWords => 'एक रीडिंग लिखें या कोई मशीन जोड़ें।';

  @override
  String get recordsThisOne => 'इस पर ध्यान दें';

  @override
  String get recordsAskDoctor => 'इसका मतलब अपने डॉक्टर से पूछें।';

  @override
  String get recordsOwn => 'यह आपने खुद जोड़ा है।';

  @override
  String get recordsBlank => 'खाली';

  @override
  String get recordsCorrected => 'आपने सुधारा';

  @override
  String get recordsLeftBlank => 'आपने खाली छोड़ा';

  @override
  String get recordsNotChecked => 'जाँचा नहीं';

  @override
  String recordsSayRange(String low, String high) {
    return 'सीमा $low से $high';
  }

  @override
  String recordsSayUpTo(String high) {
    return 'सीमा $high तक';
  }

  @override
  String recordsSayFrom(String low) {
    return 'सीमा $low से';
  }

  @override
  String recordsLabRange(String range) {
    return 'लैब की सीमा: $range';
  }

  @override
  String get recordsDetails => 'विवरण';

  @override
  String get recordsReviewedBy => 'किसने देखा';

  @override
  String get recordsReference => 'लैब का नंबर';

  @override
  String get recordsAlsoOnPaper => 'कागज़ पर यह भी है';

  @override
  String get recordsPatient => 'मरीज़';

  @override
  String get recordsNote => 'नोट';

  @override
  String get recordsShareDoctor => 'डॉक्टर से साझा करें';

  @override
  String get recordsPdf => 'PDF डाउनलोड करें';

  @override
  String get recordsSpecialist => 'विशेषज्ञ से बात करें';

  @override
  String get recordsOriginal => 'पूरा कागज़';

  @override
  String get recordsNoOriginal => 'इसका कोई कागज़ नहीं रखा है';

  @override
  String recordsAlert(String alert) {
    String _temp0 = intl.Intl.selectLogic(alert, {'alert': 'सावधान', 'other': 'ध्यान रखें'});
    return '$_temp0';
  }

  @override
  String recordsShareWhat(String what) {
    return '$what साझा करें';
  }

  @override
  String get recordsShareNothing => 'साझा करने को कुछ नहीं';

  @override
  String get recordsShareNoDoctor => 'साझा करने के लिए कोई डॉक्टर नहीं';

  @override
  String get recordsShareNoDoctorWords => 'मुलाकात बुक करें। फिर आपके डॉक्टर यहाँ दिखेंगे।';

  @override
  String get recordsFindDoctor => 'डॉक्टर खोजें';

  @override
  String get recordsYou => 'आप';

  @override
  String recordsSayWay(String doctor, String speciality, String hospital) {
    return 'आपसे $doctor, $speciality, $hospital तक। वे सिर्फ़ देख सकते हैं, डाउनलोड या बदल नहीं सकते। अभी कुछ साझा नहीं हुआ';
  }

  @override
  String recordsKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'मुलाकात का नोट',
      'diagnosticReport': 'जाँच रिपोर्ट',
      'prescription': 'पर्चा',
      'dischargeSummary': 'अस्पताल का कागज़',
      'immunization': 'टीके का रिकॉर्ड',
      'invoice': 'बिल',
      'wellness': 'सेहत का रिकॉर्ड',
      'other': 'सेहत का कागज़',
    });
    return '$_temp0';
  }

  @override
  String recordsAnd(String a, String b) {
    return '$a और $b';
  }

  @override
  String recordsShareDay(String kinds, String day) {
    return '$day के रिकॉर्ड: हर $kinds';
  }

  @override
  String recordsShareDays(String kinds, String from, String to) {
    return '$from से $to तक के रिकॉर्ड: हर $kinds';
  }

  @override
  String get recordsShareUndated => 'जिस पर तारीख नहीं, वह आज का माना जाता है।';

  @override
  String get recordsShareMind => 'इन दिनों के मन की सेहत के नोट भी इसमें हैं।';

  @override
  String get recordsShareWith => 'किससे साझा करें';

  @override
  String get recordsAccessEnds => 'कब बंद होगा';

  @override
  String recordsLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {'oneDay': '24 घंटे', 'sevenDays': '7 दिन', 'other': '30 दिन'});
    return '$_temp0';
  }

  @override
  String get recordsViewOnly => 'सिर्फ़ देखें';

  @override
  String get recordsStopAnyTime => 'कभी भी रोकें';

  @override
  String recordsShareFor(String length) {
    return '$length के लिए साझा करें';
  }

  @override
  String get recordsSharing => 'साझा हो रहा है…';

  @override
  String get recordsShareWarn => 'जो देख लिया, वह वापस नहीं हो सकता';

  @override
  String recordsShared(String doctor, String length) {
    return '$doctor इसे $length देख सकते हैं';
  }

  @override
  String get recordsView => 'देखें';

  @override
  String get recordsShareOffline => 'आप ऑफ़लाइन हैं। कुछ साझा नहीं हुआ';

  @override
  String get recordsShareUnsure => 'जवाब नहीं आया। फिर दबाएँ, एक ही बार साझा होगा';

  @override
  String get recordsShareNotVerified => 'इस डॉक्टर की जाँच नहीं हो सकी। कुछ साझा नहीं हुआ';

  @override
  String get recordsCamera => 'कैमरा';

  @override
  String get recordsSayCamera => 'कैमरा, कागज़ की फ़ोटो लें';

  @override
  String get recordsPhotos => 'फ़ोटो';

  @override
  String get recordsFile => 'फ़ाइल';

  @override
  String get recordsPlace => 'अस्पताल या लैब';

  @override
  String get recordsSayPlace => 'अस्पताल या लैब, आपकी ABHA सहमति से';

  @override
  String get recordsAppleHealth => 'Apple Health';

  @override
  String get recordsHealthConnect => 'Health Connect';

  @override
  String get recordsYouCheck => 'सहेजने से पहले आप खुद जाँचते हैं।';

  @override
  String get recordsLimits => 'JPG, PNG, HEIC, PDF. 20 पन्ने, 25 MB तक';

  @override
  String get recordsCameraOff => 'कैमरा बंद है';

  @override
  String get recordsCameraWhy => 'यह सिर्फ़ आपके कागज़ों की फ़ोटो के लिए है। सहेजने से पहले आप हर एक जाँचते हैं।';

  @override
  String get recordsHealthOff => 'सेहत का डेटा पढ़ना बंद है';

  @override
  String get recordsHealthWhy => 'अनुमति दें, फिर वाइटल्स, कदम और नींद अपने आप आते हैं।';

  @override
  String get recordsSettings => 'सेटिंग खोलें';

  @override
  String get recordsPhotoInstead => 'इसके बजाय फ़ोटो चुनें';

  @override
  String get recordsTypeInstead => 'रीडिंग खुद लिखें';

  @override
  String get recordsStillOff => 'अब भी बंद है। पहले सेटिंग में अनुमति दें';

  @override
  String recordsLastSync(String day) {
    return 'पिछला अपडेट: $day';
  }

  @override
  String get recordsNoSync => 'अभी अपडेट नहीं हुआ';

  @override
  String get recordsWithConsent => 'सिर्फ़ आपकी ABHA सहमति से';

  @override
  String get recordsFindAnother => 'कोई और खोजें';

  @override
  String get recordsNoPlace => 'अभी कोई अस्पताल नहीं जुड़ा';

  @override
  String get recordsNoPlaceWords => 'ABHA से उनकी रिपोर्ट अपने आप यहाँ आती हैं।';

  @override
  String get recordsUploading => 'भेज रहे हैं';

  @override
  String get recordsReading => 'पढ़ रहे हैं';

  @override
  String get recordsStopped => 'रुक गया';

  @override
  String recordsSayWait(String what, String percent) {
    return '$what, $percent प्रतिशत';
  }

  @override
  String recordsPages(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n पन्ने', one: '1 पन्ना');
    return '$_temp0';
  }

  @override
  String get recordsNotSaved => 'अभी कुछ नहीं सहेजा';

  @override
  String get recordsCancelled => 'रद्द किया। कुछ नहीं सहेजा';

  @override
  String get recordsLeft => 'कुछ नहीं सहेजा';

  @override
  String get recordsUploadStopped => 'भेजना रुक गया';

  @override
  String get recordsUploadStoppedWords => 'फ़ाइल आपके फ़ोन में ही है। फिर कोशिश करने से दूसरी कॉपी नहीं बनती।';

  @override
  String get recordsFileRefused => 'यह फ़ाइल नहीं ली जा सकती';

  @override
  String get recordsWrongType => 'यह JPG, PNG, HEIC या PDF होनी चाहिए।';

  @override
  String get recordsTooLarge => 'यह 25 MB से बड़ी है।';

  @override
  String get recordsTooManyPages => 'इसमें 20 से ज़्यादा पन्ने हैं।';

  @override
  String get recordsPickAnother => 'दूसरी चुनें';

  @override
  String get recordsUnread => 'हम इसे पढ़ नहीं सके';

  @override
  String get recordsUnreadWords => 'शायद फ़ोटो साफ़ नहीं है। फिर कोशिश करें, या अच्छी रोशनी में फ़ोटो लें।';

  @override
  String get recordsAsPaper => 'सिर्फ़ मूल कागज़ सहेजें';

  @override
  String recordsAsking(String name) {
    return '$name से पूछ रहे हैं';
  }

  @override
  String recordsSayFetch(String name, String what) {
    return '$name से आप तक। $what';
  }

  @override
  String recordsNoAnswer(String name) {
    return '$name से जवाब नहीं मिला';
  }

  @override
  String get recordsNoAnswerWords => 'कुछ नहीं बदला। बाद में फिर कोशिश करें।';

  @override
  String get recordsCheckTitle => 'जाँचें और सहेजें';

  @override
  String recordsPleaseCheck(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'कृपया $n मान जाँचें',
      one: 'कृपया 1 मान जाँचें',
    );
    return '$_temp0';
  }

  @override
  String get recordsIsItRight => 'क्या यह सही है?';

  @override
  String recordsOr(String a, String b) {
    return '$a या $b?';
  }

  @override
  String get recordsNotRead => 'पढ़ा नहीं जा सका';

  @override
  String get recordsTwin => 'पहले से आपके रिकॉर्ड में है?';

  @override
  String get recordsLook => 'देखें';

  @override
  String get recordsTwinSub => 'इसे सहेजने पर दोनों रहेंगे।';

  @override
  String get recordsOpenSaved => 'सहेजा हुआ खोलें';

  @override
  String get recordsKeepBoth => 'दोनों रखें';

  @override
  String get recordsReadClearly => 'साफ़ पढ़ा गया';

  @override
  String get recordsOnPaper => 'कागज़ पर';

  @override
  String get recordsCheckedByYou => 'आपने जाँचा';

  @override
  String get recordsSavedWith => 'इसके साथ सहेजेंगे';

  @override
  String get recordsTheOriginal => 'मूल कागज़';

  @override
  String get recordsUnchanged => 'बिना बदलाव रहेगा';

  @override
  String get recordsSuggested => 'सुझाव';

  @override
  String get recordsYourChoice => 'आपकी पसंद';

  @override
  String get recordsChoose => 'चुनें कि यह कहाँ रहे';

  @override
  String get recordsSaveUnder => 'कहाँ सहेजें';

  @override
  String get recordsSaveUnderSub => 'इससे कागज़ नहीं बदलता';

  @override
  String get recordsSave => 'मेरे रिकॉर्ड में सहेजें';

  @override
  String recordsSaveOpen(String n) {
    return 'सहेजें, $n नहीं जाँचे';
  }

  @override
  String get recordsSaving => 'सहेज रहे हैं…';

  @override
  String get recordsDraftsNote => 'बिना जाँचे मान ड्राफ़्ट रहेंगे, स्कोर में नहीं';

  @override
  String recordsFieldKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'title': 'किस्म',
      'issuer': 'लैब या क्लिनिक',
      'day': 'तारीख',
      'patient': 'मरीज़',
      'note': 'डॉक्टर का नोट',
      'other': 'मान',
    });
    return '$_temp0';
  }

  @override
  String recordsSayPlease(String what) {
    return '$what। कृपया जाँचें';
  }

  @override
  String recordsPage(String page) {
    return 'पन्ना $page';
  }

  @override
  String recordsWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'blurry': 'यह धुंधला है।',
      'handwriting': 'लिखावट पढ़ी नहीं जा सकी।',
      'other': 'हमें पक्का नहीं है।',
    });
    return '$_temp0';
  }

  @override
  String recordsCouldBe(String a, String b) {
    return 'यह $a या $b हो सकता है।';
  }

  @override
  String recordsWeRead(String value) {
    return 'हमने $value पढ़ा।';
  }

  @override
  String get recordsWhichOne => 'कागज़ पर कौन सा है?';

  @override
  String get recordsValue => 'मान';

  @override
  String recordsValueIn(String unit) {
    return 'मान, $unit में';
  }

  @override
  String get recordsAsOnPaper => 'ठीक जैसा कागज़ पर है। न पढ़ पाएँ तो खाली छोड़ें।';

  @override
  String get recordsCorrect => 'यह सही है';

  @override
  String get recordsCorrection => 'सुधार सहेजें';

  @override
  String get recordsLeaveBlank => 'खाली छोड़ें';

  @override
  String get recordsSeeOriginal => 'मूल कागज़ देखें';

  @override
  String get recordsNotADay => 'यह तारीख नहीं है। एक चुनें';

  @override
  String get recordsAhead => 'वह दिन अभी आना है';

  @override
  String get recordsDiscard => 'हटाएँ';

  @override
  String get recordsDiscardAsk => 'बिना सहेजे जाएँ?';

  @override
  String get recordsDiscardSub => 'आपने जो जाँचा, वह चला जाएगा।';

  @override
  String get recordsStay => 'जाँचते रहें';

  @override
  String get recordsDiscarded => 'हटा दिया। कुछ नहीं सहेजा';

  @override
  String get recordsSaved => 'सहेज लिया';

  @override
  String recordsSavedWhere(String title, String category) {
    return '$title, मूल कागज़ के साथ, यहाँ है: $category.';
  }

  @override
  String get recordsPaperSaved => 'मूल कागज़ सहेज लिया';

  @override
  String recordsPaperSavedWhere(String category) {
    return 'यह सिर्फ़ कागज़ के रूप में यहाँ है: $category. आपके स्कोर नहीं बदलते।';
  }

  @override
  String recordsDrafts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मान अभी ड्राफ़्ट हैं',
      one: '1 मान अभी ड्राफ़्ट है',
    );
    return '$_temp0';
  }

  @override
  String recordsCameIn(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$name से $n नए रिकॉर्ड आए।',
      one: '$name से 1 नया रिकॉर्ड आया।',
      zero: '$name से कुछ नया नहीं है।',
    );
    return '$_temp0';
  }

  @override
  String get recordsSeeRecord => 'रिकॉर्ड देखें';

  @override
  String get recordsSeeRecords => 'रिकॉर्ड देखें';

  @override
  String get recordsDone => 'हो गया';

  @override
  String get recordsBodyMap => 'शरीर का नक्शा';

  @override
  String get recordsFigure => 'शरीर, सामने से। एक हिस्सा चुनें';

  @override
  String get recordsAllParts => 'शरीर के सब हिस्से';

  @override
  String get recordsPartsHint => 'दिल, sleep, cholesterol';

  @override
  String get recordsWatch => 'इस पर नज़र रखें';

  @override
  String get recordsWatchList => 'इन पर नज़र रखें';

  @override
  String get recordsNothingFound => 'कुछ अलग नहीं दिखा';

  @override
  String recordsAskAbout(String values) {
    return 'डॉक्टर से पूछें: $values.';
  }

  @override
  String get recordsLookAt => 'ध्यान दें';

  @override
  String get recordsRest => 'बाकी';

  @override
  String recordsAllOf(String n) {
    return 'सभी $n';
  }

  @override
  String recordsNoPart(String typed) {
    return '“$typed” के लिए कुछ नहीं';
  }

  @override
  String get recordsClearSearch => 'खोज हटाएँ';

  @override
  String recordsSayPart(String part, String score, String state) {
    return '$part, 100 में से $score, $state';
  }

  @override
  String get recordsScoresNote =>
      'स्कोर आपकी जाँचों और कागज़ों से बनते हैं। ये बीमारी की पहचान नहीं हैं। कुछ करने से पहले डॉक्टर से बात करें।';

  @override
  String get recordsScoreNote => 'स्कोर बीमारी की पहचान नहीं है। कुछ करने से पहले डॉक्टर से पूछें।';

  @override
  String get recordsNoScores => 'अभी कोई स्कोर नहीं';

  @override
  String get recordsNoScoresWords => 'ये आपकी लैब रिपोर्ट से बनते हैं।';

  @override
  String get recordsOf100 => '100 में से';

  @override
  String get recordsBehind => 'रिकॉर्ड';

  @override
  String get recordsAllTests => 'सभी जाँचें';

  @override
  String get recordsTrack => 'इसे ट्रैक करें';

  @override
  String get recordsTrackStop => 'ट्रैक करना बंद करें';

  @override
  String recordsTracked(String part) {
    return '$part ट्रैक हो रहा है';
  }

  @override
  String recordsTrackEnded(String part) {
    return '$part को ट्रैक करना बंद';
  }

  @override
  String get recordsShareSummary => 'सारांश साझा करें';

  @override
  String recordsPartSummary(String part) {
    return '$part का सारांश';
  }

  @override
  String medicineUnit(String unit, num n) {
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
  String medicineForm(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'गोली',
      'capsule': 'कैप्सूल',
      'syrup': 'सिरप',
      'suspension': 'सस्पेंशन',
      'lozenge': 'चूसने की गोली',
      'sublingual': 'जीभ के नीचे की गोली',
      'nasalSpray': 'नाक का स्प्रे',
      'eyeDrops': 'आँखों की दवा',
      'earDrops': 'कान की दवा',
      'suppository': 'सपोसिटरी',
      'cream': 'क्रीम',
      'ointment': 'मरहम',
      'gel': 'जेल',
      'patch': 'पैच',
      'inhaler': 'इनहेलर',
      'nebulizer': 'नेबुलाइज़र',
      'injection': 'इंजेक्शन',
      'ivDrip': 'ड्रिप',
      'other': '$form',
    });
    return '$_temp0';
  }

  @override
  String medicineRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'oral': 'मुँह से',
      'sublingual': 'जीभ के नीचे',
      'nasal': 'नाक में',
      'ophthalmic': 'आँख में',
      'ophthalmicboth': 'दोनों आँखें',
      'ophthalmicleft': 'बाईं आँख',
      'ophthalmicright': 'दाईं आँख',
      'otic': 'कान में',
      'oticboth': 'दोनों कान',
      'oticleft': 'बायाँ कान',
      'oticright': 'दायाँ कान',
      'rectal': 'मलाशय में',
      'vaginal': 'योनि में',
      'topical': 'त्वचा पर',
      'transdermal': 'त्वचा पर',
      'inhaled': 'साँस से',
      'subcutaneous': 'त्वचा के नीचे',
      'intramuscular': 'मांसपेशी में',
      'intravenous': 'नस में',
      'other': '$route',
    });
    return '$_temp0';
  }

  @override
  String medicineDevice(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'dropperBottle': 'ड्रॉपर बोतल',
      'meteredDoseInhaler': 'इनहेलर',
      'meteredDoseInhalerWithSpacer': 'इनहेलर और स्पेसर',
      'dryPowderInhaler': 'पाउडर इनहेलर',
      'prefilledPen': 'पेन',
      'vialAndSyringe': 'शीशी और सिरिंज',
      'other': '$device',
    });
    return '$_temp0';
  }

  @override
  String medicineFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'anyTime': 'कभी भी',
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
  String get notRecorded => 'दर्ज नहीं';

  @override
  String doseTitle(String medicine, String person) {
    return '$medicine, $person के लिए';
  }

  @override
  String get doseAmount => 'मात्रा';

  @override
  String get doseStrength => 'ताकत';

  @override
  String get doseHow => 'कैसे';

  @override
  String get doseDue => 'समय';

  @override
  String get doseTook => 'मैंने ले ली';

  @override
  String get doseTakenAt => 'कब ली';

  @override
  String get doseAhead => 'यह समय अभी नहीं आया';

  @override
  String doseAlready(String time) {
    return 'आपने आज $time पर यह ली थी।';
  }

  @override
  String get doseStop => 'यह खुराक अभी दर्ज नहीं हो सकती';

  @override
  String get doseStopWhy => 'जो कमी है, अपने डॉक्टर से भरवाएँ। हम खुराक का अंदाज़ा नहीं लगाते।';

  @override
  String get doseTaken => 'ले ली';

  @override
  String get aboveTarget => 'लक्ष्य से ज़्यादा';

  @override
  String get belowTarget => 'लक्ष्य से कम';

  @override
  String daysOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन पहले', one: '1 दिन पहले');
    return '$_temp0';
  }

  @override
  String get notMeasuredYet => 'अभी नहीं';

  @override
  String visitHow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'वीडियो',
      'voice': 'फ़ोन पर',
      'inPerson': 'क्लिनिक में',
      'chat': 'चैट',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get older => 'पुराने';

  @override
  String get visit => 'मुलाकात';

  @override
  String get emergencyRequest => 'SOS';

  @override
  String get order => 'ऑर्डर';

  @override
  String get consent => 'सहमति';

  @override
  String speciality(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य चिकित्सा',
      'dentistry': 'दंत चिकित्सा',
      'dermatology': 'त्वचा रोग',
      'pediatrics': 'बाल रोग',
      'cardiology': 'हृदय रोग',
      'orthopedics': 'हड्डी रोग',
      'ent': 'ENT',
      'ophthalmology': 'नेत्र रोग',
      'psychiatry': 'मनोरोग',
      'gastroenterology': 'पाचन रोग',
      'pulmonology': 'फेफड़ा रोग',
      'neurology': 'तंत्रिका रोग',
      'endocrinology': 'हार्मोन रोग',
      'nutrition': 'पोषण',
      'physiotherapy': 'फिजियोथेरेपी',
      'general_surgery': 'सामान्य सर्जरी',
      'nephrology': 'गुर्दा रोग',
      'allergy': 'एलर्जी',
      'rheumatology': 'गठिया रोग',
      'hepatology': 'यकृत रोग',
      'oncology': 'कैंसर रोग',
      'hematology': 'रक्त रोग',
      'immunology': 'प्रतिरक्षा रोग',
      'radiology': 'रेडियोलॉजी',
      'pathology': 'पैथोलॉजी',
      'anaesthesiology': 'निश्चेतना',
      'vascular': 'नाड़ी रोग',
      'neurosurgery': 'न्यूरोसर्जरी',
      'speech_therapy': 'वाक् चिकित्सा',
      'geriatrics': 'वृद्ध चिकित्सा',
      'emergency': 'आपातकाल',
      'pharmacy': 'फार्मेसी',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityPlain(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य सेहत',
      'dentistry': 'दाँत और मसूड़े',
      'dermatology': 'त्वचा, बाल और नाखून',
      'pediatrics': 'बच्चे',
      'cardiology': 'दिल',
      'orthopedics': 'हड्डियाँ और जोड़',
      'ent': 'कान, नाक और गला',
      'ophthalmology': 'आँखें',
      'psychiatry': 'मन और मूड',
      'gastroenterology': 'पेट और आँत',
      'pulmonology': 'फेफड़े',
      'neurology': 'दिमाग और नसें',
      'endocrinology': 'शुगर और हार्मोन',
      'nutrition': 'खाना और डाइट',
      'physiotherapy': 'हरकत और मांसपेशियाँ',
      'general_surgery': 'ऑपरेशन',
      'nephrology': 'गुर्दे',
      'allergy': 'एलर्जी',
      'rheumatology': 'गठिया',
      'hepatology': 'लिवर',
      'oncology': 'कैंसर',
      'hematology': 'खून',
      'immunology': 'रोग से लड़ने की ताकत',
      'radiology': 'स्कैन और एक्स-रे',
      'pathology': 'लैब जाँच',
      'anaesthesiology': 'बेहोशी की दवा',
      'vascular': 'खून की नसें',
      'neurosurgery': 'दिमाग और रीढ़ की सर्जरी',
      'speech_therapy': 'बोली और आवाज़',
      'geriatrics': 'बुज़ुर्ग',
      'emergency': 'आपातकाल',
      'pharmacy': 'फार्मेसी',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String bodyPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'brain': 'दिमाग',
      'heart': 'दिल',
      'lungs': 'फेफड़े',
      'liver': 'लिवर',
      'digestion': 'पाचन',
      'kidneys': 'गुर्दे',
      'vision': 'नज़र',
      'nerves': 'नसें',
      'circulation': 'रक्त संचार',
      'skeleton': 'कंकाल',
      'immuneSystem': 'रोग प्रतिरोध',
      'hearing': 'सुनना',
      'stomach': 'पेट',
      'gallbladder': 'पित्त की थैली',
      'hormones': 'हार्मोन',
      'smell': 'सूँघना',
      'taste': 'स्वाद',
      'metabolism': 'चयापचय',
      'muscles': 'मांसपेशियाँ',
      'arteries': 'धमनियाँ',
      'joints': 'जोड़',
      'larynx': 'स्वर यंत्र',
      'mouth': 'जबड़ा और मुँह',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String recordGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'tests': 'जाँचें',
      'medicines': 'दवाएँ',
      'visits': 'मुलाकातें',
      'stays': 'भर्ती',
      'vaccines': 'टीके',
      'wellness': 'सेहत',
      'papers': 'कागज़ात',
      'keptInApp': 'इसी ऐप में',
      'other': '$group',
    });
    return '$_temp0';
  }

  @override
  String recordCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'लैब रिपोर्ट',
      'imaging': 'स्कैन और एक्स-रे',
      'biopsies': 'बायोप्सी रिपोर्ट',
      'prescriptions': 'पर्चे',
      'visitNotes': 'डॉक्टर के नोट',
      'dischargeSummaries': 'डिस्चार्ज सारांश',
      'admissions': 'भर्ती के फ़ॉर्म',
      'surgeries': 'ऑपरेशन के नोट',
      'vaccinations': 'टीकों का रिकॉर्ड',
      'vitals': 'वाइटल्स',
      'mentalHealth': 'मन की सेहत के नोट',
      'therapy': 'थेरेपी के नोट',
      'dentalAndVision': 'दाँत और आँखें',
      'allergies': 'एलर्जी',
      'familyHistory': 'परिवार की बीमारियाँ',
      'insurance': 'बीमा और बिल',
      'emergencyContacts': 'आपात संपर्क',
      'directives': 'पहले से लिखी इच्छाएँ',
      'consentForms': 'सहमति फ़ॉर्म',
      'selfTracking': 'खुद का हिसाब',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordCategoryShort(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'लैब',
      'imaging': 'स्कैन',
      'biopsies': 'बायोप्सी',
      'prescriptions': 'दवाएँ',
      'visitNotes': 'नोट',
      'dischargeSummaries': 'डिस्चार्ज',
      'admissions': 'भर्ती',
      'surgeries': 'ऑपरेशन',
      'vaccinations': 'टीके',
      'vitals': 'वाइटल्स',
      'mentalHealth': 'मन की सेहत',
      'therapy': 'थेरेपी',
      'dentalAndVision': 'दाँत और आँखें',
      'allergies': 'एलर्जी',
      'familyHistory': 'परिवार',
      'insurance': 'बीमा',
      'emergencyContacts': 'आपात संपर्क',
      'directives': 'इच्छाएँ',
      'consentForms': 'सहमति',
      'selfTracking': 'हिसाब',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'onFile': 'दर्ज है',
      'signed': 'हस्ताक्षर है',
      'active': 'जारी है',
      'ended': 'खत्म हुआ',
      'originalOnly': 'सिर्फ़ मूल कागज़',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String resultFlag(String flag) {
    String _temp0 = intl.Intl.selectLogic(flag, {
      'normal': 'सीमा में',
      'negative': 'नेगेटिव',
      'benign': 'बिनाइन',
      'borderline': 'बॉर्डरलाइन',
      'low': 'कम',
      'high': 'ज़्यादा',
      'positive': 'पॉज़िटिव',
      'abnormal': 'सीमा से बाहर',
      'critical': 'गंभीर',
      'pending': 'रिपोर्ट बाकी',
      'notReviewed': 'डॉक्टर ने नहीं देखा',
      'other': '$flag',
    });
    return '$_temp0';
  }

  @override
  String recordResults(String flag, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे बॉर्डरलाइन',
      one: '1 नतीजा बॉर्डरलाइन',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे कम', one: '1 नतीजा कम');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे ज़्यादा', one: '1 नतीजा ज़्यादा');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे पॉज़िटिव', one: '1 नतीजा पॉज़िटिव');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे सीमा से बाहर',
      one: '1 नतीजा सीमा से बाहर',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे गंभीर', one: '1 नतीजा गंभीर');
    String _temp6 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे बाकी', one: '1 नतीजा बाकी');
    String _temp7 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे डॉक्टर ने नहीं देखे',
      one: '1 नतीजा डॉक्टर ने नहीं देखा',
    );
    String _temp8 = intl.Intl.selectLogic(flag, {
      'borderline': '$_temp0',
      'low': '$_temp1',
      'high': '$_temp2',
      'positive': '$_temp3',
      'abnormal': '$_temp4',
      'critical': '$_temp5',
      'pending': '$_temp6',
      'other': '$_temp7',
    });
    return '$_temp8';
  }

  @override
  String recordsNeedLook(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n पर ध्यान दें', one: '1 पर ध्यान दें');
    return '$_temp0';
  }

  @override
  String recordNextDue(String date) {
    return 'अगला $date को';
  }

  @override
  String recordWasDue(String date) {
    return '$date को होना था';
  }
}
