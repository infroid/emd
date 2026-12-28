// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_words.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppWordsEn extends AppWords {
  AppWordsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get slow => 'Slow connection';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineBody => 'Connect to the internet and try again.';

  @override
  String get offlineSaved => 'Offline, saved copy';

  @override
  String get faultTitle => 'That did not work';

  @override
  String get faultBody => 'The fault is on our side. Please try again.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tabHome => 'Home';

  @override
  String get tabRecords => 'Records';

  @override
  String get tabSos => 'SOS';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabYou => 'You';

  @override
  String get sayTabSos => 'SOS, emergency help';

  @override
  String get set => 'Set';

  @override
  String get hour => 'Hour';

  @override
  String get minute => 'Minute';

  @override
  String get halfOfDay => 'Morning or afternoon';

  @override
  String get day => 'Day';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get sessionEnded => 'You are signed out. Sign in again.';

  @override
  String get homeMorning => 'Good morning';

  @override
  String get homeAfternoon => 'Good afternoon';

  @override
  String get homeEvening => 'Good evening';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String homeNewNotifications(int n) {
    return 'Notifications, $n new';
  }

  @override
  String get homeDosesToday => 'Doses today';

  @override
  String get homeTake => 'Take';

  @override
  String homeDoseDue(String strength, String time) {
    return '$strength, due $time';
  }

  @override
  String homeSayTake(String medicine, String strength, String time) {
    return 'Take $medicine $strength, due $time';
  }

  @override
  String homeSayTakeLate(String medicine, String strength, String time) {
    return 'Take $medicine $strength, overdue since $time';
  }

  @override
  String get homeUpToDate => 'Up to date';

  @override
  String get homeAllDone => 'All done today';

  @override
  String homeNextDose(String medicine, String time) {
    return '$medicine at $time';
  }

  @override
  String homeTakenOf(int taken, int all) {
    return '$taken of $all taken';
  }

  @override
  String get homeNoAmount => 'No dose recorded, ask your prescriber';

  @override
  String get homeNoDoses => 'Your medicines will show here';

  @override
  String get homeAddMedicine => 'Add a medicine';

  @override
  String get homeMyHealth => 'My health';

  @override
  String get homeAllMedicines => 'All medicines';

  @override
  String homeDoseTaken(String time) {
    return 'Taken $time';
  }

  @override
  String homeDoseLate(String time) {
    return 'Late, $time';
  }

  @override
  String homeDoseLater(String time) {
    return 'Due $time';
  }

  @override
  String get homeReadAll => 'Mark all as read';

  @override
  String get homeAllRead => 'All marked as read';

  @override
  String get homeNoNews => 'Nothing new';

  @override
  String get homeNew => 'New';

  @override
  String get homeEarlier => 'Earlier';

  @override
  String homeNewsResult(String name) {
    return '$name is in';
  }

  @override
  String get homeNewsVisit => 'Visit confirmed';

  @override
  String homeNewsAsked(String who) {
    return '$who asks for records';
  }

  @override
  String homeNewsSeen(String who) {
    return 'Seen by $who';
  }

  @override
  String get homeNewsSynced => 'Records are up to date';

  @override
  String get homeNewsEmergency => 'Emergency access used';

  @override
  String homeNewsBody(String part) {
    return '$part changed';
  }

  @override
  String get homeNewsCopy => 'Your data copy is ready';

  @override
  String homeNewsLow(String medicine, String amount) {
    return '$medicine, $amount left';
  }

  @override
  String homeConsentEnds(String day) {
    return 'Consent ends $day';
  }

  @override
  String get homeActivity => 'Activity';

  @override
  String get homeNoActivity => 'Nothing happened yet';

  @override
  String get homeWhoSaw => 'Who saw my records';

  @override
  String homeEventAdded(String name) {
    return '$name added';
  }

  @override
  String homeEventFetched(String name) {
    return '$name fetched';
  }

  @override
  String homeEventShared(String who) {
    return 'Shared with $who';
  }

  @override
  String homeEventRefill(String medicine) {
    return '$medicine refill';
  }

  @override
  String get homeEventVisit => 'Visit confirmed';

  @override
  String get homeEventTest => 'SOS test';

  @override
  String get homeEventSynced => 'Records updated';

  @override
  String get homeSearch => 'Search';

  @override
  String get homeSearchAll => 'Records, doctors, medicines';

  @override
  String get homeSearchRecords => 'Search your records';

  @override
  String get homeSearchDoctors => 'Doctor or speciality';

  @override
  String get homeSearchMedicines => 'Name of a medicine';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeForget => 'Clear';

  @override
  String homeNothingFor(String text) {
    return 'Nothing for “$text”';
  }

  @override
  String get homeCheckSpelling => 'Check the spelling, or try another name.';

  @override
  String get homeSearchEverywhere => 'Search everywhere';

  @override
  String homeAllOf(int n) {
    return 'All $n';
  }

  @override
  String homeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'record': 'Records',
      'doctor': 'Doctors',
      'medicine': 'Medicines',
      'speciality': 'Specialities',
      'bodyPart': 'Body map',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get homeInApp => 'In the app';

  @override
  String get homeBodyMap => 'Body map';

  @override
  String get homeAddRecord => 'Add';

  @override
  String get homeSayAddRecord => 'Add a record';

  @override
  String get homeCheckIn => 'Check in';

  @override
  String get homeSayCheckIn => 'Check in at a counter';

  @override
  String get homeDoctors => 'Doctors';

  @override
  String get homeMedicines => 'Medicines';

  @override
  String get homeMealPlan => 'Meal plan';

  @override
  String get homeNotTaking => 'Not taking now';

  @override
  String homeEventReadings(int n) {
    return '$n readings added';
  }

  @override
  String get pharmacyTitle => 'Pharmacy';

  @override
  String get pharmacyOrders => 'Your orders';

  @override
  String get pharmacyNoMedicines => 'No medicines yet';

  @override
  String get pharmacyAddMedicine => 'Add a medicine';

  @override
  String get pharmacyNoneLeft => 'None left';

  @override
  String pharmacyLeft(String amount) {
    return '$amount left';
  }

  @override
  String pharmacyDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days left', one: '1 day left');
    return '$_temp0';
  }

  @override
  String pharmacyRunsOutFirst(String medicine, String left) {
    return '$medicine runs out first, $left';
  }

  @override
  String get pharmacyNext => 'Next to run out';

  @override
  String get pharmacyAll => 'All';

  @override
  String get pharmacySayAll => 'All medicines';

  @override
  String pharmacySayRefill(String medicine, String left) {
    return '$medicine, $left. Order a refill';
  }

  @override
  String pharmacyOrderDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Order $n refills', one: 'Order 1 refill');
    return '$_temp0';
  }

  @override
  String get pharmacyChoose => 'Choose refills';

  @override
  String get pharmacyUpload => 'Upload';

  @override
  String get pharmacySayUpload => 'Upload a prescription';

  @override
  String get pharmacySearch => 'Search';

  @override
  String get pharmacySaySearch => 'Search all medicines';

  @override
  String get pharmacyNear => 'Near you';

  @override
  String get pharmacySayNear => 'Pharmacies near you';

  @override
  String get pharmacyChecked => 'Checked by a pharmacist';

  @override
  String get pharmacyCheckedWhy =>
      'Your prescriptions go with the order. A registered pharmacist checks them before dispatch. Sold by licensed pharmacies.';

  @override
  String get pharmacyFromHome => 'Distance from your home';

  @override
  String get pharmacyFromHere => 'Distance from where you are';

  @override
  String get pharmacyUseHere => 'Use my location';

  @override
  String get pharmacyLocationOff => 'Location is off for this app';

  @override
  String get pharmacyOpenMap => 'Open the map';

  @override
  String get pharmacyOnMap => 'Pharmacy';

  @override
  String get pharmacyNoPlace => 'Where should we look?';

  @override
  String get pharmacyNoPlaceWhy => 'We don\'t have your home address yet.';

  @override
  String get pharmacyNoneNear => 'No pharmacy near you';

  @override
  String pharmacyKm(String km) {
    return '$km km';
  }

  @override
  String pharmacyUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'min': 'min', 'h': 'h', 'km': 'km', 'other': '$unit'});
    return '$_temp0';
  }

  @override
  String get pharmacyRefills => 'Your refills';

  @override
  String pharmacyStep(int n) {
    return 'Step $n of 3';
  }

  @override
  String pharmacyPackOf(int n) {
    return 'pack of $n';
  }

  @override
  String get pharmacySayNeedsRx => 'needs a prescription';

  @override
  String get pharmacyAlreadyComing => 'Already on its way';

  @override
  String get pharmacySignRx => 'Prescription goes along';

  @override
  String get pharmacySignPack => 'One pack each';

  @override
  String get pharmacySignCheck => 'Pharmacist checks';

  @override
  String get pharmacyNotDue => 'Not due yet';

  @override
  String get pharmacyDone => 'Done';

  @override
  String get pharmacyWhichRx => 'Which need a prescription';

  @override
  String pharmacyOnFile(String names) {
    return '$names. The one on file goes with the order.';
  }

  @override
  String pharmacyChooseShop(String amount) {
    return 'Choose a pharmacy, $amount';
  }

  @override
  String get pharmacyPickFirst => 'Pick a medicine first';

  @override
  String get pharmacyNothingToOrder => 'Nothing to refill';

  @override
  String get pharmacyNothingToOrderWhy => 'Medicines you take now show here.';

  @override
  String get pharmacyPaper => 'Add the prescription';

  @override
  String pharmacyPaperFor(String names) {
    return 'For $names';
  }

  @override
  String get pharmacyPaperAdded => 'Prescription added';

  @override
  String get pharmacyPaperFirst => 'Add the prescription first';

  @override
  String get pharmacyPaperWho => 'Only the pharmacy you order from gets it.';

  @override
  String get pharmacyTakePhoto => 'Take a photo';

  @override
  String get pharmacyPicture => 'Picture';

  @override
  String get pharmacyFile => 'File';

  @override
  String get pharmacyCameraOff => 'The camera is off for this app';

  @override
  String get pharmacyUploading => 'Sending your prescription';

  @override
  String get pharmacyFileBig => 'That file is over 10 MB';

  @override
  String get pharmacyFileKind => 'Use a photo or a PDF';

  @override
  String get pharmacyGenerics => 'Cheaper generics';

  @override
  String get pharmacyGenericsNote => 'None replaces yours without an approval record.';

  @override
  String pharmacyGenericFor(String medicine, String amount) {
    return 'For $medicine, $amount';
  }

  @override
  String pharmacyBiosimilarFor(String medicine, String amount) {
    return 'Biosimilar for $medicine, $amount';
  }

  @override
  String pharmacyBackTo(String medicine) {
    return 'Back to $medicine';
  }

  @override
  String get pharmacyAsPrescribed => 'As prescribed';

  @override
  String pharmacySwitched(String medicine) {
    return 'Next time you get $medicine';
  }

  @override
  String get pharmacyNoGenerics => 'No cheaper version found';

  @override
  String get pharmacyHowSwitch => 'How switching works';

  @override
  String get pharmacyHowSame => 'A generic should have the same ingredient, strength and form, at a lower price.';

  @override
  String get pharmacyHowRecord => 'We switch only with an approval record: who, number, date and source.';

  @override
  String get pharmacyHowCheck => 'A pharmacist checks every switch before dispatch.';

  @override
  String get pharmacyHowDoctor => 'Your doctor is told, and your prescription history shows it.';

  @override
  String get pharmacyWhich => 'Which pharmacy?';

  @override
  String get pharmacyHowGet => 'How you get it';

  @override
  String get pharmacyBring => 'Bring it';

  @override
  String get pharmacyCollect => 'I collect it';

  @override
  String get pharmacyFastest => 'Fastest';

  @override
  String get pharmacyNearest => 'Nearest';

  @override
  String get pharmacyLowest => 'Lowest price';

  @override
  String get pharmacySoldOut => 'Not all in stock';

  @override
  String get pharmacyAway => 'away';

  @override
  String get pharmacyReadyIn => 'ready in about';

  @override
  String get pharmacyRated => 'rated';

  @override
  String get pharmacyInStock => 'In stock';

  @override
  String pharmacyAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min ago',
      one: 'a minute ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyOnline => 'Online';

  @override
  String get pharmacyDeliveryOnly => 'delivery only';

  @override
  String get pharmacyAlwaysOpen => 'open day and night';

  @override
  String pharmacyToPayment(String amount) {
    return 'Go to payment, $amount';
  }

  @override
  String get pharmacyNoShop => 'No pharmacy has these now';

  @override
  String get pharmacyNoShopWhy => 'Choose fewer medicines, or try again later.';

  @override
  String get pharmacyNoCollect => 'Nobody has these to collect';

  @override
  String get pharmacyNotForSale => 'One of these can\'t be ordered';

  @override
  String get pharmacyChangeList => 'Change the list';

  @override
  String get pharmacyChooseAnother => 'Choose a pharmacy';

  @override
  String get pharmacyPayment => 'Payment';

  @override
  String pharmacyToShop(String pharmacy) {
    return 'To $pharmacy';
  }

  @override
  String pharmacyFee(String amount) {
    return '$amount delivery';
  }

  @override
  String get pharmacyFreeDelivery => 'Free delivery';

  @override
  String pharmacyInsuranceOff(String amount) {
    return 'less $amount insurance';
  }

  @override
  String get pharmacyCollectCode => 'Collect with your code';

  @override
  String pharmacyPlace(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'home': 'Home', 'office': 'Office', 'other': 'Other place'});
    return '$_temp0';
  }

  @override
  String get pharmacyNoAddress => 'No address yet';

  @override
  String get pharmacyNoAddressWhy => 'Add it in your account';

  @override
  String pharmacySoon(String day, String time) {
    return '$day, in about $time';
  }

  @override
  String pharmacyWindow(String day, String from, String to) {
    return '$day, $from to $to';
  }

  @override
  String pharmacyMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return '$_temp0';
  }

  @override
  String pharmacySayPayWay(String way) {
    return '$way. Change how you pay';
  }

  @override
  String get pharmacyBill => 'The bill';

  @override
  String get pharmacyBillMedicines => 'Medicines';

  @override
  String get pharmacyBillDelivery => 'Delivery';

  @override
  String get pharmacyFree => 'Free';

  @override
  String pharmacyBillBenefit(String insurer, int share) {
    return '$insurer benefit, $share%';
  }

  @override
  String get pharmacyBillTotal => 'Total';

  @override
  String get pharmacyMrp => 'No price is above MRP. All taxes are in it.';

  @override
  String pharmacyGenericsSave(String amount) {
    return 'Generics save you $amount. The pharmacist checks each switch before dispatch.';
  }

  @override
  String get pharmacySeller => 'Who sells this';

  @override
  String get pharmacySoldBy => 'Sold and sent by';

  @override
  String get pharmacyLicence => 'Drug licence';

  @override
  String get pharmacyLicenceMissing => 'Number to come from the pharmacy';

  @override
  String get pharmacyPharmacist => 'Pharmacist';

  @override
  String get pharmacyPharmacistMissing => 'Name and registration to come';

  @override
  String get pharmacySellerNote => 'A pharmacist checks the order before dispatch. No Schedule X or NDPS medicines.';

  @override
  String pharmacySees(String pharmacy, String day) {
    return '$pharmacy can see your prescription until $day.';
  }

  @override
  String pharmacyPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String pharmacyPayCash(String amount) {
    return 'Order, pay $amount on delivery';
  }

  @override
  String pharmacyTryAgain(String amount) {
    return 'Try again, $amount';
  }

  @override
  String get pharmacyDeliverTo => 'Deliver to';

  @override
  String get pharmacyWhen => 'When should it come?';

  @override
  String get pharmacyChange => 'Change';

  @override
  String get pharmacyGeneric => 'generic';

  @override
  String get pharmacyPlacing => 'Placing your order';

  @override
  String get pharmacyOneMoment => 'One moment';

  @override
  String get pharmacyNotOrdered => 'Nothing was ordered';

  @override
  String pharmacyRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'quote_expired': 'Our prices were too old. Check the new total, then pay.',
      'slot_gone': 'That time is gone. Choose another one.',
      'out_of_stock': 'A medicine just ran out there. Choose another pharmacy.',
      'address_not_served': 'They don\'t deliver there. Choose another address.',
      'prescription_needed': 'A prescription is missing. Add it to your refills.',
      'method_not_offered': 'You can\'t pay that way here. Choose another way.',
      'order_expired': 'It took too long. Check the new total, then pay.',
      'other': 'Check your order, then try again.',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyNoAnswer => 'No answer yet';

  @override
  String get pharmacyNoAnswerWhy => 'We can\'t say yet if your order arrived. Check again, it is only sent once.';

  @override
  String get pharmacyOfflineWhy => 'Try again when you are back. The same order is only sent once.';

  @override
  String get pharmacyCheckAgain => 'Check again';

  @override
  String get pharmacyPlaced => 'Order placed';

  @override
  String pharmacyIsChecking(String pharmacy) {
    return '$pharmacy is checking your prescription.';
  }

  @override
  String pharmacyIsPacking(String pharmacy) {
    return '$pharmacy is packing it.';
  }

  @override
  String pharmacyComesTo(String when, String place) {
    return '$when, to $place.';
  }

  @override
  String get pharmacyWeTell => 'We tell you when it is ready.';

  @override
  String get pharmacyPaid => 'paid';

  @override
  String get pharmacyDueAtDoor => 'due on delivery';

  @override
  String pharmacyCountMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'medicines', one: 'medicine');
    return '$_temp0';
  }

  @override
  String get pharmacyNumberIs => 'order';

  @override
  String get pharmacyTrack => 'Track the order';

  @override
  String get pharmacyGoHome => 'Go home';

  @override
  String pharmacyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'awaitingPayment': 'Not paid yet',
      'checkingPrescription': 'Checking your prescription',
      'packing': 'Packing your order',
      'outForDelivery': 'On its way',
      'readyToCollect': 'Ready to collect',
      'delivered': 'Delivered',
      'collected': 'Collected',
      'cancelled': 'Cancelled',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String pharmacyExpected(String time) {
    return 'Expected around $time';
  }

  @override
  String pharmacyReadyAround(String time) {
    return 'Ready around $time';
  }

  @override
  String pharmacyPlannedFor(String when) {
    return 'Planned for $when';
  }

  @override
  String get pharmacyAtCounter => 'Waiting for you at the counter';

  @override
  String get pharmacyNotPaid => 'The pharmacy gets it once it is paid.';

  @override
  String pharmacyCancelReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'notPaid': 'It was not paid in time. Nothing was ordered.',
      'prescriptionRefused': 'The pharmacist could not accept your prescription.',
      'outOfStock': 'The pharmacy ran out of a medicine.',
      'other': 'The pharmacy could not send it.',
    });
    return '$_temp0';
  }

  @override
  String pharmacySentBack(String amount) {
    return '$amount was sent back to you.';
  }

  @override
  String get pharmacyEstimatedTime => 'Estimated time';

  @override
  String get pharmacyLater => 'Later than expected';

  @override
  String get pharmacyEstimate => 'This is an estimate';

  @override
  String get pharmacySayPath => 'Where your order stands';

  @override
  String pharmacyStation(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'Order placed',
      'prescriptionChecked': 'Prescription checked',
      'packed': 'Packed',
      'outForDelivery': 'Out for delivery',
      'delivered': 'Delivered',
      'readyToCollect': 'Ready to collect',
      'collected': 'Collected',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyStationNow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'Not paid yet',
      'prescriptionChecked': 'Checking the prescription',
      'packed': 'Packing',
      'outForDelivery': 'On its way',
      'readyToCollect': 'Ready to collect',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyAbout(String time) {
    return 'About $time';
  }

  @override
  String get pharmacyYou => 'You';

  @override
  String pharmacyVehicle(String vehicle) {
    String _temp0 = intl.Intl.selectLogic(vehicle, {
      'motorbike': 'Motorbike',
      'bicycle': 'Bicycle',
      'car': 'Car',
      'other': '$vehicle',
    });
    return '$_temp0';
  }

  @override
  String pharmacyCall(String name) {
    return 'Call $name';
  }

  @override
  String get pharmacyCode => 'Your code';

  @override
  String get pharmacyCodeDoor => 'Give it at the door';

  @override
  String get pharmacyCodeCounter => 'Show it at the counter';

  @override
  String get pharmacyEveryStep => 'Every step';

  @override
  String get pharmacyHelp => 'Get help';

  @override
  String get pharmacyInvoice => 'Get the invoice';

  @override
  String get pharmacyInvoiceLater => 'The invoice comes once it is packed';

  @override
  String pharmacyOrderNumber(String number) {
    return 'Order $number';
  }

  @override
  String get pharmacyAgain => 'Order again';

  @override
  String get pharmacyNotFound => 'We can\'t find this order';

  @override
  String get pharmacyEarlier => 'Earlier';

  @override
  String get pharmacyNoOrders => 'No orders yet';

  @override
  String get pharmacyNoOrdersWhy => 'Your refills will show up here.';

  @override
  String get pharmacyOrderMore => 'Order refills';

  @override
  String medicineUnit(String unit, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'tablets', one: 'tablet');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'capsules', one: 'capsule');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: 'lozenges', one: 'lozenge');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: 'suppositories', one: 'suppository');
    String _temp4 = intl.Intl.pluralLogic(n, locale: localeName, other: 'patches', one: 'patch');
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: 'drops', one: 'drop');
    String _temp6 = intl.Intl.pluralLogic(n, locale: localeName, other: 'puffs', one: 'puff');
    String _temp7 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sprays', one: 'spray');
    String _temp8 = intl.Intl.pluralLogic(n, locale: localeName, other: 'units', one: 'unit');
    String _temp9 = intl.Intl.pluralLogic(n, locale: localeName, other: 'doses', one: 'dose');
    String _temp10 = intl.Intl.selectLogic(unit, {
      'tablet': '$_temp0',
      'capsule': '$_temp1',
      'lozenge': '$_temp2',
      'suppository': '$_temp3',
      'patch': '$_temp4',
      'drop': '$_temp5',
      'puff': '$_temp6',
      'spray': '$_temp7',
      'ml': 'ml',
      'g': 'g',
      'unit': '$_temp8',
      'dose': '$_temp9',
      'other': '$unit',
    });
    return '$_temp10';
  }

  @override
  String medicineForm(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'Tablet',
      'capsule': 'Capsule',
      'syrup': 'Syrup',
      'suspension': 'Suspension',
      'lozenge': 'Lozenge',
      'sublingual': 'Tablet under the tongue',
      'nasalSpray': 'Nasal spray',
      'eyeDrops': 'Eye drops',
      'earDrops': 'Ear drops',
      'suppository': 'Suppository',
      'cream': 'Cream',
      'ointment': 'Ointment',
      'gel': 'Gel',
      'patch': 'Patch',
      'inhaler': 'Inhaler',
      'nebulizer': 'Nebuliser',
      'injection': 'Injection',
      'ivDrip': 'Drip',
      'other': '$form',
    });
    return '$_temp0';
  }

  @override
  String medicineRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'oral': 'By mouth',
      'sublingual': 'Under the tongue',
      'nasal': 'In the nose',
      'ophthalmic': 'In the eye',
      'ophthalmicboth': 'Both eyes',
      'ophthalmicleft': 'Left eye',
      'ophthalmicright': 'Right eye',
      'otic': 'In the ear',
      'oticboth': 'Both ears',
      'oticleft': 'Left ear',
      'oticright': 'Right ear',
      'rectal': 'In the rectum',
      'vaginal': 'In the vagina',
      'topical': 'On the skin',
      'transdermal': 'On the skin',
      'inhaled': 'Breathe in',
      'subcutaneous': 'Under the skin',
      'intramuscular': 'Into a muscle',
      'intravenous': 'Into a vein',
      'other': '$route',
    });
    return '$_temp0';
  }

  @override
  String medicineDevice(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'dropperBottle': 'Dropper bottle',
      'meteredDoseInhaler': 'Inhaler',
      'meteredDoseInhalerWithSpacer': 'Inhaler and spacer',
      'dryPowderInhaler': 'Dry powder inhaler',
      'prefilledPen': 'Pen',
      'vialAndSyringe': 'Vial and syringe',
      'other': '$device',
    });
    return '$_temp0';
  }

  @override
  String medicineFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'anyTime': 'Any time',
      'beforeFood': 'Before food',
      'withFood': 'With food',
      'afterFood': 'After food',
      'other': '$food',
    });
    return '$_temp0';
  }

  @override
  String dayPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Morning',
      'midday': 'Midday',
      'evening': 'Evening',
      'night': 'Night',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String get notRecorded => 'Not recorded';

  @override
  String doseTitle(String medicine, String person) {
    return '$medicine, for $person';
  }

  @override
  String get doseAmount => 'Amount';

  @override
  String get doseStrength => 'Strength';

  @override
  String get doseHow => 'How';

  @override
  String get doseDue => 'Due';

  @override
  String get doseTook => 'I took it';

  @override
  String get doseTakenAt => 'Taken at';

  @override
  String get doseAhead => 'That time is still to come';

  @override
  String doseAlready(String time) {
    return 'You took this at $time today.';
  }

  @override
  String get doseStop => 'This dose can\'t be logged yet';

  @override
  String get doseStopWhy => 'Ask your prescriber to add what is missing. We never assume a dose.';

  @override
  String get doseTaken => 'Taken';

  @override
  String get aboveTarget => 'Above target';

  @override
  String get belowTarget => 'Below target';

  @override
  String daysOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String get notMeasuredYet => 'Not yet';

  @override
  String visitHow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'video',
      'voice': 'by phone',
      'inPerson': 'in clinic',
      'chat': 'chat',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get older => 'Older';

  @override
  String get visit => 'Visit';

  @override
  String get emergencyRequest => 'SOS';

  @override
  String get order => 'Order';

  @override
  String get consent => 'Consent';

  @override
  String speciality(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General medicine',
      'dentistry': 'Dentistry',
      'dermatology': 'Dermatology',
      'pediatrics': 'Pediatrics',
      'cardiology': 'Cardiology',
      'orthopedics': 'Orthopedics',
      'ent': 'ENT',
      'ophthalmology': 'Ophthalmology',
      'psychiatry': 'Psychiatry',
      'gastroenterology': 'Gastroenterology',
      'pulmonology': 'Pulmonology',
      'neurology': 'Neurology',
      'endocrinology': 'Endocrinology',
      'nutrition': 'Nutrition',
      'physiotherapy': 'Physiotherapy',
      'general_surgery': 'General surgery',
      'nephrology': 'Nephrology',
      'allergy': 'Allergy',
      'rheumatology': 'Rheumatology',
      'hepatology': 'Hepatology',
      'oncology': 'Oncology',
      'hematology': 'Hematology',
      'immunology': 'Immunology',
      'radiology': 'Radiology',
      'pathology': 'Pathology',
      'anaesthesiology': 'Anaesthesiology',
      'vascular': 'Vascular',
      'neurosurgery': 'Neurosurgery',
      'speech_therapy': 'Speech therapy',
      'geriatrics': 'Geriatrics',
      'emergency': 'Emergency',
      'pharmacy': 'Pharmacy',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityPlain(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General health',
      'dentistry': 'Teeth and gums',
      'dermatology': 'Skin, hair and nails',
      'pediatrics': 'Children',
      'cardiology': 'Heart',
      'orthopedics': 'Bones and joints',
      'ent': 'Ear, nose and throat',
      'ophthalmology': 'Eyes',
      'psychiatry': 'Mind and mood',
      'gastroenterology': 'Stomach and gut',
      'pulmonology': 'Lungs',
      'neurology': 'Brain and nerves',
      'endocrinology': 'Diabetes and hormones',
      'nutrition': 'Food and diet',
      'physiotherapy': 'Movement and muscles',
      'general_surgery': 'Operations',
      'nephrology': 'Kidneys',
      'allergy': 'Allergy',
      'rheumatology': 'Arthritis',
      'hepatology': 'Liver',
      'oncology': 'Cancer',
      'hematology': 'Blood',
      'immunology': 'Immune system',
      'radiology': 'Scans and X-rays',
      'pathology': 'Lab tests',
      'anaesthesiology': 'Anaesthesia',
      'vascular': 'Blood vessels',
      'neurosurgery': 'Brain and spine surgery',
      'speech_therapy': 'Speech and voice',
      'geriatrics': 'Older people',
      'emergency': 'Emergency',
      'pharmacy': 'Pharmacy',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String bodyPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'brain': 'Brain',
      'heart': 'Heart',
      'lungs': 'Lungs',
      'liver': 'Liver',
      'digestion': 'Digestion',
      'kidneys': 'Kidneys',
      'vision': 'Vision',
      'nerves': 'Nerves',
      'circulation': 'Circulation',
      'skeleton': 'Skeleton',
      'immuneSystem': 'Immune',
      'hearing': 'Hearing',
      'stomach': 'Stomach',
      'gallbladder': 'Gallbladder',
      'hormones': 'Hormones',
      'smell': 'Smell',
      'taste': 'Taste',
      'metabolism': 'Metabolism',
      'muscles': 'Muscles',
      'arteries': 'Arteries',
      'joints': 'Joints',
      'larynx': 'Larynx',
      'mouth': 'Jaw and mouth',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String payWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI',
      'card': 'Card',
      'netbanking': 'Netbanking',
      'cash': 'Cash',
      'atClinic': 'At the clinic',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String payWayHow(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'Any UPI app',
      'card': 'Credit or debit',
      'netbanking': 'Your bank\'s page',
      'cash': 'Pay the rider',
      'atClinic': 'When you are there',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String get payWith => 'Pay with';

  @override
  String get payOpenUpi => 'Open your UPI app';

  @override
  String get payAskingBank => 'Asking your bank';

  @override
  String payApprove(String amount, String who) {
    return 'Approve $amount to $who, then come back here.';
  }

  @override
  String payStay(String amount, String who) {
    return '$amount to $who. Stay here until it is done.';
  }

  @override
  String get payWaiting => 'Waiting for the answer';

  @override
  String payNumber(String number) {
    return 'Order $number, never charged twice';
  }

  @override
  String get payOpenAgain => 'Open it again';

  @override
  String get payNoAnswer => 'No answer yet';

  @override
  String get payNoAnswerWhy => 'We can\'t say yet if you paid. Check again before you pay another time.';

  @override
  String get payCheckAgain => 'Check again';

  @override
  String get payNotDone => 'Payment not completed';

  @override
  String get payTimedOut => 'Not approved in time, so nothing was charged.';

  @override
  String get payDeclined => 'Your bank said no. Nothing was charged.';

  @override
  String get payAnotherWay => 'Pay another way';

  @override
  String switchFor(String person) {
    return 'Switch for $person';
  }

  @override
  String get switchTitle => 'Switch this medicine';

  @override
  String switchFromTo(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get switchNeeds => 'This needs your prescriber';

  @override
  String switchDiffers(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $what are different.',
      one: 'The $what is different.',
    );
    return '$_temp0 Your prescriber has to approve this change.';
  }

  @override
  String get switchNoRecord => 'We have no approval record that these two are equivalent. It can\'t be switched here.';

  @override
  String get switchMadeBy => 'Made by';

  @override
  String get switchPack => 'Pack';

  @override
  String get switchPrice => 'Price';

  @override
  String switchPriceNot(String now, String before) {
    return '$now, not $before';
  }

  @override
  String switchSame(String what) {
    return 'Same $what.';
  }

  @override
  String get switchCompare => 'Compare';

  @override
  String switchField(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'strength',
      'form': 'form',
      'route': 'way to take it',
      'device': 'device',
      'pack': 'pack',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchFieldName(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'Strength',
      'form': 'Form',
      'route': 'How',
      'device': 'With',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchThen(String now, String next) {
    return '$now, then $next';
  }

  @override
  String get switchNoDevice => 'Nothing else';

  @override
  String switchRecord(String authority, String number, String day, String source) {
    return '$authority, $number, from $day. $source';
  }

  @override
  String get switchRecordMissing => 'No approval record found.';

  @override
  String get switchDo => 'Switch to this';
}
