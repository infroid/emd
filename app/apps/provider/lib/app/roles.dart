import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';

import '../shared/role.dart';
import 'screens.dart';
import 'words.dart';

/// What one app for staff is made of. [tabs] are its places in the menu, [more] every other screen it may open. A screen that is not here
/// cannot be reached from it, whatever address is typed.
class RoleApp {
  const RoleApp(this.tabs, this.more);
  final List<String> tabs, more;

  List<EmdScreen> get screens => [
    for (final (i, id) in tabs.indexed) screenNamed(id).onTab(i),
    for (final id in more) screenNamed(id).onTab(null),
  ];
}

const _me = ['stWhich', 'stPin', 'stApps', 'stOwn', 'stHelp', 'stNotices', 'stNoticesSet'];

/// For whoever works in shifts among others: the own week, and what went wrong.
const _shift = ['stWeek', 'stWrong'];
const _consult = [
  ...[
    'dxConsult',
    'dxVitals',
    'dxRx',
    'dxPlan',
    'dxPatientTrack',
    'dxPatient',
    'dxReports',
    'dxDanger',
    'dxDangerDone',
  ],
  ...[
    'dxChild',
    'dxVaccine',
    'dxSigned',
    'dxPrint',
    'dxCorrect',
    'dxLetters',
    'dxLetter',
    'dxWrite',
    'dxBlock',
    'stCall',
  ],
];
const _patientPages = ['pxBook', 'pxChat', 'pxCode', 'pxQueue', 'pxVisit', 'pxCheckin', 'pxConsent'];
const _clinicSetup = [
  'suHours',
  'suFee',
  'suHelper',
  'suPoster',
  'suCheck',
  'suImport',
  'suPatient',
  'suYou',
  'suClinic',
];
const _owner = [
  ...['owPerson', 'owRole', 'owPrices', 'owLog', 'owPlan', 'owSite'],
  ...['owTaken', 'owDue', 'owMonth', 'owDecided', 'owPay', 'owExport'],
];
const _desk = [
  ...['fdWalkIn', 'fdToken', 'fdPerson', 'fdFind', 'fdFee', 'fdReceipt', 'fdBooked', 'fdLate', 'fdTv'],
  ...['hvBoard', 'hvNew'],
];
const _bills = ['blBill', 'blNew', 'blStay', 'blClaim'];
const _store = ['skItem', 'skOrder', 'skReceive', 'skBuy'];

