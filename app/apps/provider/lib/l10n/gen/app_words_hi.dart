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
  String get tabToday => 'आज';

  @override
  String get tabInbox => 'फ़ॉलो-अप';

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
  String dayOver(String date, int seen, int waiting) {
    return '$date, $seen देखे, $waiting इंतज़ार में';
  }

  @override
  String daySayDial(String name, int seen, int left) {
    return 'अब $name की बारी है। आज $seen देखे, $left बाकी';
  }

  @override
  String get dayStart => 'विज़िट शुरू करें';

  @override
  String get dayFeeDue => 'फ़ीस बाकी';

  @override
  String get dayNotHere => 'अभी नहीं आए';

  @override
  String dayRepliesNeedYou(int n) {
    return '$n जवाब आपको देखने हैं';
  }

  @override
  String get dayAfterThat => 'इसके बाद';

  @override
  String get dayNobody => 'कोई इंतज़ार में नहीं है';

  @override
  String get dayAddWalkIn => 'बिना बुकिंग वाला मरीज़ जोड़ें';

  @override
  String get dayNextFree => 'अगला खाली समय';

  @override
  String get dayName => 'नाम';

  @override
  String get dayNameNeeded => 'नाम लिखें';

  @override
  String get dayReason => 'वजह, अगर बताएँ';

  @override
  String get dayReasonHint => 'जैसे खाँसी';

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
      'whatsapp': 'WhatsApp पर बुक',
      'app': 'ऐप पर बुक',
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
  String get dayPleaseReview => 'कृपया देखें';

  @override
  String get dayAMessage => 'एक संदेश';

  @override
  String daySaySymptoms(String name, String symptoms) {
    return '$name: $symptoms';
  }

  @override
  String dayNewSince(String symptoms) {
    return 'विज़िट के बाद नया: $symptoms।';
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
  String get dayCallAgain => 'फिर से कॉल करें';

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
  String get daySendAdvice => 'मेरी सलाह भेजें';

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
  String get dayAiSorts => 'AI सिर्फ़ छाँटता और अनुवाद करता है, सलाह नहीं देता।';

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
  String get dayRefillsNote => 'पहले खुराक और पिछली विज़िट देखें।';

  @override
  String dayRefillOf(String name, String date) {
    return '$name, $date को देखा';
  }

  @override
  String dayRefillNoVisit(String name) {
    return '$name, कोई विज़िट दर्ज नहीं';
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
  String twoWith(String first, String last) {
    return '$first और $last';
  }

  @override
  String forDays(int n) {
    return '$n दिन';
  }

  @override
  String get goesOn => 'जारी रखें';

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
}
