import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One stretch of the visit, from Start to Pause.
@immutable
class Stretch {
  Stretch(this.audio, {required this.name, required this.seconds}) : key = newKey();
  final Uint8List audio;
  final String name;
  final int seconds;

  /// The same on every try, so that a stretch is never written down twice.
  final String key;
}

/// What listens in the room.
abstract interface class Recorder {
  Future<void> start();

  /// Ends the stretch and hands it over. The recorder itself keeps nothing.
  Future<Stretch> stop();
}

/// Null: this build cannot record. The microphone gets its plugin when the app leaves the pretend server, and until then no screen may
/// say that it listens.
final recorderProvider = Provider<Recorder?>((ref) => usesMock ? PretendRecorder(ref.watch(clockProvider)) : null);

/// Hears nothing. It hands over as many empty bytes as speech of that length would have.
class PretendRecorder implements Recorder {
  PretendRecorder(this._clock);
  final Clock _clock;
  DateTime? _since;

  static const _bytesOfOneSecond = 4000;

  @override
  Future<void> start() async => _since = _clock.now();

  @override
  Future<Stretch> stop() async {
    final seconds = _clock.now().difference(_since ?? _clock.now()).inSeconds;
    _since = null;
    return Stretch(Uint8List(seconds * _bytesOfOneSecond), name: 'visit.m4a', seconds: seconds);
  }
}
