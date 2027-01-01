import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bills.dart';
import 'money_samples.dart';
import 'queue.dart';
import 'role.dart';
import 'sample_desk.dart';
import 'without_internet.dart';

/// Whose book it is: a doctor alone, the clinic with a team, or the hospital. The owner and the desk of one place read the same one, so
/// that their numbers can never differ.
enum Firm { own, clinic, hospital }

extension FirmOfRole on StaffRole {
  Firm get firm => switch (this) {
    StaffRole.doctor || StaffRole.door => Firm.own,
    StaffRole.owner || StaffRole.desk || StaffRole.clinicDoctor || StaffRole.clinicNurse => Firm.clinic,
    _ => Firm.hospital,
  };
}

enum PayWay {
  upi,
  cash,
  card,

  /// Straight to the account: an insurer, or the government.
  bank;

  /// What somebody at a counter can pay with.
  static const counter = [upi, cash, card];
}

/// Where money comes from.
enum Part { visits, stays, pharmacy, lab, insurers }

/// One payment. Money that went back is a payment below zero: a line is never taken out.
@immutable
class Taking {
  const Taking(
    this.who,
    this.what,
    this.rupees,
    this.way,
    this.at,
    this.by, {
    this.no = '',
    this.part = Part.visits,
    this.why,
  });
  final String who, what, by;

  /// The token or the bill: "A13", "4127".
  final String no;
  final int rupees;
  final PayWay way;
  final DateTime at;
  final Part part;

  /// Why it went back, or what the counter wrote down.
  final String? why;
}

/// Somebody still owes something.
@immutable
class OpenDue {
  const OpenDue(this.no, this.who, this.what, this.rupees, this.since, {this.reminded = false});
  final String no, who, what;
  final int rupees;
  final Day since;

  /// It stands on the list of calls.
  final bool reminded;
}

enum SpentOn { pay, supplies, rent, power, repair, small }

@immutable
class Spent {
  const Spent(this.on, this.rupees, this.day, this.by, {this.what = '', this.drawer = false, this.bill = false});
  final SpentOn on;
  final int rupees;
  final Day day;
  final String by, what;

  /// Paid with the cash of the drawer, so it is missing there at the end of the day.
  final bool drawer;

  /// There is a picture of the bill.
  final bool bill;
}

/// The cash went from one pair of hands to the next, counted.
typedef DrawerPass = ({String from, String to, int rupees, DateTime at});

/// The day is closed: what was counted in the drawer, what the [list] said, and why they differ.
typedef DayEnd = ({Day day, String by, int counted, int list, String? why});

@immutable
class MoneyBook {
  const MoneyBook(
    this.first, {
    this.taken = const [],
    this.due = const [],
    this.spent = const [],
    this.shares = const {},
    this.passes = const [],
    this.ends = const [],
  });

  /// The first day that the book knows.
  final Day first;

  /// The newest is first.
  final List<Taking> taken;

  /// What is left from earlier days. Whoever owes for today is in [stillDueProvider].
  final List<OpenDue> due;
  final List<Spent> spent;

  /// What a visiting doctor gets of their visits, in percent. By the letter of their tokens.
  final Map<String, int> shares;
  final List<DrawerPass> passes;
  final List<DayEnd> ends;
  DayEnd? endOf(Day day) => ends.where((e) => e.day == day).firstOrNull;

  /// Money that arrived without a bill or a token.
  List<Taking> loose(Day day) => [
    for (final t in on(day))
      if (t.no.isEmpty && t.who.isEmpty) t,
  ];

  List<Taking> between(Day from, Day to) => [
    for (final t in taken)
      if (t.at.indiaDay.since(from) >= 0 && t.at.indiaDay.since(to) <= 0) t,
  ];
  List<Taking> on(Day day) => between(day, day);
  List<Spent> spentBetween(Day from, Day to) => [
    for (final s in spent)
      if (s.day.since(from) >= 0 && s.day.since(to) <= 0) s,
  ];

  /// What has to lie in the drawer now.
  int drawer(Day day) =>
      on(day).where((t) => t.way == PayWay.cash).rupees -
      spent.where((s) => s.drawer && s.day == day).fold(0, (n, s) => n + s.rupees);

  MoneyBook copyWith({
    List<Taking>? taken,
    List<OpenDue>? due,
    List<Spent>? spent,
    Map<String, int>? shares,
    List<DrawerPass>? passes,
    List<DayEnd>? ends,
  }) => MoneyBook(
    first,
    taken: taken ?? this.taken,
    due: due ?? this.due,
    spent: spent ?? this.spent,
    shares: shares ?? this.shares,
    passes: passes ?? this.passes,
    ends: ends ?? this.ends,
  );
}

extension SumOfTakings on Iterable<Taking> {
  int get rupees => fold(0, (n, t) => n + t.rupees);
}

final moneyProvider = AsyncNotifierProvider.family<MoneyKeeper, MoneyBook, Firm>(MoneyKeeper.new);