final roleApps = <StaffRole, RoleApp>{
  StaffRole.door: const RoleApp(
    ['stSignIn'],
    ['stCode', 'stInvite', 'stWhich', 'stPin', 'stApps', 'suHome', 'suHospital', 'suGroup', ..._clinicSetup],
  ),
  StaffRole.doctor: const RoleApp(
    ['dxToday', 'dxPatients', 'dxInbox', 'owDay', 'stMe'],
    [..._me, ..._consult, ..._patientPages, 'suHome', ..._clinicSetup, 'owClinic', 'owApprove', 'owStaff', ..._owner],
  ),
  StaffRole.clinicDoctor: const RoleApp(
    ['dxToday', 'dxPatients', 'dxInbox', 'stMe'],
    [..._me, ..._consult, ..._patientPages],
  ),
  StaffRole.consultant: const RoleApp(
    ['dxToday', 'dxRound', 'dxPatients', 'dxInbox', 'stMe'],
    [
      ..._me,
      ..._shift,
      ..._consult,
      ..._patientPages,
      ...['dxStay', 'dxDischarge', 'dxChart', 'dxNext', 'dxOperations', 'dxOperation'],
    ],
  ),
  StaffRole.homeDoctor: const RoleApp(
    ['hvToday', 'hvAsk', 'dxPatients', 'dxInbox', 'stMe'],
    [..._me, 'hvVisit', 'hvArea', 'hvMoney', ..._consult, ..._patientPages],
  ),
  StaffRole.desk: const RoleApp(
    ['fdToday', 'fdWeek', 'fdCalls', 'fdClose', 'stMe'],
    [..._me, ..._shift, ..._desk, 'fdDue'],
  ),
  StaffRole.hospitalDesk: const RoleApp(
    ['fdToday', 'blStays', 'blBills', 'fdMore', 'stMe'],
    [..._me, ..._shift, ..._desk, 'fdAdmit', 'fdAdmitForm', 'fdWeek', 'fdCalls', ..._bills, 'blClaims', 'blDay'],
  ),
  StaffRole.owner: const RoleApp(
    ['owDay', 'owApprove', 'owStaff', 'owClinic', 'stMe'],
    [..._me, ..._owner, ..._clinicSetup],
  ),
  StaffRole.hospitalOwner: const RoleApp(
    ['owDay', 'owApprove', 'owHouse', 'owStaff', 'stMe'],
    [
      ..._me,
      ...['mgHome', 'mgBeds', 'mgTheatre', 'mgDuty', 'mgMachines', 'mgWaste', 'mgWeek', 'mgQuality', 'mgLicences'],
      ...['skStock', 'skOrders', 'skAsks', ..._store],
      ..._owner,
    ],
  ),
  StaffRole.waitingRoom: const RoleApp(['fdTv'], []),
  StaffRole.nurse: const RoleApp(
    ['nuWard', 'nuRound', 'nuTheatre', 'nuHandover', 'stMe'],
    [
      ..._me,
      ..._shift,
      ...['nuBed', 'nuGive', 'nuVitals', 'nuUse', 'nuAsk', 'nuStops', 'nuChart', 'nuFirst', 'nuAccept'],
    ],
  ),
  StaffRole.clinicNurse: const RoleApp(
    ['nuQueue', 'nuAsk', 'stMe'],
    [..._me, ..._shift, 'nuVitals', 'nuHigh', 'nuTodo', 'nuJob', 'nuUse'],
  ),
  StaffRole.ownNurse: const RoleApp(
    ['hvToday', 'hvAsk', 'hvPeople', 'hvMoney', 'stMe'],
    [..._me, 'hvVisit', 'hvPerson', 'hvArea', 'nuVitals', 'nuUse'],
  ),
  StaffRole.homeNurse: const RoleApp(['hvToday', 'nuAsk', 'stMe'], [..._me, ..._shift, 'hvVisit', 'nuVitals', 'nuUse']),
  StaffRole.lab: const RoleApp(
    ['lbSamples', 'lbRound', 'lbMachines', 'stMe'],
    [..._me, ..._shift, 'lbSample', 'lbEnter', 'lbCollect'],
  ),
  StaffRole.pathologist: const RoleApp(
    ['lbVerify', 'lbSamples', 'stMe'],
    [..._me, ..._shift, 'lbSample', 'lbCheck', 'lbCallNow'],
  ),
  StaffRole.scan: const RoleApp(['lbScans', 'lbFormF', 'stMe'], [..._me, ..._shift, 'lbScanReport', 'lbForm']),
  StaffRole.pharmacy: const RoleApp(
    ['pmQueue', 'pmRefills', 'pmStock', 'pmRegister', 'stMe'],
    [..._me, ..._shift, 'pmDispense', 'pmSale', 'pmPaper', 'pmBills', 'pmBill', 'pmItem', 'pmCount', 'pmWard'],
  ),
  StaffRole.billing: const RoleApp(['blBills', 'blStays', 'blClaims', 'blDay', 'stMe'], [..._me, ..._shift, ..._bills]),
  StaffRole.store: const RoleApp(['skStock', 'skOrders', 'skAsks', 'stMe'], [..._me, ..._shift, ..._store]),
  StaffRole.hospital: const RoleApp(
    ['mgHome', 'mgBeds', 'mgDuty', 'mgMachines', 'stMe'],
    [..._me, ..._shift, 'mgLeaving', 'mgTheatre', 'mgWaste', 'mgWeek', 'mgQuality', 'mgLicences'],
  ),
  StaffRole.headOffice: const RoleApp(
    ['chBoard', 'chRules', 'chItems', 'stMe'],
    [..._me, 'chBranch', 'chNew', 'chMove'],
  ),
  StaffRole.console: const RoleApp(['emHome', 'emClinics', 'stMe'], [..._me, 'emCheck', 'emClinic', 'emGlass']),
  StaffRole.patientPages: const RoleApp([], _patientPages),
};

