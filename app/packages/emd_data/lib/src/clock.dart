import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ask this for the time, never `DateTime.now()`. The mock runs on its own day, and a test can stop the clock.
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now().toUtc();
}

/// Starts at a chosen moment and runs on from there.
class DemoClock implements Clock {
  DemoClock([DateTime? start]) : _start = start ?? sampleNow;

  /// Friday 12 June 2026, 1:05 PM in India. Every sample is counted from here.
  static final sampleNow = DateTime.utc(2026, 6, 12, 7, 35);

  final DateTime _start;
  final _running = Stopwatch()..start();
  Duration _ahead = Duration.zero;

  /// Jump forward: for a test, or to see a reminder come due.
  void skip(Duration by) => _ahead += by;

  @override
  DateTime now() => _start.add(_running.elapsed + _ahead);
}

/// Stands still until a test moves it.
class StoppedClock implements Clock {
  StoppedClock([DateTime? at]) : at = at ?? DemoClock.sampleNow;
  DateTime at;
  void skip(Duration by) => at = at.add(by);
  @override
  DateTime now() => at;
}

/// The one clock of the app. `main.dart` picks it.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