class MoneyKeeper extends SampleDesk<MoneyBook> with OnDevice {
  MoneyKeeper(this.firm);
  final Firm firm;
  @override
  Object get copyOf => firm;
  DateTime get _now => ref.read(clockProvider).now();

  @override
  MoneyBook filled() => sampleBook(firm);
  @override
  MoneyBook empty() => MoneyBook(_now.indiaDay);

  /// Cash lies in the drawer, with or without internet. Everything else is there when the bank has said so.
  Future<void> _put(PayWay way, MoneyBook Function(MoneyBook b) next, {String? waits}) =>
      way == PayWay.cash ? write(next, waits: waits) : change(next);

  /// Somebody paid. Whoever takes it has it in the hand, or has seen it arrive.
  Future<void> take(
    String who,
    String what,
    int rupees,
    PayWay way, {
    required String by,
    String no = '',
    Part part = Part.visits,
  }) async {
    await future;
    await _put(
      way,
      (b) => b.copyWith(
        taken: [
          Taking(who, what, rupees, way, _now, by, no: no, part: part),
          ...b.taken,
        ],
      ),
    );
  }

  /// Money goes back the way it came.
  Future<void> giveBack(
    String who,
    String what,
    int rupees,
    PayWay way, {
    required String by,
    String no = '',
    String? why,
  }) async {
    await future;
    await change(
      (b) => b.copyWith(
        taken: [
          Taking(who, what, -rupees, way, _now, by, no: no, why: why),
          ...b.taken,
        ],
      ),
    );
  }

  Future<void> spend(SpentOn on, int rupees, Day day, {required String by, String what = '', bool drawer = false}) =>
      change(
        (b) => b.copyWith(
          spent: [
            Spent(on, rupees, day, by, what: what, drawer: drawer),
            ...b.spent,
          ],
        ),
      );

  /// Puts them on the list of calls.
  Future<void> remind() => change(
    (b) => b.copyWith(due: [for (final d in b.due) OpenDue(d.no, d.who, d.what, d.rupees, d.since, reminded: true)]),
  );

  /// An old debt is paid.
  /// All of an old debt, or a part: the rest stays open.
  Future<void> settle(OpenDue due, int rupees, PayWay way, {required String by}) => _put(
    way,
    waits: 'cash ${due.no}',
    (b) => b.copyWith(
      taken: [
        Taking(due.who, due.what, rupees, way, _now, by, no: due.no),
        ...b.taken,
      ],
      due: [
        for (final d in b.due)
          if (d != due)
            d
          else if (d.rupees > rupees)
            OpenDue(d.no, d.who, d.what, d.rupees - rupees, d.since, reminded: d.reminded),
      ],
    ),
  );

  Future<void> share(String line, int percent) => change((b) => b.copyWith(shares: {...b.shares, line: percent}));

  Future<void> passOn(String from, String to, int rupees) =>
      change((b) => b.copyWith(passes: [...b.passes, (from: from, to: to, rupees: rupees, at: _now)]));

  Future<void> close({required String by, required int counted, String? why}) => change((b) {
    final day = _now.indiaDay;
    return b.copyWith(ends: [...b.ends, (day: day, by: by, counted: counted, list: b.drawer(day), why: why)]);
  });

  Future<void> openAgain() => change(
    (b) => b.copyWith(
      ends: [
        for (final e in b.ends)
          if (e.day != _now.indiaDay) e,
      ],
    ),
  );

  /// Now it is known whose money it was.
  Future<void> link(Taking loose, String no, String who) => change(
    (b) => b.copyWith(
      taken: b.taken.withOne(
        (t) => t == loose,
        (t) => Taking(who, t.what, t.rupees, t.way, t.at, t.by, no: no, part: t.part),
      ),
    ),
  );
}

/// Everybody who owes something: those of today first, straight from the queue or from the bills, then the older ones.
final stillDueProvider = Provider.family<AsyncValue<List<OpenDue>>, Firm>((ref, firm) {
  final today = ref.watch(clockProvider).now().indiaDay, book = ref.watch(moneyProvider(firm));
  final now = switch (firm) {
    Firm.own => [
      for (final v in ref.watch(clinicDayProvider).value?.queue ?? const <QueuedVisit>[])
        if (v.fee case final fee? when fee.state == PaymentState.waiting || fee.state == PaymentState.failed)
          OpenDue('', v.name ?? '', '', fee.amountPaise ~/ 100, today),
    ],
    Firm.clinic => [
      for (final t in ref.watch(deskProvider).value?.tokens ?? const <Token>[])
        if (t.owes) OpenDue(t.id, t.shown, t.why, t.open, today),
    ],
    Firm.hospital => [
      for (final b in ref.watch(billsProvider).value ?? const <Bill>[])
        if (b.due > 0) OpenDue(b.no, b.name, '', b.due, today),
    ],
  };
  return book.whenData((b) => [...now, ...b.due]);
});
