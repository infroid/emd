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
  String get helpTitle => 'मदद';

  @override
  String get helpSearch => 'सवाल खोजें';

  @override
  String helpTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'आपात स्थिति',
      'records': 'रिकॉर्ड',
      'visits': 'मुलाकातें',
      'other': 'खाता',
    });
    return '$_temp0';
  }

  @override
  String get helpEmergency => 'आपात स्थिति में 112 पर कॉल करें। जब तक कोई सेवा जवाब न दे, मदद पक्की नहीं है।';

  @override
  String get helpCall112 => '112 पर कॉल करें';

  @override
  String get helpNone => 'यहाँ अभी कोई जवाब नहीं';

  @override
  String get helpNoneWhy => 'हमसे चैट करें।';

  @override
  String get helpNotFound => 'कोई जवाब नहीं मिला';

  @override
  String get helpNotFoundWhy => 'दूसरा शब्द लिखें, या हमसे चैट करें।';

  @override
  String get helpClear => 'खोज हटाएँ';

  @override
  String get helpReachUs => 'हमसे संपर्क';

  @override
  String get helpAskCall => 'कॉल मँगाएँ';

  @override
  String get helpSayAskCall => 'अपने खाते के नंबर पर कॉल मँगाएँ';

  @override
  String get helpAbdm => 'ABDM हेल्पलाइन';

  @override
  String get helpAbdmFree => '14477, मुफ़्त';

  @override
  String get helpSayAbdm => 'ABDM हेल्पलाइन, 14477, मुफ़्त, ABHA और KYC की दिक्कत के लिए';

  @override
  String get helpComplaint => 'शिकायत';

  @override
  String helpDays(int n) {
    return '$n दिन';
  }

  @override
  String helpSayComplaint(int n) {
    return 'शिकायत अधिकारी से शिकायत, $n दिनों में जवाब';
  }

  @override
  String get helpChat => 'हमसे चैट करें';

  @override
  String helpCallAsked(String end) {
    return 'हम $end वाले नंबर पर कॉल करेंगे';
  }

  @override
  String get helpCallAlready => 'आप पहले ही कह चुके हैं। हम कॉल करेंगे।';

  @override
  String get helpNoPhone => 'पहले अपनी जानकारी में नंबर जोड़ें';

  @override
  String get helpCare => 'EMD Care';

  @override
  String helpHello(String name) {
    return 'नमस्ते $name। आज हम क्या मदद करें?';
  }

  @override
  String get helpHelloAny => 'नमस्ते। आज हम क्या मदद करें?';

  @override
  String helpAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'यह SOS के बारे में है।',
      'records': 'यह आपके रिकॉर्ड के बारे में है।',
      'visit': 'यह आपकी मुलाकात के बारे में है।',
      'payment': 'यह आपके भुगतान के बारे में है।',
      'order': 'यह आपके ऑर्डर के बारे में है।',
      'recordAccess': 'यह इस बारे में है कि आपके रिकॉर्ड किसने देखे।',
      'consentRequest': 'यह सहमति के अनुरोध के बारे में है।',
      'other': 'बताएँ, क्या हुआ।',
    });
    return '$_temp0';
  }

  @override
  String get helpTopics => 'विषय';

  @override
  String helpTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'SOS और आपात स्थिति',
      'records': 'रिकॉर्ड और ABHA',
      'visit': 'मुलाकात',
      'payment': 'भुगतान',
      'order': 'दवा का ऑर्डर',
      'recordAccess': 'किसी ने मेरे रिकॉर्ड देखे',
      'consentRequest': 'सहमति का अनुरोध',
      'other': 'कुछ और',
    });
    return '$_temp0';
  }

  @override
  String helpAutomatic(String time) {
    return '$time, अपने आप भेजा जवाब';
  }

  @override
  String get helpYou => 'आप';

  @override
  String get helpMessage => 'आपका संदेश';

  @override
  String get helpSend => 'भेजें';

  @override
  String get helpSending => 'भेज रहे हैं…';

  @override
  String get helpAttach => 'फ़ाइल जोड़ें';

  @override
  String get helpTooLong => 'यह बहुत लंबा है। इसे हिस्सों में भेजें।';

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
  String get insuranceTitle => 'बीमा';

  @override
  String insuranceAmount(String unit, String n) {
    String _temp0 = intl.Intl.selectLogic(unit, {'lakh': '$n लाख', 'crore': '$n करोड़', 'other': '$n'});
    return '$_temp0';
  }

  @override
  String insuranceLeft(String cover) {
    return '$cover में से बाकी';
  }

  @override
  String insuranceSayLeft(String left, String cover) {
    return '$cover के कवर में से $left बाकी';
  }

  @override
  String insuranceUsed(String used, String day) {
    return '$used इस्तेमाल, $day को नया होगा';
  }

  @override
  String insuranceEnded(String day) {
    return 'यह पॉलिसी $day को खत्म हो गई';
  }

  @override
  String get insuranceEndedDo => 'इसे नया कराने के लिए बीमा कंपनी से बात करें।';

  @override
  String get insurancePolicy => 'पॉलिसी';

  @override
  String get insuranceNone => 'यहाँ अभी कोई बीमा नहीं';

  @override
  String get insuranceNoneDo => 'इसे जोड़ने में हमारी टीम मदद करेगी।';

  @override
  String get insuranceAskUs => 'हमसे चैट करें';

  @override
  String get insuranceClaims => 'क्लेम';

  @override
  String insuranceNeedYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n में आपकी ज़रूरत है',
      one: '1 में आपकी ज़रूरत है',
    );
    return '$_temp0';
  }

  @override
  String insuranceThisYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'इस साल $n', zero: 'इस साल कोई नहीं');
    return '$_temp0';
  }

  @override
  String get insuranceMedicines => 'दवाएँ';

  @override
  String insuranceTiers(int from, int to) {
    return 'कवर में: श्रेणी $from से $to';
  }

  @override
  String insuranceTierList(String tiers) {
    return 'कवर में: श्रेणी $tiers';
  }

  @override
  String get insuranceNoTiers => 'कवर में नहीं';

  @override
  String get insuranceCashless => 'यहाँ कैशलेस';

  @override
  String insuranceAll(int n) {
    return 'सभी $n';
  }

  @override
  String get insuranceShowCard => 'मेरा कार्ड दिखाएँ';

  @override
  String get insuranceMember => 'सदस्य नंबर';

  @override
  String insuranceGroup(String number) {
    return 'ग्रुप $number';
  }

  @override
  String get insuranceDownload => 'कार्ड डाउनलोड करें';

  @override
  String insuranceClaimed(String sum) {
    return 'इस साल $sum';
  }

  @override
  String insuranceStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'inReview': 'जाँच चल रही है',
      'documentsNeeded': 'आपको कुछ करना है',
      'approved': 'मंज़ूर, पैसा अभी नहीं आया',
      'settled': 'भुगतान हो गया',
      'rejected': 'नामंज़ूर',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNoAmount => 'रकम अभी पता नहीं';

  @override
  String insuranceAsked(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'बीमा कंपनी ने पर्चा माँगा है',
      'bill': 'बीमा कंपनी ने बिल माँगा है',
      'dischargeSummary': 'बीमा कंपनी ने डिस्चार्ज समरी माँगी है',
      'testReport': 'बीमा कंपनी ने जाँच रिपोर्ट माँगी है',
      'other': 'बीमा कंपनी ने एक कागज़ माँगा है',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepDone(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'preApprovalRequested': 'मंज़ूरी माँगी गई',
      'submitted': 'क्लेम भेजा गया',
      'documentsAsked': 'बीमा कंपनी ने कागज़ माँगा',
      'documentsSent': 'कागज़ भेजा गया',
      'documentsVerified': 'कागज़ जाँचे गए',
      'payoutReviewed': 'भुगतान जाँचा गया',
      'approved': 'बीमा कंपनी ने मंज़ूर किया',
      'rejected': 'बीमा कंपनी ने नामंज़ूर किया',
      'settled': 'भुगतान हो गया',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepOpen(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'documentsSent': 'आपके कागज़ का इंतज़ार',
      'documentsVerified': 'बीमा कंपनी कागज़ जाँच रही है',
      'payoutReviewed': 'बीमा कंपनी भुगतान जाँच रही है',
      'approved': 'बीमा कंपनी की मंज़ूरी का इंतज़ार',
      'settled': 'भुगतान का इंतज़ार',
      'other': 'बीमा कंपनी के जवाब का इंतज़ार',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNow => 'अभी';

  @override
  String get insuranceStands => 'क्लेम कहाँ तक पहुँचा';

  @override
  String get insuranceSteps => 'सभी कदम और जानकारी';

  @override
  String get insuranceReference => 'नंबर';

  @override
  String get insuranceKindOf => 'प्रकार';

  @override
  String insuranceKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'cashless': 'कैशलेस',
      'reimbursement': 'पैसे वापसी',
      'outpatient': 'बिना भर्ती की मुलाकात',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get insuranceStarted => 'शुरू हुआ';

  @override
  String get insuranceVia => 'किससे भेजा';

  @override
  String insuranceRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'nhcx': 'NHCX, राष्ट्रीय क्लेम एक्सचेंज', 'other': 'बीमा कंपनी'});
    return '$_temp0';
  }

  @override
  String get insuranceUpload => 'कागज़ भेजें';

  @override
  String get insuranceStart => 'क्लेम शुरू करें';

  @override
  String get insuranceNothing => 'आपको कुछ नहीं करना है';

  @override
  String get insuranceNoClaims => 'अभी कोई क्लेम नहीं';

  @override
  String get insurancePaid => 'क्या आप पैसे दे चुके हैं?';

  @override
  String get insuranceNotPaid => 'नहीं, कैशलेस माँगें';

  @override
  String get insuranceNotPaidSub => 'भर्ती होने से पहले';

  @override
  String get insurancePayBack => 'हाँ, पैसे वापस चाहिए';

  @override
  String get insurancePayBackSub => 'जो बिल भरे, वे भेजें';

  @override
  String insuranceDocument(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'पर्चा भेजें',
      'bill': 'बिल भेजें',
      'dischargeSummary': 'डिस्चार्ज समरी भेजें',
      'testReport': 'जाँच रिपोर्ट भेजें',
      'other': 'कागज़ भेजें',
    });
    return '$_temp0';
  }

  @override
  String insuranceOnlyThis(String insurer) {
    return '$insurer को सिर्फ़ यह फ़ाइल मिलेगी, सिर्फ़ इस क्लेम के लिए।';
  }

  @override
  String insuranceOnlyBills(String insurer) {
    return '$insurer को सिर्फ़ ये बिल और जानकारी मिलेगी, और कुछ नहीं।';
  }

  @override
  String insuranceOnlyPlan(String insurer) {
    return '$insurer और अस्पताल को सिर्फ़ यह जानकारी मिलेगी, और कुछ नहीं।';
  }

  @override
  String get insuranceInsurer => 'आपकी बीमा कंपनी';

  @override
  String insuranceSendTo(String insurer) {
    return '$insurer को भेजें';
  }

  @override
  String get insuranceSending => 'भेज रहे हैं…';

  @override
  String insuranceSent(String insurer) {
    return '$insurer को भेज दिया';
  }

  @override
  String get insuranceAskCashless => 'कैशलेस माँगें';

  @override
  String get insuranceHospital => 'अस्पताल';

  @override
  String get insuranceChoose => 'चुनें';

  @override
  String get insuranceTreatment => 'इलाज';

  @override
  String get insuranceTreatmentHint => 'जैसा डॉक्टर ने बताया';

  @override
  String get insuranceFirstDay => 'भर्ती का पहला दिन';

  @override
  String insuranceMissing(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'hospital': 'अस्पताल चुनें',
      'treatment': 'इलाज लिखें',
      'day': 'दिन चुनें',
      'title': 'लिखें कि किस चीज़ के लिए',
      'provider': 'लिखें कि किसे पैसे दिए',
      'amount': 'कुल रकम रुपये में लिखें',
      'other': 'कम से कम एक बिल जोड़ें',
    });
    return '$_temp0';
  }

  @override
  String get insuranceGetBack => 'अपने पैसे वापस पाएँ';

  @override
  String get insuranceFor => 'किस चीज़ के लिए';

  @override
  String get insuranceForHint => 'लैब जाँच';

  @override
  String get insurancePaidTo => 'किसे पैसे दिए';

  @override
  String get insuranceTotal => 'बिलों की कुल रकम, ₹ में';

  @override
  String get insuranceAddBill => 'बिल जोड़ें';

  @override
  String get insuranceAddFile => 'कागज़ जोड़ें';

  @override
  String insuranceRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'policy_not_active': 'यह पॉलिसी चालू नहीं है',
      'already_requested': 'इस अस्पताल और दिन के लिए आप पहले ही माँग चुके हैं',
      'hospital_not_cashless': 'यह अस्पताल अब कैशलेस नहीं है',
      'day_passed': 'यह दिन बीत चुका है',
      'bill_already_claimed': 'यह बिल दूसरे क्लेम में है',
      'claim_closed': 'यह क्लेम बंद हो चुका है',
      'document_not_asked': 'यह कागज़ बीमा कंपनी के पास पहले से है',
      'other': 'अपनी भरी जानकारी जाँचें',
    });
    return '$_temp0';
  }

  @override
  String get profileLanguage => 'भाषा';

  @override
  String get profileLanguageYours => 'आपकी भाषा';

  @override
  String get profileLanguageWhat => 'ऐप, सहमति और सूचनाओं के लिए';

  @override
  String get profileLanguageSet => 'ऐप अब हिन्दी में है';

  @override
  String get profileLanguageHere => 'सिर्फ़ इस फ़ोन पर बदली';

  @override
  String get startApp => 'EaseMyDisease';

  @override
  String get startWhat => 'आपकी सेहत, एक ही जगह';

  @override
  String get startRecords => 'रिकॉर्ड';

  @override
  String get startDoctors => 'डॉक्टर';

  @override
  String get startMedicines => 'दवाएँ';

  @override
  String get startSos => 'SOS';

  @override
  String get startCreate => 'अपना खाता बनाएँ';

  @override
  String get startHaveOne => 'मेरा खाता पहले से है';

  @override
  String get startWelcomeBack => 'फिर से स्वागत है';

  @override
  String get startAbha => 'ABHA';

  @override
  String get startAbhaWhat => 'सभी रिकॉर्ड के लिए एक हेल्थ ID';

  @override
  String get startWithAbha => 'ABHA से आगे बढ़ें';

  @override
  String get startSayAbha => 'ABHA, यानी आयुष्मान भारत हेल्थ अकाउंट से आगे बढ़ें';

  @override
  String startWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'google': 'Google', 'apple': 'Apple', 'other': 'ईमेल'});
    return '$_temp0';
  }

  @override
  String startSayWay(String way) {
    return '$way से आगे बढ़ें';
  }

  @override
  String get startTerms => 'इस्तेमाल की शर्तें';

  @override
  String get startNotice => 'गोपनीयता सूचना';

  @override
  String get startChooseNext => 'किस बात पर सहमत हैं, यह आप आगे चुनेंगे।';

  @override
  String get startYourEmail => 'आपका ईमेल';

  @override
  String get startEmail => 'ईमेल';

  @override
  String get startEmailHow => 'हम एक लिंक भेजते हैं, पासवर्ड नहीं चाहिए।';

  @override
  String get startEmailWrong => 'सही ईमेल पता लिखें';

  @override
  String get startEmailWait => 'थोड़ा रुकें, फिर दोबारा भेजें';

  @override
  String get startSendLink => 'लिंक भेजें';

  @override
  String get startSending => 'भेज रहे हैं…';

  @override
  String get startOtherWays => 'साइन इन के दूसरे तरीके';

  @override
  String get startCheckEmail => 'अपना ईमेल देखें';

  @override
  String get startLinkSent => 'लिंक भेज दिया गया है';

  @override
  String get startNotYet => 'अभी साइन इन नहीं हुआ';

  @override
  String startWorksUntil(String time) {
    return '$time तक चलेगा';
  }

  @override
  String get startOnlyLast => 'सिर्फ़ आखिरी लिंक चलेगा';

  @override
  String get startSendAgain => 'फिर से भेजें';

  @override
  String startSendAgainIn(String time) {
    return '$time में फिर से भेजें';
  }

  @override
  String get startLinkAgain => 'नया लिंक भेज दिया गया';

  @override
  String get startChangeEmail => 'ईमेल बदलें';

  @override
  String get startPreviewLink => 'कोई ईमेल नहीं जाता। यह उस लिंक की जगह है।';

  @override
  String get startOpenLink => 'लिंक खोलें';

  @override
  String get startSigningIn => 'साइन इन हो रहा है…';

  @override
  String get startNotIn => 'साइन इन नहीं हुआ';

  @override
  String get startLinkEnded => 'लिंक का समय खत्म हो गया या वह इस्तेमाल हो चुका है।';

  @override
  String startLinkEndedTo(String email) {
    return '$email पर भेजा लिंक खत्म हो गया या इस्तेमाल हो चुका है।';
  }

  @override
  String get startTryOther => 'फिर कोशिश करें, या दूसरा तरीका चुनें।';

  @override
  String get startAgain => 'फिर से शुरू करें';

  @override
  String get startConfirm => 'अपनी जानकारी जाँचें';

  @override
  String startStep(int at, int all) {
    return '$all में से कदम $at';
  }

  @override
  String get startNumber => 'आपका मोबाइल नंबर';

  @override
  String get startNameNumber => 'आपका नाम और नंबर';

  @override
  String get startNumberWhy => 'आपसे संपर्क और SOS के लिए';

  @override
  String get startName => 'पूरा नाम';

  @override
  String get startNameMissing => 'अपना नाम लिखें';

  @override
  String get startPhone => 'मोबाइल नंबर';

  @override
  String get startPhoneMissing => 'अपना मोबाइल नंबर लिखें';

  @override
  String get startPhoneTen => '10 अंक, जैसे 98765 43210';

  @override
  String get startPhoneWrong => 'नंबर जाँचें, सिर्फ़ अंक लिखें';

  @override
  String get startPhoneChecked => 'पहले से जाँचा हुआ। नए नंबर के लिए कोड चाहिए।';

  @override
  String get startEmailFixed => 'जाँचा हुआ है, यहाँ नहीं बदल सकते';

  @override
  String get startNameEmail => 'आपका नाम और ईमेल';

  @override
  String get startSave => 'सेव करें';

  @override
  String get startUseNumber => 'यही नंबर रखें';

  @override
  String get startCollect => 'हम क्या लेते हैं';

  @override
  String startCollectName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान',
      'health': 'रिकॉर्ड',
      'location': 'स्थान',
      'other': 'डिवाइस',
    });
    return '$_temp0';
  }

  @override
  String startCollectShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'आपसे संपर्क',
      'health': 'साझा करने तक निजी',
      'location': 'केवल SOS, पास खोजना',
      'other': 'सुरक्षा, 1 वर्ष',
    });
    return '$_temp0';
  }

  @override
  String startCollectTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान और संपर्क',
      'health': 'स्वास्थ्य रिकॉर्ड',
      'location': 'स्थान',
      'other': 'डिवाइस और सुरक्षा लॉग',
    });
    return '$_temp0';
  }

  @override
  String startCollectWhy(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'खाता बनाने और आपसे संपर्क के लिए',
      'health': 'संभालकर रखने और सिर्फ़ आपके चुने लोगों को दिखाने के लिए',
      'location': 'केवल SOS या पास की खोज में',
      'other': 'खाते की सुरक्षा के लिए। 1 वर्ष तक।',
    });
    return '$_temp0';
  }

  @override
  String startCollectItems(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता',
      'health': 'रिपोर्ट, पर्चे, एलर्जी और बीमारियाँ, जो आप जोड़ें। माप सिर्फ़ तब, जब आप साझा करें।',
      'location': 'SOS के दौरान या पास की खोज में आपकी जगह',
      'other': 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग',
    });
    return '$_temp0';
  }

  @override
  String get startConsent => 'आपकी सहमति';

  @override
  String get startAdult => 'मेरी उम्र 18 वर्ष या अधिक है';

  @override
  String get startAdultNote => '18 से कम? माता-पिता या अभिभावक से कहें';

  @override
  String get startHealthData => 'मेरे स्वास्थ्य डेटा का यह उपयोग मुझे स्वीकार है';

  @override
  String get startHealthDataNote => 'कभी भी वापस लें: गोपनीयता, खाता हटाएँ';

  @override
  String get startTips => 'सेहत के सुझाव, ज़रूरी नहीं';

  @override
  String get startTickFirst => 'आगे बढ़ने के लिए पहले दो खाने चुनें।';

  @override
  String startFullNotice(String version) {
    return 'पूरी सूचना $version';
  }

  @override
  String get startTermsShort => 'शर्तें';

  @override
  String get startComplaint => 'शिकायत';

  @override
  String get startAgreeSend => 'सहमत, कोड भेजें';

  @override
  String get startAgreeFinish => 'सहमत, पूरा करें';

  @override
  String get startSignedIn => 'साइन इन हो गया';

  @override
  String get startEnded => 'बहुत देर हो गई। फिर से शुरू करें।';

  @override
  String get startCheckNumber => 'अपना नाम और नंबर जाँचें';

  @override
  String get startComplaintTo => 'शिकायत अधिकारी';

  @override
  String startComplaintDays(int n) {
    return '$n दिनों में जवाब';
  }

  @override
  String get startOfficerName => 'नाम';

  @override
  String get startOfficerNone => 'अभी तय नहीं';

  @override
  String get startOfficerAddress => 'पता';

  @override
  String get startAfterSignIn => 'साइन इन के बाद इसे मदद से भेज सकते हैं।';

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
  String country(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'india': 'भारत',
      'northAmerica': 'अमेरिका या कनाडा',
      'britain': 'ब्रिटेन',
      'spain': 'स्पेन',
      'emirates': 'UAE',
      'singapore': 'सिंगापुर',
      'australia': 'ऑस्ट्रेलिया',
      'other': '$country',
    });
    return '$_temp0';
  }

  @override
  String get countryOf => 'देश';

  @override
  String get codeTitle => '6 अंकों का कोड लिखें';

  @override
  String codeSentTo(String to) {
    return '$to पर भेजा गया';
  }

  @override
  String get codeChange => 'बदलें';

  @override
  String get codeBoxes => '6 अंकों का कोड';

  @override
  String codeMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'कोड $n मिनट और चलेगा',
      one: 'कोड 1 मिनट और चलेगा',
      zero: 'कोड का समय खत्म हो गया',
    );
    return '$_temp0';
  }

  @override
  String codeLeft(String time, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n कोशिशें', one: '1 कोशिश');
    return '$time तक चलेगा, $_temp0 बाकी';
  }

  @override
  String codeWrong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n कोशिशें', one: '1 कोशिश');
    return 'यह कोड सही नहीं है। $_temp0 बाकी।';
  }

  @override
  String get codeLocked => 'कई बार गलत कोड लिखा गया। नया कोड मँगाएँ।';

  @override
  String get codeEnded => 'इस कोड का समय खत्म हो गया। नया कोड मँगाएँ।';

  @override
  String codeNewIn(String time) {
    return 'नया कोड $time में, तब यह बंद हो जाएगा';
  }

  @override
  String get codeNew => 'नया कोड भेजें';

  @override
  String get codeCancels => 'तब यह बंद हो जाएगा';

  @override
  String get codeNewSent => 'नया कोड भेज दिया गया';

  @override
  String get codeTooSoon => 'थोड़ा रुकें, फिर दोबारा मँगाएँ';

  @override
  String get codeTooMany => 'आज बहुत सारे कोड भेजे गए। कल फिर कोशिश करें।';

  @override
  String get codeCheck => 'कोड जाँचें';

  @override
  String get codeChecking => 'कोड जाँच रहे हैं…';

  @override
  String get codeAsking => 'नया कोड मँगा रहे हैं…';

  @override
  String get previewOnly => 'प्रीव्यू';

  @override
  String get codePreview => 'कोई मैसेज नहीं जाता। कोड 123456 है।';

  @override
  String get call112 => 'आपात स्थिति में 112 पर कॉल करें';

  @override
  String get fileAdd => 'फ़ाइल जोड़ें';

  @override
  String get fileKinds => 'JPG, PNG, HEIC या PDF, 25 MB तक';

  @override
  String get fileTakePhoto => 'फ़ोटो खींचें';

  @override
  String get fileChoosePhoto => 'फ़ोटो चुनें';

  @override
  String get fileChooseFile => 'फ़ाइल चुनें';

  @override
  String get fileNoCamera => 'इस ऐप के लिए कैमरा बंद है';

  @override
  String get fileSettings => 'सेटिंग';

  @override
  String fileRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String fileRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'file_too_large': 'फ़ाइल 25 MB से बड़ी है',
      'file_type_not_allowed': 'सिर्फ़ JPG, PNG, HEIC या PDF',
      'file_unreadable': 'यह फ़ाइल पढ़ी नहीं जा सकती',
      'other': 'फ़ाइल फिर से जोड़ें',
    });
    return '$_temp0';
  }
}
