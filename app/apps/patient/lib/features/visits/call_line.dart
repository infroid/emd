import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_data/mock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What came of switching the camera or the microphone on.
enum Device { off, asking, on, blocked, missing }

/// How the connection is. After `lost` the line has to be connected again.
enum LineHealth { good, weak, lost }

/// The camera, the microphone and the connection of a call. This file is the one place where the real one goes in (LiveKit): write a
/// second class with this list and give it to [callLineProvider]. Everything else stays as it is.
abstract interface class CallLine {
  /// Asks the person the first time, and tells what came of it. Before [connect] the picture and the sound stay on the phone.
  Future<Device> camera({required bool on});
  Future<Device> microphone({required bool on});

  /// The person's own picture and the one of the doctor. Null while there is none, then their face shows.
  Widget? get ownPicture;
  Widget? get doctorPicture;

  /// Connects with the address and the token in the answer of `joinCall`.
  Future<void> connect(VisitCall call);

  /// Lets go of the connection, the camera and the microphone.
  Future<void> hangUp();

  /// Only the changes.
  Stream<LineHealth> get health;

  /// What is being said, by language.
  Stream<Map<String, String>> get captions;
}

/// Makes a line. The check before a call and the call have one each, so that closing the check never touches the call.
final callLineProvider = Provider<CallLine Function()>(
  (ref) =>
      () => PretendLine(ref.read(phoneToolsProvider), usesMock ? ref.read(mockServerProvider) : null),
);

/// A call without a connection, as long as the app runs with made-up data. The switches of the pretend server play the network: offline is
/// lost, slow is weak.
class PretendLine implements CallLine {
  PretendLine(this._phone, this._server);
  final PhoneTools _phone;
  final MockServer? _server;
  final _health = StreamController<LineHealth>.broadcast(),
      _captions = StreamController<Map<String, String>>.broadcast();
  Timer? _beat;
  var _last = LineHealth.good;

  @override
  Future<Device> camera({required bool on}) => _ask(PhonePermission.camera, on);
  @override
  Future<Device> microphone({required bool on}) => _ask(PhonePermission.microphone, on);

  Future<Device> _ask(PhonePermission what, bool on) async =>
      !on ? Device.off : (await _phone.allow(what) ? Device.on : Device.blocked);

  @override
  Widget? get ownPicture => null;
  @override
  Widget? get doctorPicture => null;
  @override
  Stream<LineHealth> get health => _health.stream;
  @override
  Stream<Map<String, String>> get captions => _captions.stream;

  @override
  Future<void> connect(VisitCall call) async {
    // with a real server there is no pretending
    if (_server == null) throw const ServerDown();
    _last = LineHealth.good;
    _beat?.cancel();
    _beat = Timer.periodic(const Duration(seconds: 1), _look);
  }

  void _look(Timer beat) {
    final net = _server!.switches;
    final now = net.offline
        ? LineHealth.lost
        : net.delay >= MockSwitches.slow
        ? LineHealth.weak
        : LineHealth.good;
    if (now != _last) _health.add(_last = now);
    if (beat.tick % 4 == 1) _captions.add(_samples[beat.tick ~/ 4 % _samples.length]);
  }

  static const _samples = [
    {'en': 'Sample: How have you been since last time?', 'hi': 'नमूना: पिछली बार से अब तक आप कैसे हैं?'},
    {'en': 'Sample: Please tell me if you can not hear me.', 'hi': 'नमूना: मेरी आवाज़ न आए तो बताएँ।'},
  ];

  @override
  Future<void> hangUp() async => _beat?.cancel();
}
