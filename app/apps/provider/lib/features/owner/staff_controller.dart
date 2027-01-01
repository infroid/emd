import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/invites.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import '../../shared/sample_desk.dart';

@immutable
class StaffMember {
  const StaffMember(
    this.id,
    this.name,
    this.role, {
    this.since,
    this.until,
    this.passkey = true,
    this.invited = false,
    this.checked = true,
    this.held = false,
    this.ends,
    this.phone = '+91 90000 04410',
    this.hours = (from: 9 * 60, to: 17 * 60),
    this.days = const {1, 2, 3, 4, 5, 6},
    this.week = const [1, 1, 1, 1, 1, null, null],
    this.code,
  });
  final String id, name, phone;
  final StaffRole role;

  /// Here since, in minutes since midnight. Null: not here now. [until]: the end of their hours today.
  final int? since, until;
  final bool passkey, invited;

  /// The register was looked up, for a doctor or a nurse.
  final bool checked;

  /// The sign-in is stopped until the owner has talked to them.
  final bool held;

  /// The last day of somebody who only visits.
  final Day? ends;
  final ({int from, int to}) hours;

  /// Monday is 1.
  final Set<int> days;

  /// Monday to Sunday: 1 here, .5 half a day, 0 not here on a day of theirs, null still to come or free.
  final List<double?> week;

  /// What opens the door to somebody who was invited.
  final String? code;
  bool get on => since != null && !held;

  StaffMember copyWith({
    StaffRole? role,
    bool? invited,
    bool? held,
    ({int from, int to})? hours,
    Set<int>? days,
    Day? ends,
  }) => StaffMember(
    id,
    name,
    role ?? this.role,
    since: since,
    until: until,
    passkey: passkey,
    invited: invited ?? this.invited,
    checked: checked,
    held: held ?? this.held,
    ends: ends ?? this.ends,
    phone: phone,
    hours: hours ?? this.hours,
    days: days ?? this.days,
    week: week,
    code: code,
  );
}

final staffProvider = AsyncNotifierProvider.family<StaffKeeper, List<StaffMember>, Firm>(StaffKeeper.new);

class StaffKeeper extends SampleDesk<List<StaffMember>> {
  StaffKeeper(this.firm);
  final Firm firm;
  static const _h = 60, _evening = (from: 14 * 60, to: 20 * 60), _morning = (from: 8 * 60, to: 14 * 60);

  static const _owner = StaffMember('arjun', 'Dr. Arjun Kulkarni', StaffRole.doctor, since: 9 * _h + 40);
  static const _sana = StaffMember('sana', 'Sana Shaikh', StaffRole.desk, since: 8 * _h + 55, until: 20 * _h);
  static const _tara = StaffMember('tara', 'Tara Gokhale', StaffRole.billing, since: 9 * _h + 5, until: 18 * _h);
  static const _vaishali = StaffMember(
    'vaishali',
    'Vaishali More',
    StaffRole.pharmacy,
    since: 9 * _h + 30,
    until: 21 * _h,
    week: [1, 1, .5, 1, 1, null, null],
  );

