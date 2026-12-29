import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/role.dart';
import '../../shared/sample_desk.dart';

/// The day in numbers. No name of a patient is in it.
@immutable
class OwnerDay {
  const OwnerDay({
    required this.taken,
    required this.due,
    required this.seen,
    required this.waiting,
    required this.missed,
    required this.week,
    required this.doctors,
  });

  /// In rupees.
  final int taken, due;
  final int seen, waiting, missed;

  /// What came in on the last seven days, in thousands of rupees.
  final List<double> week;

  /// Name, how many were seen, and the usual wait in minutes.
  final List<(String name, int seen, int wait)> doctors;
}

final ownerDayProvider = AsyncNotifierProvider<OwnerDayKeeper, OwnerDay>(OwnerDayKeeper.new);

class OwnerDayKeeper extends SampleDesk<OwnerDay> {
  @override
  OwnerDay filled() => const OwnerDay(
    taken: 14700,
    due: 2200,
    seen: 22,
    waiting: 9,
    missed: 2,
    week: [16.4, 18.1, 12.6, 0, 17.2, 19.8, 14.7],
    doctors: [('Dr. Arjun Kulkarni', 10, 18), ('Dr. Neha Sheikh', 5, 41), ('Dr. Priya Joseph', 7, 15)],
  );
  @override
  OwnerDay empty() =>
      const OwnerDay(taken: 0, due: 0, seen: 0, waiting: 0, missed: 0, week: [0, 0, 0, 0, 0, 0, 0], doctors: []);
}

enum AskKind { refund, access, stock, copy, price }

/// Something that only the owner may say yes to. Whoever prepared it can never release it.
@immutable
class OwnerAsk {
  const OwnerAsk(this.id, this.kind, this.who, this.role, this.what, this.why, {this.sum});
  final String id, who, what, why;
  final AskKind kind;
  final StaffRole role;

  /// In rupees.
  final int? sum;

  Obj get obj => switch (kind) {
    AskKind.refund => Obj.cash,
    AskKind.access => Obj.key,
    AskKind.stock => Obj.box,
    AskKind.copy => Obj.records,
    AskKind.price => Obj.pricetag,
  };
}

final asksProvider = AsyncNotifierProvider<AsksKeeper, List<OwnerAsk>>(AsksKeeper.new);

class AsksKeeper extends SampleDesk<List<OwnerAsk>> {
  @override
  List<OwnerAsk> filled() => const [
    OwnerAsk(
      '1',
      AskKind.access,
      'Neha Kulkarni',
      StaffRole.console,
      'One prescription, 30 minutes, read only',
      'Ticket 2291: the PDF shows the wrong dose',
    ),
    OwnerAsk(
      '2',
      AskKind.refund,
      'Tara Gokhale',
      StaffRole.billing,
      'Visit on 11 Jun, paid by UPI',
      'The doctor was away, the visit did not happen',
      sum: 500,
    ),
    OwnerAsk(
      '3',
      AskKind.stock,
      'Vaishali More',
      StaffRole.pharmacy,
      '2 strips of Amlodipine 5 mg less than counted',
      'Broken in the box',
    ),
    OwnerAsk(
      '4',
      AskKind.copy,
      'Sana Shaikh',
      StaffRole.desk,
      'Record copy for Sushma Kadam',
      'She asked at the desk. Due by Sunday',
    ),
  ];
  @override
  List<OwnerAsk> empty() => const [];

  Future<void> answer(String id) => change(
    (all) => [
      for (final a in all)
        if (a.id != id) a,
    ],
  );
}

@immutable
class StaffMember {
  const StaffMember(
    this.id,
    this.name,
    this.role, {
    this.on = true,
    this.until,
    this.passkey = true,
    this.invited = false,
    this.checked = true,
    this.ends,
  });
  final String id, name;
  final StaffRole role;

  /// On duty now.
  final bool on;

  /// Minutes since midnight.
  final int? until;
  final bool passkey, invited;

