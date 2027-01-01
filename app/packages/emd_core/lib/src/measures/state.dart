import 'dart:math' as math;

import 'package:emd_api/emd_api.dart' show Day;

import '../india_time.dart';
import 'limits.dart';
import 'measure.dart';

/// How a value lies against the target. It never says what that means: that is for a clinician.
enum Against { inside, above, below, noBand }

/// How much a measure wants to be looked at. The order counts: a topic is as good as its worst measure.
enum Look {
  /// On target, or nobody asked for it.
  fine,

  /// It has a value and nobody set a target, so the app can not say how it is. Never show it as fine.
  plain,

  /// Asked for and not there yet.
  never,
  old,

  /// Outside the target.
  off,
}

/// One measure right now, worked out by fixed rules from its readings and its target.
class MeasureNow {
  MeasureNow({
    required this.measure,
    required Iterable<Reading> readings,
    required this.now,
    this.target,
    this.asked = false,
    this.alerts = true,
  }) : readings = readings.where((r) => r.measure == measure.id).toList()..sort((a, b) => a.at.compareTo(b.at));

  final Measure measure;
  final Target? target;
  final DateTime now;

  /// The person or their doctor wants this one. Without it, a missing value is no news.
  final bool asked;

  /// Whether the app may say by itself that a value lies outside its target. Without it, value and target only stand side by side.
  final bool alerts;

  /// Oldest first.
  final List<Reading> readings;

  Reading? get last => readings.lastOrNull;
  Duration? get age => last == null ? null : now.difference(last!.at);

  /// Later than expected, and a quarter more.
  bool get old => age != null && measure.every != null && age! > measure.every! * 1.25;

  Against get against {
    final t = target, r = last;
    if (t == null || !t.isBand || r == null) return Against.noBand;
    // a pair has a "below 130/85", so 130 itself is above. Any other band includes its ends
    final above = measure.shape == Shape.pair
        ? (t.high != null && r.value >= t.high!) || (t.secondHigh != null && r.low != null && r.low! >= t.secondHigh!)
        : t.high != null && r.value > t.high!;
    if (above) return Against.above;
    return t.low != null && r.value < t.low! ? Against.below : Against.inside;
  }

  /// The last value lies beyond a published limit, and is not older than half a day: later only the target counts. A heart that a watch
  /// counted does not ask, because a watch also counts while its owner runs.
  Danger? get danger {
    final r = last;
    if (!alerts || r == null || now.difference(r.at) > const Duration(hours: 12)) return null;
    if (measure.id == 'hr' && (r.source == Source.watch || r.source == Source.phone)) return null;
    return dangerOf(measure, r.value, r.low);
  }

  bool get off => danger != null || alerts && (against == Against.above || against == Against.below);

  /// How far the last value lies outside its target, as a share of the end it passed: 0.02 for 112 where 110 is the most. 0 inside, and
  /// without a target.
  double get beyond {
    final t = target, r = last;
    if (t == null || !t.isBand || r == null) return 0;
    double past(num? value, num? end, {bool under = false}) =>
        value == null || end == null || end == 0 ? 0 : (under ? end - value : value - end) / end.abs();
    return [0.0, past(r.value, t.high), past(r.low, t.secondHigh), past(r.value, t.low, under: true)].reduce(math.max);
  }

  /// An alert stays an alert, even when the value is old. A check-up has a day and no target: done in time it is fine.
  Look get look => off
      ? Look.off
      : old
      ? Look.old
      : last == null
      ? (asked ? Look.never : Look.fine)
      : measure.shape == Shape.event || target != null && alerts
      ? Look.fine
      : Look.plain;

  /// The last [count] values, oldest first.
  List<Reading> recent([int count = 14]) =>
      readings.length <= count ? readings : readings.sublist(readings.length - count);

  /// Average of the last [count] values.
  double mean([int count = 14]) {
    final r = recent(count);
    return r.isEmpty ? 0 : r.fold<num>(0, (sum, x) => sum + x.value) / r.length;
  }