  @override
  List<StaffMember> filled() => switch (firm) {
    Firm.own => const [
      StaffMember('meera', 'Dr. Meera Nair', StaffRole.doctor, since: 9 * _h + 20),
      StaffMember('ramesh', 'Ramesh Patil', StaffRole.desk, since: 9 * _h + 5, until: 20 * _h, passkey: false),
    ],
    Firm.clinic => [
      _owner,
      const StaffMember(
        'neha',
        'Dr. Neha Sheikh',
        StaffRole.doctor,
        since: 10 * _h + 25,
        week: [1, 1, 0, 1, 1, null, null],
      ),
      StaffMember(
        'priya',
        'Dr. Priya Joseph',
        StaffRole.doctor,
        since: 9 * _h + 55,
        until: 14 * _h,
        ends: Day(2026, 6, 30),
        days: const {1, 3, 5},
        week: const [1, null, 1, null, 1, null, null],
      ),
      _sana,
      const StaffMember(
        'omkar',
        'Omkar Jagtap',
        StaffRole.desk,
        passkey: false,
        hours: _evening,
        week: [1, .5, 1, 1, null, null, null],
      ),
      const StaffMember('reshma', 'Reshma Pawar', StaffRole.clinicNurse, since: 9 * _h, until: 20 * _h, passkey: false),
      _vaishali,
      _tara,
      const StaffMember('kiran', 'Kiran Bhat', StaffRole.lab, invited: true, checked: false, week: [], code: 'T7Q3'),
    ],
    Firm.hospital => const [
      _owner,
      StaffMember('meera', 'Dr. Meera Nair', StaffRole.consultant, since: 8 * _h + 50),
      StaffMember('sneha', 'Dr. Sneha Bapat', StaffRole.pathologist, since: 9 * _h + 10, until: 17 * _h),
      StaffMember('mahesh', 'Dr. Mahesh Kadam', StaffRole.scan, since: 9 * _h, until: 16 * _h),
      StaffMember('rekha', 'Rekha Iyer', StaffRole.hospital, since: 8 * _h + 30, until: 18 * _h),
      StaffMember('reshma', 'Reshma Pawar', StaffRole.nurse, since: 7 * _h + 50, until: 14 * _h, hours: _morning),
      StaffMember('joel', 'Joel Mathew', StaffRole.nurse, hours: _evening, week: [1, 1, 1, 0, null, null, null]),
      StaffMember('nilesh', 'Nilesh Gore', StaffRole.lab, since: 7 * _h + 45, until: 15 * _h, hours: _morning),
      _vaishali,
      _tara,
      _sana,
      StaffMember('ganesh', 'Ganesh Salvi', StaffRole.store, since: 9 * _h + 15, until: 17 * _h),
      StaffMember('omkar', 'Omkar Jagtap', StaffRole.desk, passkey: false, hours: _evening),
    ],
  };
  @override
  List<StaffMember> empty() => const [_owner];

  /// Somebody who came in with their code is not waited for any more.
  @override
  Future<List<StaffMember>> build() async {
    ref.listen(invitesProvider, (_, now) {
      if (state.value case final all?) state = AsyncData(_come(all, now));
    });
    return _come(await super.build(), ref.read(invitesProvider));
  }

  static List<StaffMember> _come(List<StaffMember> all, List<Invite> invites) => [
    for (final m in all) m.invited && invites.any((i) => i.code == m.code && i.used) ? m.copyWith(invited: false) : m,
  ];

  /// The code goes to the person, [place] stands on the page that it opens.
  Future<Invite> invite(String name, StaffRole role, String phone, String place) async {
    late Invite invite;
    await change((all) {
      invite = ref.read(invitesProvider.notifier).add(name, role, place);
      return [
        ...all,
        StaffMember(
          '${name.toLowerCase()}${all.length}',
          name,
          role,
          phone: phone,
          invited: true,
          checked: false,
          week: const [],
          code: invite.code,
        ),
      ];
    });
    return invite;
  }

  Future<void> set(String id, StaffMember Function(StaffMember m) to) =>
      change((all) => all.withOne((m) => m.id == id, to));

  /// By name, from a line of the log.
  Future<void> hold(String name, {required bool on}) async {
    await future;
    await change((all) => all.withOne((m) => m.name == name, (m) => m.copyWith(held: on)));
  }

  Future<void> remove(String id) => change((all) {
    ref.read(invitesProvider.notifier).drop(all.firstWhere((m) => m.id == id).code);
    return [
      for (final m in all)
        if (m.id != id) m,
    ];
  });
}

/// The jobs that a place can give a seat for.
List<StaffRole> jobsAt(Firm firm) => switch (firm) {
  Firm.own => const [StaffRole.desk, StaffRole.clinicNurse, StaffRole.doctor],
  Firm.clinic => const [
    StaffRole.doctor,
    StaffRole.desk,
    StaffRole.clinicNurse,
    StaffRole.pharmacy,
    StaffRole.billing,
    StaffRole.lab,
  ],
  Firm.hospital => const [
    StaffRole.consultant,
    StaffRole.nurse,
    StaffRole.desk,
    StaffRole.billing,
    StaffRole.pharmacy,
    StaffRole.lab,
    StaffRole.scan,
    StaffRole.store,
    StaffRole.hospital,
  ],
};
