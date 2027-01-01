import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'orders.dart';
import 'sample_desk.dart';

/// How a dose of the round ended. Held and refused need a reason.
enum DoseEnd { open, given, held, refused }

/// One dose that is due at a bed.
@immutable
class DueDose {
  const DueDose(
    this.bed,
    this.name,
    this.strength,
    this.how,
    this.at, {
    this.obj = Obj.tablet,
    this.end = DoseEnd.open,
    this.why = '',
    this.by,
    this.done,
    this.order,
  });
  final String bed, name, strength, how;

  /// When it was due, in minutes since midnight.
  final int at;
  final Obj obj;
  final DoseEnd end;

  /// Why it was not given, or what a dose "when needed" was for.
  final String why;
  final String? by;

  /// When it was given, held or refused.
  final int? done;

  /// The order that asks for it.
  final WardOrder? order;

  /// Given because somebody needed it, outside of the round.
  bool get extra => order?.whenNeeded.isNotEmpty ?? false;
  int get time => done ?? at;

  DueDose inBed(String bed) =>
      DueDose(bed, name, strength, how, at, obj: obj, end: end, why: why, by: by, done: done, order: order);

  DueDose ended(DoseEnd end, {String why = '', String? by, required int at}) => DueDose(
    bed,
    name,
    strength,
    how,
    extra ? at : this.at,
    obj: obj,
    end: end,
    why: why,
    by: by,
    done: at,
    order: order,
  );
}

final dosesProvider = AsyncNotifierProvider<DosesKeeper, List<DueDose>>(DosesKeeper.new);

/// The chart of today: what was given, held or refused, and the samples that still wait. Samples, for a clinician to confirm.
class DosesKeeper extends SampleDesk<List<DueDose>> {
  static const _one = 13 * 60, _nurse = 'Reshma Pawar';

  @override
  List<DueDose> filled() => const [
    DueDose('306', 'Ondansetron', '4 mg', 'Into the drip', _one, obj: Obj.injection, end: DoseEnd.given, by: _nurse),
    DueDose('306', 'Pantoprazole', '40 mg', 'By mouth', _one, end: DoseEnd.held, why: 'Vomits', by: _nurse),
    DueDose(
      '307',
      'Ceftriaxone',
      '1 g',
      'Into the drip',
      8 * 60,
      obj: Obj.injection,
      end: DoseEnd.given,
      by: 'Rita Dsouza',
    ),
    DueDose('307', 'Amlodipine', '5 mg', 'By mouth', 8 * 60, end: DoseEnd.held, why: 'BP was low', by: 'Rita Dsouza'),
    DueDose('307', 'Azithromycin', '500 mg', '1 tablet, by mouth', _one),
    DueDose(
      '307',
      'Salbutamol',
      '2.5 mg',
      'Nebuliser',
      8 * 60,
      obj: Obj.nebulizer,
      end: DoseEnd.given,
      by: 'Rita Dsouza',
    ),
    DueDose('307', 'Salbutamol', '2.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
    DueDose('308', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given, by: _nurse),
    DueDose('309', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given, by: _nurse),
    DueDose('311', 'Prednisolone', '20 mg', '1 tablet, after food', _one),
    DueDose('311', 'Budesonide', '0.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
    DueDose('318', 'Paracetamol', '650 mg', '1 tablet, by mouth', 8 * 60, end: DoseEnd.given, by: 'Rita Dsouza'),
    DueDose('318', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given, by: _nurse),
  ];
  @override
  List<DueDose> empty() => const [];

  /// Writes down how a dose ended. One that an order asks for stands on the chart from now on.
  Future<void> end(DueDose dose, DoseEnd end, {String why = '', required String by}) {
    final now = ref.read(clockProvider).now().minuteOfDay, done = dose.ended(end, why: why, by: by, at: now);
    bool same(DueDose d) => d.bed == dose.bed && d.name == dose.name && d.at == dose.at && !dose.extra;
    return change((all) => all.any(same) ? all.withOne(same, (_) => done) : [...all, done]);
  }
}

/// When the ward gives medicines, and at which of these times somebody gets one that is ordered once to four times a day. The same four
/// times as in the patient app. Each hospital has its own. For a clinician to confirm.
const roundTimes = [8 * 60, 13 * 60, 18 * 60, 21 * 60];
const _timesFor = {
  1: [8 * 60],
  2: [8 * 60, 21 * 60],
  3: [8 * 60, 13 * 60, 21 * 60],
  4: roundTimes,
};

/// The round that is on at a time. It begins half an hour before its doses are due.
int roundAt(int minute) => roundTimes.lastWhere((t) => t - 30 <= minute, orElse: () => roundTimes.first);

/// The doses of today that [o] asks for and the [chart] of the bed does not hold yet. A new order starts at once. The next dose comes at the
/// next time of the ward that is at least half of the usual gap away. For a clinician to confirm.
List<DueDose> dosesOf(WardOrder o, Iterable<DueDose> chart, DateTime now) {
  if (!o.runs || o.kind != OrderKind.medicine || o.whenNeeded.isNotEmpty) return const [];
  final day = now.indiaDay.since(o.at.indiaDay), start = day == 0 ? o.at.minuteOfDay : null;
  if (o.days != null && day >= o.days! || (o.perDay == null && start == null)) return const [];
  final half = 24 * 60 ~/ (o.perDay ?? 1) ~/ 2, times = _timesFor[o.perDay] ?? const <int>[];
  final had = [
    for (final d in chart)
      if (d.bed == o.bed && !d.extra && sameMedicine(d.name, o.what)) d.at,
  ];
  bool covered(int t) => o.perDay == null ? had.any((h) => h >= t) : had.any((h) => (h - t).abs() < half);
  return [
    for (final t in [?start, ...times.where((t) => start == null || t >= start + half)])
      if (!covered(t)) DueDose(o.bed, o.what, o.dose, '', t, obj: o.way.obj, order: o),
  ];
}

extension on OrderWay? {
  Obj get obj => switch (this) {
    OrderWay.drip || OrderWay.injection => Obj.injection,
    OrderWay.nebuliser => Obj.nebulizer,
    _ => Obj.tablet,
  };
}

/// The chart of today, and what the orders still ask for. What was held or stopped since then is not offered to the nurse any more.
final dueProvider = Provider.autoDispose<AsyncValue<List<DueDose>>>((ref) {
  final orders = ref.watch(wardOrdersProvider).value ?? const <WardOrder>[], now = ref.watch(clockProvider).now();
  final off = [...orders.where((o) => o.state == OrderState.held || o.state == OrderState.stopped)];
  bool stopped(DueDose d) =>
      d.end == DoseEnd.open &&
      off.any((o) => o.bed == d.bed && sameMedicine(o.what, d.name)) &&
      !orders.any((o) => o.bed == d.bed && o.runs && sameMedicine(o.what, d.name));
  return ref
      .watch(dosesProvider)
      .whenData(
        (chart) => [
          for (final d in chart)
            if (!stopped(d)) d,
          for (final o in orders) ...dosesOf(o, chart, now),
        ],
      );
});

/// The round that is on now: what is due by now, also from before, and what has ended in it.
final roundProvider = Provider.autoDispose<AsyncValue<List<DueDose>>>((ref) {
  final now = ref.watch(clockProvider).now().minuteOfDay, round = roundAt(now), until = now > round ? now : round;
  return ref
      .watch(dueProvider)
      .whenData(
        (all) => [
          for (final d in all)
            if (d.end == DoseEnd.open ? d.at <= until : d.time >= round && !d.extra) d,
        ],
      );
});
