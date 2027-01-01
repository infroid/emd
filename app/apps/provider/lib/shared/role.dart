import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'staff_app.dart';

export 'staff_app.dart';

/// What a person does at work, and where. It decides which screens the app holds: `docs/personas.md`. Which roles share one app on the
/// phone is in [StaffApp].
enum StaffRole {
  /// Before anybody is signed in.
  door(Obj.key),

  /// A doctor with a clinic of their own, who is also its owner.
  doctor(Obj.stethoscope),

  /// A doctor who works in the clinic of somebody else: no fees, no settings.
  clinicDoctor(Obj.stethoscope),

  /// A doctor among others, with patients on a ward.
  consultant(Obj.doctor),

  /// A doctor on the way to patients at home.
  homeDoctor(Obj.scooter),
  desk(Obj.deskbell),

  /// The reception of a hospital: the queue, and also stays, bills and claims.
  hospitalDesk(Obj.deskbell),
  owner(Obj.shop),

  /// Owns a hospital: the clinic owner's pages, and every department of the house in numbers.
  hospitalOwner(Obj.hospital),
  waitingRoom(Obj.tv),
  nurse(Obj.bed),
  clinicNurse(Obj.nurse),

  /// A nurse on their own: takes requests, sets the fee.
  ownNurse(Obj.scooter),

  /// A nurse of a home-care team: the team plans the visits.
  homeNurse(Obj.home),
  lab(Obj.lab),

  /// The second pair of eyes on a report.
  pathologist(Obj.report),
  scan(Obj.xray),
  pharmacy(Obj.pillbottle),
  billing(Obj.receipt),
  store(Obj.box),
  hospital(Obj.hospital),
  headOffice(Obj.pin),

  /// EMD's own people.
  console(Obj.headset),

  /// What a patient without the app opens from a link.
  patientPages(Obj.mobile);

  const StaffRole(this.obj);

  /// Stands for the app everywhere: on the rail, in the list of apps.
  final Obj obj;

  /// The ones a person can be given a seat in.
  static List<StaffRole> get jobs => [
    for (final r in values)
      if (r != door && r != patientPages) r,
  ];

  bool get isDoctor => this == doctor || this == clinicDoctor || this == consultant || this == homeDoctor;

  /// Counts, never the name of a patient: nobody needs it to own a hospital.
  bool get seesNumbersOnly => this == hospitalOwner || this == headOffice;
}

/// The app that is open. Null: the one this build was made for, or the door.
final roleProvider = NotifierProvider<RoleKeeper, StaffRole?>(RoleKeeper.new);

/// The screen is locked: the app holds the page for the PIN and nothing else, so neither Back nor an address leads behind it. On the
/// phone it ends with the app. The server has to close the session too: see OPEN.md.
final lockedProvider = NotifierProvider<LockKeeper, bool>(LockKeeper.new);

class LockKeeper extends Notifier<bool> {
  @override
  bool build() => false;
  void lock() => state = true;
  void open() => state = false;
}

class RoleKeeper extends Notifier<StaffRole?> {
  @override
  StaffRole? build() => null;

  /// Goes to another app. The pretend server has no seats yet, so it opens a session of its own.
  void go(StaffRole role) {
    if (usesMock && ref.read(sessionProvider) == null) ref.read(sessionProvider.notifier).open('sample');
    state = role;
  }
}

/// Who sits in the seat, where, and until when today. Samples: the seats come from the server with the sign-in.
@immutable
class Seat {
  const Seat(this.role, this.person, this.place, {this.until});
  final StaffRole role;
  final String person, place;

  /// Minutes since midnight. Null: no shift.
  final int? until;
}

const _seats = [
  Seat(StaffRole.doctor, 'Dr. Meera Nair', 'Nair Family Clinic'),
  Seat(StaffRole.clinicDoctor, 'Dr. Meera Nair', 'Asha Clinic', until: 17 * 60),
  Seat(StaffRole.consultant, 'Dr. Meera Nair', 'Asha Hospital, Pune'),
  Seat(StaffRole.homeDoctor, 'Dr. Meera Nair', 'Home visits, Pune'),
  Seat(StaffRole.desk, 'Sana Shaikh', 'Asha Clinic', until: 20 * 60),
  Seat(StaffRole.hospitalDesk, 'Sana Shaikh', 'Asha Hospital, Pune', until: 20 * 60),
  Seat(StaffRole.owner, 'Dr. Arjun Kulkarni', 'Asha Clinic'),
  Seat(StaffRole.hospitalOwner, 'Dr. Arjun Kulkarni', 'Asha Hospital, Pune'),
  Seat(StaffRole.waitingRoom, 'Screen 1', 'Asha Clinic'),
  Seat(StaffRole.nurse, 'Reshma Pawar', 'Asha Hospital, Ward 3', until: 14 * 60),
  Seat(StaffRole.clinicNurse, 'Reshma Pawar', 'Asha Clinic', until: 20 * 60),
  Seat(StaffRole.ownNurse, 'Reshma Pawar', 'Home visits, Pune'),
  Seat(StaffRole.homeNurse, 'Reshma Pawar', 'Asha Home Care', until: 18 * 60),
  Seat(StaffRole.lab, 'Nilesh Gore', 'Asha Hospital, Lab', until: 15 * 60),
  Seat(StaffRole.pathologist, 'Dr. Sneha Bapat', 'Asha Hospital, Lab'),
  Seat(StaffRole.scan, 'Dr. Mahesh Kadam', 'Asha Hospital, Scan room', until: 16 * 60),
  Seat(StaffRole.pharmacy, 'Vaishali More', 'Asha Pharmacy', until: 21 * 60),
  Seat(StaffRole.billing, 'Tara Gokhale', 'Asha Hospital, Counter 2', until: 18 * 60),
  Seat(StaffRole.store, 'Ganesh Salvi', 'Asha Hospital, Main store', until: 17 * 60),
  Seat(StaffRole.hospital, 'Rekha Iyer', 'Asha Hospital, Pune'),
  Seat(StaffRole.headOffice, 'Vivek Rane', 'Asha Health, 4 branches'),
  Seat(StaffRole.console, 'Neha Kulkarni', 'EMD support'),
];

Seat seatOf(StaffRole role) => _seats.firstWhere((s) => s.role == role, orElse: () => Seat(role, '', ''));

extension RoleWords on BuildContext {
  /// "Front desk", "Nurse".
  String roleName(StaffRole role) => words.roleName(role.name);
}

/// Which app is open, for a page that several apps share. It stands above all pages.
class RoleScope extends InheritedWidget {
  const RoleScope(this.role, {super.key, this.app, required super.child});
  final StaffRole role;

  /// The app of this build. Null: all of them in one, on the web and in the preview.
  final StaffApp? app;

  /// The app that [role] is a part of. Null at the door of all apps.
  static StaffApp? appOf(BuildContext context) => buildOf(context) ?? StaffApp.of(RoleScope.of(context));

  /// The app this build is, and nothing guessed from the role. Null: all in one.
  static StaffApp? buildOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<RoleScope>()?.app;

  /// The computer that several people share, each with a PIN, is the one of the reception.
  static bool sharesScreen(BuildContext context) => const {null, StaffApp.reception}.contains(buildOf(context));

  static StaffRole of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleScope>()?.role ?? StaffRole.door;

  @override
  bool updateShouldNotify(RoleScope old) => old.role != role || old.app != app;
}
