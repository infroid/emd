import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'call_line.dart';

/// What the person allows for one call. The consent to a recording is a question of its own.
typedef Checked = ({bool camera, bool microphone, bool recording});

final checkedProvider = Provider((_) => CheckedOnce());

/// Carries a finished check to the call, which takes it once. A link brings none, so it opens the check first.
class CheckedOnce {
  (String, Checked)? _kept;
  void put(String visitId, Checked checked) => _kept = (visitId, checked);
  Checked? take(String visitId) {
    final kept = _kept;
    _kept = null;
    return kept?.$1 == visitId ? kept!.$2 : null;
  }
}

/// How the check before a call stands. Everything is off at first.
@immutable
class Check {
  const Check({
    this.camera = Device.off,
    this.microphone = Device.off,
    this.recording = false,
    this.offline = false,
    this.asking = false,
  });
  final Device camera, microphone;
  final bool recording;

  /// The server could not be reached.
  final bool offline;

  /// The server is being asked.
  final bool asking;

  Checked get done => (camera: camera == Device.on, microphone: microphone == Device.on, recording: recording);

  Check copyWith({Device? camera, Device? microphone, bool? recording, bool? offline, bool? asking}) => Check(
    camera: camera ?? this.camera,
    microphone: microphone ?? this.microphone,
    recording: recording ?? this.recording,
    offline: offline ?? this.offline,
    asking: asking ?? this.asking,
  );
}

/// By an object of the open sheet, so that every sheet starts with everything off.
final checkProvider = NotifierProvider.autoDispose.family<CheckKeeper, Check, Object>((_) => CheckKeeper());

class CheckKeeper extends Notifier<Check> {
  late CallLine line;

  @override
  Check build() {
    line = ref.watch(callLineProvider)();
    ref.onDispose(() => unawaited(line.hangUp()));
    return const Check();
  }

  Future<void> camera({required bool on}) async {
    if (state.camera == Device.asking) return;
    if (on) state = state.copyWith(camera: Device.asking);
    final now = await line.camera(on: on);
    if (ref.mounted) state = state.copyWith(camera: now);
  }

  Future<void> microphone({required bool on}) async {
    if (state.microphone == Device.asking) return;
    if (on) state = state.copyWith(microphone: Device.asking);
    final now = await line.microphone(on: on);
    if (ref.mounted) state = state.copyWith(microphone: now);
  }

  void recording({required bool agreed}) => state = state.copyWith(recording: agreed);

  /// Is the server there, and is the visit still to come? It is asked before a call opens, and for another try when offline. Null: not
  /// reached.
  Future<Visit?> reach(String visitId) async {
    if (state.asking) return null;
    state = state.copyWith(asking: true);
    final provider = visitProvider(visitId), look = ref.listen(provider, (_, _) {});
    try {
      ref.invalidate(provider);
      final visit = await ref.read(provider.future);
      if (ref.mounted) state = state.copyWith(asking: false, offline: false);
      return visit;
    } on Object catch (e) {
      if (ref.mounted) state = state.copyWith(asking: false, offline: e is Offline);
      if (e is Offline) return null;
      rethrow;
    } finally {
      look.close();
    }
  }
}
