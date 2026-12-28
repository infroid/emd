import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The average of one measure over the last seven full days, against the seven before. It says how much more or less, never whether that
/// is good.
class WeekChange {
  const WeekChange(this.measure, this.by);
  final Measure measure;
  final double by;

  static const _fewest = 3;

  /// Null with fewer than three values in either week.
  static WeekChange? of(MeasureNow m) {
    final today = m.now.indiaDay;
    List<num> week(int from) => [
      for (final r in m.readings)
        if (today.since(r.at.indiaDay) case final ago when ago >= from && ago < from + 7) r.value,
    ];
    final last = week(1), first = week(8);
    if (last.length < _fewest || first.length < _fewest) return null;
    double mean(List<num> all) => all.fold<num>(0, (sum, v) => sum + v) / all.length;
    return WeekChange(m.measure, mean(last) - mean(first));
  }
}

/// Sleep and steps, where there was enough to compare.
final weekChangesProvider = Provider.autoDispose<List<WeekChange>>(
  (ref) => [
    for (final id in const ['sleep', 'steps']) ?WeekChange.of(ref.watch(measureProvider(id))),
  ],
);

/// The seven last full days: the doses taken of each, and all together.
class DoseWeek {
  DoseWeek(DoseHistory all) : days = all.days.skip(all.days.length - 7).toList();
  final List<({Day day, int planned, int taken})> days;
  int get planned => days.fold(0, (sum, d) => sum + d.planned);
  int get taken => days.fold(0, (sum, d) => sum + d.taken);

  /// The share of each day. Null: nothing was planned.
  List<double?> get shares => [for (final d in days) d.planned == 0 ? null : d.taken / d.planned];
}

final doseWeekProvider = Provider.autoDispose((ref) => DoseWeek(ref.watch(allDosesHistoryProvider)));

/// One small change to try next week. For a clinician to confirm: that these two are safe to offer to everyone.
enum WeekChoice {
  walk('activeMinutes'),
  bed('sleep'),
  nothing(null);

  const WeekChoice(this.measure);
  final String? measure;
}

final weekPlanner = Provider(WeekPlanner.new);

class WeekPlanner {
  WeekPlanner(this._ref);
  final Ref _ref;

  /// Puts the change on the to-do list until Sunday of next week, once. [title] is in the language of the person.
  void set(WeekChoice choice, String title) {
    if (choice == WeekChoice.nothing) return;
    final today = _ref.read(clockProvider).now().indiaDay, by = today.add(14 - today.weekday);
    final id = 'week-${choice.name}-$by';
    if (_ref.read(stepsProvider).any((s) => s.id == id)) return;
    _ref.read(stepsProvider.notifier).add(Step(id: id, title: title, by: by, measure: choice.measure));
  }
}
