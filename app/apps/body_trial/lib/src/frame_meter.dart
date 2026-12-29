import 'dart:math' as math;
import 'dart:ui';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// One picture that was drawn while something moved. Times in milliseconds.
@immutable
class Shot {
  const Shot(
    this.number, {
    required this.start,
    required this.end,
    required this.work,
    required this.section,
    this.held = false,
  });
  final int number;

  /// The phone was too busy and showed the last picture again.
  final bool held;

  /// When the phone asked for it, and when it was finished.
  final double start, end;

  /// The time our own code took.
  final double work;

  /// During which movement.
  final String section;
}

/// Writes down how long every picture took while the body moved. Pictures in which nothing moves do not count: the app sleeps then.
class FrameMeter {
  FrameMeter(this.moving, {required this.health});

  /// Whether something is on its way right now.
  final bool Function() moving;
  final BodyHealth health;
  final shots = <Shot>[];
  final _numbers = <int, (String, bool)>{};
  int _heldBack = 0;

  /// The softest picture that was drawn, 1 is full sharpness.
  double softest = 1;
  String section = '';

  void start() {
    SchedulerBinding.instance
      ..addPersistentFrameCallback(_mark)
      ..addTimingsCallback(_take);
  }

  void stop() {
    _stopped = true;
    SchedulerBinding.instance.removeTimingsCallback(_take);
  }

  // A persistent callback cannot be taken away again.
  bool _stopped = false;

  void _mark(Duration _) {
    if (_stopped) return;
    final held = health.heldBack > _heldBack;
    _heldBack = health.heldBack;
    if (!moving()) return;
    softest = math.min(softest, health.sharpness);
    _numbers[PlatformDispatcher.instance.frameData.frameNumber] = (section, held);
  }

  void _take(List<FrameTiming> all) {
    for (final t in all) {
      final at = _numbers.remove(t.frameNumber);
      if (at == null) continue;
      double ms(FramePhase p) => t.timestampInMicroseconds(p) / 1000;
      shots.add(
        Shot(
          t.frameNumber,
          start: ms(FramePhase.vsyncStart),
          end: ms(FramePhase.rasterFinish),
          work: (t.buildDuration + t.rasterDuration).inMicroseconds / 1000,
          section: at.$1,
          held: at.$2,
        ),
      );
    }
  }
}

/// What the pictures say about the phone.
@immutable
class Pace {
  const Pace({required this.pictures, required this.smooth, required this.longest, required this.work});

  /// [limit]: how long one picture may take from the last one, in milliseconds. 60 a second is 16.7, and a clock is never quite exact.
  factory Pace.of(Iterable<Shot> shots, {double limit = 18.5}) {
    final gaps = <double>[], work = <double>[];
    Shot? last;
    int? before;
    for (final s in shots) {
      work.add(s.work);
      // Between two movements nothing is drawn. That is no freeze.
      if (before != null && s.number != before + 1) last = null;
      before = s.number;
      if (s.held) continue;
      if (last != null) gaps.add(s.end - last.end);
      last = s;
    }
    work.sort();
    return Pace(
      pictures: gaps.length,
      smooth: gaps.isEmpty ? 0 : 100 * gaps.where((g) => g <= limit).length / gaps.length,
      longest: gaps.fold(0, math.max),
      work: work.isEmpty ? 0 : work[(work.length * .95).floor().clamp(0, work.length - 1)],
    );
  }

  final int pictures;

  /// Of 100 pictures, how many came in time.
  final double smooth;

  /// The longest wait for a picture, in milliseconds.
  final double longest;

  /// The time of our own code that 95 of 100 pictures stay under, in milliseconds.
  final double work;
}
