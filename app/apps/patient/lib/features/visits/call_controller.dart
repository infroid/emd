import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'call_line.dart';
import 'check_controller.dart';

/// Where a call stands. `idle`: the check before it is not done. `waiting`: the doctor is not there yet. `held`: the connection went, the
/// doctor's time is kept for a while. `over`: the doctor ended it.
enum CallStage { idle, connecting, waiting, on, held, failed, over }

/// What the person decided about a weak connection.
enum SoundOnly { notAsked, offered, yes, no }

@immutable
class Call {
  const Call({
    this.stage = CallStage.idle,
    this.camera = Device.off,
    this.microphone = Device.off,
    this.info,
    this.since,
    this.soundOnly = SoundOnly.notAsked,
    this.captions = false,
    this.both = false,
    this.said = const {},
    this.fault,
  });
  final CallStage stage;
  final Device camera, microphone;

  /// As the server knows the call: the consent to a recording, whether it runs, the languages of the captions.
  final VisitCall? info;

  /// When the two were connected.
  final DateTime? since;
  final SoundOnly soundOnly;

  /// Captions, and with [both] the same in the other language under it.
  final bool captions, both;

  /// What was said last, by language.
  final Map<String, String> said;

  /// Why it could not be connected.
  final Failure? fault;

  bool get recording => stage == CallStage.on && (info?.recording.running ?? false);
  bool get mayRecord => stage == CallStage.on && (info?.recording.consent ?? false);

  Call copyWith({
    CallStage? stage,
    Device? camera,
    Device? microphone,
    VisitCall? info,
    DateTime? since,
    SoundOnly? soundOnly,
    bool? captions,
    bool? both,
    Map<String, String>? said,
    Failure? fault,
  }) => Call(
    stage: stage ?? this.stage,
    camera: camera ?? this.camera,
    microphone: microphone ?? this.microphone,
    info: info ?? this.info,
    since: since ?? this.since,
    soundOnly: soundOnly ?? this.soundOnly,
    captions: captions ?? this.captions,
    both: both ?? this.both,
    said: said ?? this.said,
    fault: fault ?? this.fault,
  );
}

/// The one call of a visit, by its id. It hangs up when the page goes.
final videoCallProvider = NotifierProvider.autoDispose.family<CallKeeper, Call, String>(CallKeeper.new);

class CallKeeper extends Notifier<Call> {
  CallKeeper(this.visitId);
  final String visitId;
  late CallLine line;

  /// What the person allowed. It comes back on by itself after the connection was gone.
  Checked _wants = (camera: false, microphone: false, recording: false);
  ProviderSubscription<AsyncValue<VisitCall>>? _watch;

  VisitsRepository get _visits => ref.read(visitsRepository);

  @override
  Call build() {
    line = ref.watch(callLineProvider)();
    final health = line.health.listen(_feel),
        captions = line.captions.listen((said) => state = state.copyWith(said: said));
    ref.onDispose(() {
      unawaited(health.cancel());
      unawaited(captions.cancel());
      unawaited(line.hangUp());
    });
    return const Call();
  }

  Future<void> start(Checked checked) async {
    _wants = checked;
    state = const Call(stage: CallStage.connecting);
    await _connect();
  }

  Future<void> _connect() async {
    try {
      final call = await _visits.joinCall(visitId, recordingConsent: _wants.recording);
      if (!ref.mounted) return;
      await line.connect(call);
      if (!ref.mounted) return;
      _enter(call);
      _watch ??= ref.listen(callProvider(visitId), (_, now) => now.whenData(_enter));
      if (_wants.camera && state.soundOnly != SoundOnly.yes) await camera(on: true);
      if (_wants.microphone) await microphone(on: true);
    } on Failure catch (e) {
      if (!ref.mounted) return;
      await _captureNothing();
      if (ref.mounted) state = state.copyWith(stage: CallStage.failed, fault: e);
    }
  }

  void _enter(VisitCall call) {
    // an answer from before the connection went says nothing about now
    if (state.stage == CallStage.held || state.stage == CallStage.failed) return;
    state = state.copyWith(
      info: call,
      since: call.state == CallState.live ? state.since ?? ref.read(clockProvider).now() : null,
      stage: switch (call.state) {
        CallState.waitingRoom => CallStage.waiting,
        CallState.live => CallStage.on,
        CallState.ended => CallStage.over,
      },
    );
    if (call.state == CallState.ended) unawaited(_captureNothing());
  }

  void _feel(LineHealth health) {
    switch (health) {
      case LineHealth.weak:
        if (state.soundOnly == SoundOnly.notAsked) state = state.copyWith(soundOnly: SoundOnly.offered);
      case LineHealth.lost when state.stage == CallStage.on || state.stage == CallStage.waiting:
        state = state.copyWith(stage: CallStage.held);
        unawaited(_captureNothing());
      case LineHealth.good when state.stage == CallStage.held:
        state = state.copyWith(stage: CallStage.connecting);
        unawaited(_connect());
      default:
    }
  }

  /// The camera and the microphone are let go. The server stops a recording by itself when somebody drops out.
  Future<void> _captureNothing() async {
    await line.camera(on: false);
    await line.microphone(on: false);
    if (ref.mounted) state = state.copyWith(camera: Device.off, microphone: Device.off);
  }

  Future<void> camera({required bool on}) async {
    _wants = (camera: on, microphone: _wants.microphone, recording: _wants.recording);
    final now = await line.camera(on: on);
    if (!ref.mounted) return;
    final again = now == Device.on && state.soundOnly == SoundOnly.yes;
    state = state.copyWith(camera: now, soundOnly: again ? SoundOnly.no : null);
  }

  Future<void> microphone({required bool on}) async {
    _wants = (camera: _wants.camera, microphone: on, recording: _wants.recording);
    final now = await line.microphone(on: on);
    if (ref.mounted) state = state.copyWith(microphone: now);
  }

  Future<void> soundOnly({required bool yes}) async {
    state = state.copyWith(soundOnly: yes ? SoundOnly.yes : SoundOnly.no);
    if (yes) await camera(on: false);
  }

  /// Only with the consent from the check. Both sides see that it runs.
  Future<void> record({required bool on}) async {
    final call = await _visits.setRecording(visitId, running: on);
    if (ref.mounted) _enter(call);
  }

  void captions({required bool on}) => state = state.copyWith(captions: on, both: on && state.both);
  void translate({required bool on}) => state = state.copyWith(both: on, captions: on || state.captions);
}
