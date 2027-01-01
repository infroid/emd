import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

enum Shift {
  morning(8 * 60, 14 * 60),
  evening(14 * 60, 20 * 60),
  night(20 * 60, 8 * 60);

  const Shift(this.from, this.to);

  /// Minutes since midnight.
  final int from, to;
}

/// The nurses of one ward today: how many are here, and how many it needs.
typedef DutyRow = ({String ward, Map<Shift, (int here, int need)> shifts});

/// One person and the seven days from today. Null: off.
@immutable
class RosterLine {
  const RosterLine(this.person, this.ward, this.days, {this.leave = const {}});
  final String person, ward;
  final List<Shift?> days;

  /// Which of the days are leave.
  final Set<int> leave;

  /// Hours between two shifts. For a lawyer to confirm.
  static const enough = 11;

  /// Hours of rest before the shift of [day], and after it. Null: free on the other side. Under [enough] it is too short.
  int? rest(int day, Shift shift) {
    int hours(Shift a, Shift b) => (24 * 60 + b.from - a.from - 6 * 60 - (a == Shift.night ? 6 * 60 : 0)) ~/ 60;
    final before = day > 0 ? days[day - 1] : null, after = day < days.length - 1 ? days[day + 1] : null;
    final gaps = [if (before != null) hours(before, shift), if (after != null) hours(shift, after)];
    return gaps.isEmpty ? null : gaps.reduce((a, b) => a < b ? a : b);
  }

  RosterLine withDay(int day, Shift? shift, {bool leave = false}) => RosterLine(person, ward, [
    for (final (i, s) in days.indexed) i == day ? shift : s,
  ], leave: leave ? {...this.leave, day} : ({...this.leave}..remove(day)));
}

/// "Can you come?" The first yes gets it.
@immutable
class DutyAsk {
  const DutyAsk(this.person, this.day, this.shift, this.ward, {this.yes});
  final String person, ward;

  /// Days from today.
  final int day;
  final Shift shift;

  /// Null: no answer yet.
  final bool? yes;
}

/// Somebody asks for free days, or to give a shift to somebody else.
@immutable
class LeaveAsk {
  const LeaveAsk(this.person, this.first, this.last, this.why, {this.takes, this.yes});
  final String person, why;
  final Day first, last;

  /// Who would take the shift instead. Null: it is leave.
  final String? takes;
  final bool? yes;
}

@immutable
class Duty {
  const Duty(this.rows, {this.roster = const [], this.asks = const [], this.leaves = const []});
  final List<DutyRow> rows;
  final List<RosterLine> roster;
  final List<DutyAsk> asks;
  final List<LeaveAsk> leaves;

  /// The free nurses were asked to fill the gap of tonight.
  bool get asked => asks.any((a) => a.day == 0);

  Iterable<(String, Shift)> get gaps => [
    for (final r in rows)
      for (final MapEntry(:key, :value) in r.shifts.entries)
        if (value.$1 < value.$2) (r.ward, key),
  ];

  /// Who can fill a gap of today: of the same ward, free today and not on leave, with enough rest before the next shift. [hours]: of that
  /// rest, null without a shift tomorrow. For a clinician to confirm: who else is trained for a ward.
  List<({String person, int? hours})> rested(String ward, Shift shift) => [
    for (final r in roster)
      if (r.ward == ward && r.days.first == null && !r.leave.contains(0))
        if (r.rest(0, shift) case final hours when hours == null || hours >= RosterLine.enough)
          (person: r.person, hours: hours),
  ];

  /// Leave that waits for an answer.
  List<LeaveAsk> get waiting => [
    for (final l in leaves)
      if (l.yes == null) l,
  ];

  /// Who works in [ward] today: first the people of the plan, then made-up colleagues, as many as the count says.
  List<String> here(String ward, Shift shift) {
    final n = rows.where((r) => r.ward == ward).firstOrNull?.shifts[shift]?.$1 ?? 0;
    final at = rows.indexWhere((r) => r.ward == ward) * 3 + shift.index;
    return [
      for (final r in roster)
        if (r.ward == ward && r.days.first == shift) r.person,
      for (var i = 0; i < n; i++) '${_first[(at * 5 + i) % _first.length]} ${_last[(at + i * 3) % _last.length]}',
    ].take(n).toList();
  }

  static const _first = [
    'Asha',
    'Bina',
    'Celine',
    'Dilip',
    'Elsa',
    'Firoz',
    'Gauri',
    'Hina',
    'Jyoti',
    'Kiran',
    'Lalit',
  ];
  static const _last = ['Salvi', 'Mathew', 'Khan', 'Gaware', 'Dsilva', 'Rane', 'Koli'];