  /// How many of the newest values in a row lie outside the band on the same side.
  int get offInARow {
    final side = against;
    if (!off || side == Against.noBand || side == Against.inside) return 0;
    var count = 0;
    for (var i = readings.length; i > 0; i--) {
      final then = MeasureNow(
        measure: measure,
        readings: readings.sublist(0, i),
        now: now,
        target: target,
        alerts: alerts,
      );
      if (then.against != side) break;
      count++;
    }
    return count;
  }
}

/// Whether a typed value lies off the dial and more than a quarter away from the last one: it may be a slip of the finger, so the app
/// asks. It is no limit of health, those are in `limits.dart`. What a day adds up to has none.
bool isFarOff(Measure measure, num value, Reading? last) {
  return isOffDial(measure, value) && (last == null || (value - last.value).abs() > last.value.abs() / 4);
}

/// Whether a single value is lower or higher than the dial of its measure can show.
bool isOffDial(Measure measure, num value) {
  final dial = measure.scale;
  if (dial == null || measure.shape != Shape.number && measure.shape != Shape.pair) return false;
  return value < dial.$1 || value > dial.$2;
}

/// The readings of [measure] that count. Single readings are all kept. Of a total of the day and of a night there is one a day, however
/// many sources counted it: the one from the first source in [order]. What the person typed goes before any of them.
List<Reading> countedOf(Measure measure, Iterable<Reading> readings, List<Source> order) {
  final own = readings.where((r) => r.measure == measure.id);
  if (!measure.onceADay) return own.toList();
  int place(Reading r) => switch (order.indexOf(r.source)) {
    _ when r.source == Source.person => -1,
    -1 => order.length,
    final i => i,
  };
  final days = <Day, Reading>{};
  for (final r in own) {
    final other = days[r.at.indiaDay], before = other == null ? -1 : place(r) - place(other);
    if (before < 0 || before == 0 && !r.at.isBefore(other!.at)) days[r.at.indiaDay] = r;
  }
  return days.values.toList();
}

/// A topic is as good as its worst measure, so one with an open alert never looks fine.
class TopicNow {
  TopicNow(this.topic, this.measures);
  final Topic topic;
  final List<MeasureNow> measures;

  /// The one to speak for the topic: the worst, and among equals the first in the catalogue.
  MeasureNow? get worst => measures.isEmpty ? null : measures.reduce((a, b) => b.look.index > a.look.index ? b : a);
  Look get look => worst?.look ?? Look.fine;
  List<MeasureNow> get measured => [
    for (final m in measures)
      if (m.last != null) m,
  ];
  List<MeasureNow> get never => [
    for (final m in measures)
      if (m.last == null) m,
  ];
}

/// What needs a look, the most urgent first: beyond a published limit, the newest in front. Then what the person measures and lies outside
/// its target, the furthest in front, and after it the same for values of a lab. Then a check-up that is late, the latest in front.
/// An old reading is not in it, it only says how old it is. Nor is a late dose, which stands on Home in red. The order is for a clinician
/// to confirm.
List<MeasureNow> needLook(Iterable<MeasureNow> measures) {
  List<MeasureNow> sorted(bool Function(MeasureNow) fits, Comparator<MeasureNow> by) =>
      measures.where(fits).toList()..sort(by);
  int further(MeasureNow a, MeasureNow b) => b.beyond.compareTo(a.beyond);
  return [
    ...sorted((m) => m.danger != null, (a, b) => b.last!.at.compareTo(a.last!.at)),
    ...sorted((m) => m.off && m.danger == null && !m.measure.fromLab, further),
    ...sorted((m) => m.off && m.danger == null && m.measure.fromLab, further),
    ...sorted((m) => m.measure.topic == Topic.checks && m.old, (a, b) => a.last!.at.compareTo(b.last!.at)),
  ];
}
