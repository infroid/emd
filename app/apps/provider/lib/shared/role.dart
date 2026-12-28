import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// The apps for staff. One person at work sees one of them, and it holds only the screens of that job: `docs/personas.md`.
enum StaffRole {
  /// Before anybody is signed in.
  door(Obj.key),

  /// A doctor with a clinic of their own, who is also its owner.
  doctor(Obj.stethoscope),

  /// A doctor among others, with patients on a ward.
  consultant(Obj.doctor),
  desk(Obj.bell),
  owner(Obj.shop),
  waitingRoom(Obj.people),
  nurse(Obj.bed),
  clinicNurse(Obj.injection),
  lab(Obj.lab),

  /// The second pair of eyes on a report.
  pathologist(Obj.report),
  scan(Obj.xray),
  pharmacy(Obj.pillbottle),
  billing(Obj.receipt),
  store(Obj.box),
  hospital(Obj.hospital),
  headOffice(Obj.home),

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
}

/// The app that is open. Null: the one this build was made for, or the door.
final roleProvider = NotifierProvider<RoleKeeper, StaffRole?>(RoleKeeper.new);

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
  Seat(StaffRole.consultant, 'Dr. Arjun Kulkarni', 'Asha Hospital, Pune'),
  Seat(StaffRole.desk, 'Sana Shaikh', 'Asha Clinic', until: 20 * 60),
  Seat(StaffRole.owner, 'Dr. Arjun Kulkarni', 'Asha Clinic'),
  Seat(StaffRole.waitingRoom, 'Screen 1', 'Asha Clinic'),
  Seat(StaffRole.nurse, 'Reshma Pawar', 'Asha Hospital, Ward B', until: 14 * 60),
  Seat(StaffRole.clinicNurse, 'Priya Jadhav', 'Asha Clinic', until: 20 * 60),
  Seat(StaffRole.lab, 'Nilesh Gore', 'Asha Hospital, Lab', until: 15 * 60),
  Seat(StaffRole.pathologist, 'Dr. Sneha Bapat', 'Asha Hospital, Lab'),
  Seat(StaffRole.scan, 'Mahesh Kadam', 'Asha Hospital, Scan room', until: 16 * 60),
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
  const RoleScope(this.role, {super.key, required super.child});
  final StaffRole role;

  static StaffRole of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleScope>()?.role ?? StaffRole.door;

  @override
  bool updateShouldNotify(RoleScope old) => old.role != role;
}
