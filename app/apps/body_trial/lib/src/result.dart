import 'package:flutter/foundation.dart';

import 'frame_meter.dart';
import 'phone.dart';
import 'steps.dart';

/// Everything the trial found out, as lines to read and as one text to paste.
@immutable
class TrialResult {
  const TrialResult({
    required this.shots,
    required this.first,
    required this.feels,
    required this.phone,
    required this.played,
    required this.rate,
    required this.heatBefore,
    this.failed,
    this.softest = 1,
    this.heldBack = 0,
  });

  final List<Shot> shots;

  /// From opening the page to the first picture.
  final Duration? first;
  final Map<TrialStep, Feel> feels;
  final Phone phone;
  final Duration played;

  /// Pictures a second that the screen can show.
  final double rate;
  final int? heatBefore;

  /// Why there was no 3D.
  final Object? failed;

  /// See `FrameMeter.softest` and `BodyHealth.heldBack`.
  final double softest;
  final int heldBack;

  Pace get all => Pace.of(shots);

  /// The first and the last half minute of movement: is it getting slower?
  (Pace, Pace)? get startAndEnd {
    if (shots.length < 200) return null;
    final from = shots.first.end, to = shots.last.end;
    if (to - from < 90000) return null;
    return (Pace.of(shots.where((s) => s.end < from + 30000)), Pace.of(shots.where((s) => s.end > to - 30000)));
  }

  bool get smoothEnough => all.smooth >= 95;
  bool get noFreeze => all.longest < 50;
  bool get soonEnough => (first?.inMilliseconds ?? 9999) < 1000;

  /// Null: the trial was too short to tell.
  bool? get staysFast => switch (startAndEnd) {
    null => null,
    (final a, final b) => b.smooth >= a.smooth - 5 && b.work <= a.work * 1.25 + 1,
  };

  String get text {
    String n(double x) => x.toStringAsFixed(1);
    final a = all, both = startAndEnd, heat = [heatBefore, phone.heat].map((h) => h ?? '?').join(' to ');
    return [
      'EMD body trial 1',
      [phone.name, phone.system, 'screen ${rate.round()} a second'].where((s) => s.isNotEmpty).join(', '),
      if (failed != null) 'No 3D: $failed',
      'First picture ${first?.inMilliseconds ?? '?'} ms',
      'Smooth ${n(a.smooth)} of 100, longest wait ${n(a.longest)} ms, work ${n(a.work)} ms, ${a.pictures} pictures',
      for (final s in {for (final s in shots) s.section})
        if (Pace.of(shots.where((x) => x.section == s)) case final p)
          '  $s: ${n(p.smooth)}, ${n(p.longest)} ms, ${n(p.work)} ms, ${p.pictures}',
      if (both != null)
        'Start ${n(both.$1.smooth)} and ${n(both.$1.work)} ms, end ${n(both.$2.smooth)} and ${n(both.$2.work)} ms',
      'Sharpness down to ${(softest * 100).round()}%, shown twice $heldBack times',
      'Memory ${phone.memory ?? '?'} MB, heat $heat',
      'Played ${played.inMinutes}:${(played.inSeconds % 60).toString().padLeft(2, '0')}',
      for (final s in TrialStep.values) '${s.words}: ${feels[s]?.words.toLowerCase() ?? 'not asked'}',
    ].join('\n');
  }
}
