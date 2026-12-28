import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The average of one measure over the last seven full days, against the seven before. It only compares numbers with the person's own
/// target. From when on a change counts is for a clinician to confirm.
class WeekChange {
  const WeekChange(this.now, this.mean, this.before);
  final MeasureNow now;
  final double mean, before;

  static const _fewest = 3, _least = .015;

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
    return WeekChange(m, mean(last), mean(first));
  }

  double get by => mean - before;

  /// The change as a share of the week before.
  double get size => before == 0 ? 0 : by.abs() / before.abs();

  /// Nearer to the target, further from it, or null: no target, no real change, or inside it both weeks.
  bool? get better {
    if (size < _least) return null;
    final off = _awayFrom(mean) - _awayFrom(before);
    return off == 0 ? null : off < 0;
  }

  /// How far a value is from the target. Beyond a goal of steps, sleep or exercise nothing is missing.
  double _awayFrom(double v) {
    final t = now.target, goal = t?.goal, low = t?.low, high = t?.high;
    if (goal != null) return v >= goal ? 0 : goal - v.toDouble();
    if (high != null && v > high) return v - high.toDouble();
    return low != null && v < low ? low - v.toDouble() : 0;
  }
}

/// The one that got nearest to its target, then the one that slipped the most. The others are on their own pages.
final weekChangesProvider = Provider.autoDispose<List<WeekChange>>((ref) {
  final all = [
    for (final m in catalogue)
      if (m.shape != Shape.choice && m.shape != Shape.event) ?WeekChange.of(ref.watch(measureProvider(m.id))),
  ]..sort((a, b) => b.size.compareTo(a.size));
  return [?all.where((c) => c.better ?? false).firstOrNull, ?all.where((c) => !(c.better ?? true)).firstOrNull];
});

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