/// The app that a web address belongs to: `/desk` is the front desk. A place in the menu of one app goes before a screen that several
/// share. Null: none, so the door opens.
StaffRole? roleAt(String address) {
  final path = Uri.parse(address).path;
  // The doctor can look at these pages too. Whoever comes with a link is the patient.
  if (_patientPages.any((id) => screenNamed(id).fits(path))) return StaffRole.patientPages;
  for (final ids in [(RoleApp app) => app.tabs, (RoleApp app) => app.more]) {
    for (final MapEntry(key: role, value: app) in roleApps.entries) {
      if (ids(app).any((id) => screenNamed(id).fits(path))) return role;
    }
  }
  return null;
}

/// The icon of each place in a menu. Its word is `tab` in the words of the app.
const _icons = {
  'dxToday': EmdIcons.calendar4,
  'dxInbox': EmdIcons.chatHeart,
  'dxPatients': EmdIcons.people,
  'dxRound': EmdIcons.clipboard2Pulse,
  'owDay': EmdIcons.graphUp,
  'owApprove': EmdIcons.checkCircle,
  'owStaff': EmdIcons.people,
  'owClinic': EmdIcons.shop,
  'owHouse': EmdIcons.hospital,
  'fdToday': EmdIcons.people,
  'fdWeek': EmdIcons.calendar3,
  'fdCalls': EmdIcons.telephone,
  'fdClose': EmdIcons.cash,
  'fdMore': EmdIcons.grid,
  'hvToday': EmdIcons.scooter,
  'hvAsk': EmdIcons.inbox,
  'hvPeople': EmdIcons.people,
  'hvMoney': EmdIcons.cash,
  'nuWard': EmdIcons.grid,
  'nuRound': EmdIcons.capsule,
  'nuTheatre': EmdIcons.scissors,
  'nuHandover': EmdIcons.arrowRepeat,
  'nuQueue': EmdIcons.people,
  'nuAsk': EmdIcons.boxSeam,
  'lbSamples': EmdIcons.eyedropper,
  'lbRound': EmdIcons.personWalking,
  'lbMachines': EmdIcons.speedometer2,
  'lbVerify': EmdIcons.check2All,
  'lbScans': EmdIcons.image,
  'lbFormF': EmdIcons.journalText,
  'pmQueue': EmdIcons.bag,
  'pmRefills': EmdIcons.arrowRepeat,
  'pmStock': EmdIcons.boxSeam,
  'pmRegister': EmdIcons.journalText,
  'blBills': EmdIcons.receipt,
  'blStays': EmdIcons.building,
  'blClaims': EmdIcons.umbrella,
  'blDay': EmdIcons.cash,
  'skStock': EmdIcons.boxSeam,
  'skOrders': EmdIcons.truckFront,
  'skAsks': EmdIcons.inbox,
  'mgHome': EmdIcons.house,
  'mgBeds': EmdIcons.grid,
  'mgDuty': EmdIcons.people,
  'mgMachines': EmdIcons.speedometer2,
  'chBoard': EmdIcons.diagram3,
  'chRules': EmdIcons.sliders,
  'chItems': EmdIcons.tag,
  'emHome': EmdIcons.inbox,
  'emClinics': EmdIcons.hospital,
  'stMe': EmdIcons.person,
};

List<TabItem> tabsOf(AppWords w, StaffRole role) {
  final tabs = roleApps[role]!.tabs;
  // a doctor who owns the clinic has a day of their own, for them this page is the clinic
  String word(String id) => id == 'owDay' && role != StaffRole.doctor ? 'owToday' : id;
  // one place alone needs no menu
  return tabs.length < 2 ? const [] : [for (final id in tabs) TabItem(w.tab(word(id)), icon: _icons[id]!)];
}
