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

  /// Nearer to the target, further from it, or null: no target, no real change, or inside it both weeks.
  bool? get better {
    if (by.abs() < before.abs() * _least) return null;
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

/// What changed for the better and what slipped in the last seven full days.
final weekChangesProvider = Provider.autoDispose<List<WeekChange>>((ref) {
  final all = [
    for (final m in catalogue)
      if (m.shape != Shape.choice && m.shape != Shape.event) ?WeekChange.of(ref.watch(measureProvider(m.id))),
  ];
  return [...all.where((c) => c.better == true), ...all.where((c) => c.better == false)];
});