  Duty copyWith({List<DutyRow>? rows, List<RosterLine>? roster, List<DutyAsk>? asks, List<LeaveAsk>? leaves}) =>
      Duty(rows ?? this.rows, roster: roster ?? this.roster, asks: asks ?? this.asks, leaves: leaves ?? this.leaves);
}

final dutyProvider = AsyncNotifierProvider<DutyKeeper, Duty>(DutyKeeper.new);

class DutyKeeper extends SampleDesk<Duty> {
  static const _m = Shift.morning, _e = Shift.evening, _n = Shift.night;

  @override
  Duty filled() => Duty(
    const [
      (ward: 'Emergency', shifts: {_m: (3, 3), _e: (3, 3), _n: (2, 2)}),
      (ward: 'General', shifts: {_m: (5, 5), _e: (4, 4), _n: (3, 3)}),
      (ward: 'Ward 3', shifts: {_m: (4, 4), _e: (4, 4), _n: (3, 3)}),
      (ward: 'ICU', shifts: {_m: (4, 4), _e: (4, 4), _n: (3, 4)}),
      (ward: 'Theatre', shifts: {_m: (5, 5), _e: (3, 3), _n: (1, 1)}),
    ],
    roster: const [
      RosterLine('Reshma Pawar', 'Ward 3', [_m, _m, null, _e, _e, _n, null]),
      RosterLine('Rita Dsouza', 'Ward 3', [null, _e, _m, _m, null, _e, _n]),
      RosterLine('Joel Mathew', 'ICU', [null, _n, _n, null, _m, _m, _e]),
      RosterLine('Deepa Pillai', 'ICU', [null, null, _m, _m, _e, _e, null]),
      RosterLine('Nikhil Jadhav', 'Emergency', [null, _m, _e, _n, null, _m, _m]),
      RosterLine('Sunil Bhat', 'General', [_e, null, _m, _m, _e, null, _n]),
      RosterLine('Leena Thomas', 'General', [_n, null, null, _m, _m, _e, null], leave: {1, 2}),
    ],
    asks: const [DutyAsk('Reshma Pawar', 2, _e, 'Ward 3')],
    leaves: [LeaveAsk('Sana Shaikh', Day(2026, 6, 18), Day(2026, 6, 19), 'Wedding in the family')],
  );
  @override
  Duty empty() => const Duty([]);

  /// Asks whoever is free and rested to fill the gap of tonight.
  Future<void> ask() => change((d) {
    final gap = d.gaps.first;
    return d.copyWith(
      asks: [...d.asks, for (final f in d.rested(gap.$1, gap.$2)) DutyAsk(f.person, 0, gap.$2, gap.$1)],
    );
  });

  /// A yes puts the shift into the plan, and the gap of tonight closes.
  Future<void> answer(DutyAsk ask, {required bool yes}) => change((d) {
    final asks = d.asks.withOne((a) => a == ask, (a) => DutyAsk(a.person, a.day, a.shift, a.ward, yes: yes));
    if (!yes) return d.copyWith(asks: asks);
    return d.copyWith(
      asks: asks,
      roster: d.roster.withOne((r) => r.person == ask.person, (r) => r.withDay(ask.day, ask.shift)),
      rows: ask.day > 0
          ? null
          : d.rows.withOne(
              (r) => r.ward == ask.ward,
              (r) => (
                ward: r.ward,
                shifts: {...r.shifts, ask.shift: (r.shifts[ask.shift]!.$1 + 1, r.shifts[ask.shift]!.$2)},
              ),
            ),
    );
  });

  Future<void> plan(String person, int day, Shift? shift, {bool leave = false}) => change(
    (d) => d.copyWith(roster: d.roster.withOne((r) => r.person == person, (r) => r.withDay(day, shift, leave: leave))),
  );

  Future<void> askLeave(LeaveAsk ask) => change((d) => d.copyWith(leaves: [...d.leaves, ask]));

  /// The manager answers. A yes changes the plan of the seven days.
  Future<void> decide(LeaveAsk ask, Day today, {required bool yes}) => change((d) {
    final leaves = d.leaves.withOne(
      (l) => l == ask,
      (l) => LeaveAsk(l.person, l.first, l.last, l.why, takes: l.takes, yes: yes),
    );
    if (!yes) return d.copyWith(leaves: leaves);
    var roster = d.roster;
    for (var i = 0; i < 7; i++) {
      final day = today.add(i);
      if (day.since(ask.first) < 0 || day.since(ask.last) > 0) continue;
      final shift = roster.where((r) => r.person == ask.person).firstOrNull?.days[i];
      roster = roster.withOne((r) => r.person == ask.person, (r) => r.withDay(i, null, leave: ask.takes == null));
      if (ask.takes case final other?) roster = roster.withOne((r) => r.person == other, (r) => r.withDay(i, shift));
    }
    return d.copyWith(leaves: leaves, roster: roster);
  });
}