  /// The register was looked up, for a doctor or a nurse.
  final bool checked;

  /// The last day of somebody who only visits.
  final String? ends;
}

final staffProvider = AsyncNotifierProvider<StaffKeeper, List<StaffMember>>(StaffKeeper.new);

class StaffKeeper extends SampleDesk<List<StaffMember>> {
  @override
  List<StaffMember> filled() => const [
    StaffMember('arjun', 'Dr. Arjun Kulkarni', StaffRole.doctor),
    StaffMember('neha', 'Dr. Neha Sheikh', StaffRole.doctor),
    StaffMember('priya', 'Dr. Priya Joseph', StaffRole.doctor, on: false, ends: '30 Jun'),
    StaffMember('sana', 'Sana Shaikh', StaffRole.desk, until: 20 * 60),
    StaffMember('omkar', 'Omkar Jagtap', StaffRole.desk, on: false, passkey: false),
    StaffMember('reshma', 'Reshma Pawar', StaffRole.clinicNurse, until: 20 * 60, passkey: false),
    StaffMember('vaishali', 'Vaishali More', StaffRole.pharmacy, until: 21 * 60),
    StaffMember('tara', 'Tara Gokhale', StaffRole.billing, until: 18 * 60),
    StaffMember('kiran', 'Kiran Bhat', StaffRole.lab, invited: true, on: false, checked: false),
  ];
  @override
  List<StaffMember> empty() => const [StaffMember('arjun', 'Dr. Arjun Kulkarni', StaffRole.doctor)];

  Future<void> invite(String name, StaffRole role) =>
      change((all) => [...all, StaffMember(name.toLowerCase(), name, role, invited: true, on: false, checked: false)]);

  Future<void> remove(String id) => change(
    (all) => [
      for (final m in all)
        if (m.id != id) m,
    ],
  );
}

/// What a kind of work may do. The clinic can take rights away or give some, but never above the line that EMD has drawn: a desk that
/// reads prescriptions cannot be switched on.
enum Right { book, vitals, readRx, signRx, takeFee, refund, dayTotal, invite }

/// [fixed] rights cannot be changed by a clinic.
typedef Grant = ({bool on, bool fixed});

const rightRoles = [StaffRole.doctor, StaffRole.clinicNurse, StaffRole.desk, StaffRole.billing, StaffRole.pharmacy];

final rightsProvider = AsyncNotifierProvider<RightsKeeper, Map<(StaffRole, Right), Grant>>(RightsKeeper.new);

class RightsKeeper extends SampleDesk<Map<(StaffRole, Right), Grant>> {
  /// Yes, yes and fixed, no and fixed, no.
  static const _y = (on: true, fixed: false),
      _yy = (on: true, fixed: true),
      _nn = (on: false, fixed: true),
      _n = (on: false, fixed: false);
  static const _table = <Right, List<Grant>>{
    Right.book: [_y, _y, _yy, _n, _nn],
    Right.vitals: [_yy, _yy, _nn, _nn, _nn],
    Right.readRx: [_yy, _yy, _nn, _nn, _yy],
    Right.signRx: [_yy, _nn, _nn, _nn, _nn],
    Right.takeFee: [_n, _n, _y, _yy, _y],
    Right.refund: [_nn, _nn, _n, _y, _nn],
    Right.dayTotal: [_n, _nn, _n, _y, _nn],
    Right.invite: [_n, _nn, _nn, _nn, _nn],
  };

  @override
  Map<(StaffRole, Right), Grant> filled() => {
    for (final MapEntry(key: right, value: grants) in _table.entries)
      for (final (i, g) in grants.indexed) (rightRoles[i], right): g,
  };
  @override
  Map<(StaffRole, Right), Grant> empty() => filled();

  Future<void> save(Map<(StaffRole, Right), bool> changed) => change(
    (now) => {
      for (final MapEntry(:key, :value) in now.entries) key: (on: changed[key] ?? value.on, fixed: value.fixed),
    },
  );
}
