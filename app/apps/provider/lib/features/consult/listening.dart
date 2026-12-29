import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'recorder.dart';

/// Where the recording of one visit stands on this phone.
@immutable
class Listening {
  const Listening({
    this.since,
    this.running = 0,
    this.unsent = const [],
    this.sending = false,
    this.refused = false,
    this.begun = false,
  });

  /// Listens since then. Null: it does not.
  final DateTime? since;

  /// The seconds of the stretch that is running.
  final int running;

  /// What was said and is not written down yet, because there was no connection. It is only in the memory of this phone.
  final List<Stretch> unsent;
  final bool sending;

  /// The person does not allow the microphone.
  final bool refused;

  /// It has listened before, so it does not start by itself again.
  final bool begun;

  bool get on => since != null;
  int get unsentSeconds => unsent.fold(0, (sum, s) => sum + s.seconds);

  Listening _with({int? running, List<Stretch>? unsent, bool? sending}) => Listening(
    since: since,
    running: running ?? this.running,
    unsent: unsent ?? this.unsent,
    sending: sending ?? this.sending,
    refused: refused,
    begun: begun,
  );
}

/// The microphone of a visit, by its id. It is kept after the page closes, because a stretch that was not sent must not get lost.
final listeningProvider = NotifierProvider.family<ListeningKeeper, Listening, String>(ListeningKeeper.new);

/// Only starts it when the patient has agreed: the screen looks at the consent, and the server refuses every stretch without one.
class ListeningKeeper extends Notifier<Listening> {
  ListeningKeeper(this.visitId);
  final String visitId;
  Timer? _tick;

  @override
  Listening build() {
    ref.onDispose(() => _tick?.cancel());
    return const Listening();
  }

  Future<void> start() async {
    final recorder = ref.read(recorderProvider);
    if (recorder == null) return;
    final allowed = await ref.read(phoneToolsProvider).allow(PhonePermission.microphone);
    if (!ref.mounted || state.on) return;
    if (!allowed) {
      state = Listening(unsent: state.unsent, refused: true, begun: true);
      return;
    }
    final clock = ref.read(clockProvider), since = clock.now();
    state = Listening(since: since, unsent: state.unsent, sending: state.sending, begun: true);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.on) state = state._with(running: clock.now().difference(since).inSeconds);
    });
    await recorder.start();
  }

  /// Stops listening and has the stretch written down. Throws a [Failure] when that did not work: the stretch is kept, for [send].
  Future<void> pause() async {
    if (!state.on) return;
    _tick?.cancel();
    state = Listening(unsent: state.unsent, sending: state.sending, begun: true);
    final stretch = await ref.read(recorderProvider)!.stop();
    if (!ref.mounted || stretch.seconds == 0) return;
    state = state._with(unsent: [...state.unsent, stretch]);
    await send();
  }

  Future<void>? _way;

  /// Has everything written down that is still on the phone.
  Future<void> send() => _way ??= _send().whenComplete(() => _way = null);

  Future<void> _send() async {
    state = state._with(sending: true);
    try {
      while (state.unsent.isNotEmpty) {
        final next = state.unsent.first;
        try {
          await ref.read(clinicRepository).draftFromRecording(visitId, next.audio, name: next.name, key: next.key);
          await _seeAgain();
        } on Refused {
          // the server will never take it, so it is not kept either
          _drop(next);
          rethrow;
        }
        _drop(next);
      }
    } finally {
      if (ref.mounted) state = state._with(sending: false);
    }
  }

  void _drop(Stretch stretch) => state = state._with(unsent: state.unsent.where((s) => s != stretch).toList());

  /// Waits for the visit with the new lines. When only that fails, the stretch was still written down.
  Future<void> _seeAgain() async {
    try {
      await ref.read(clinicVisitProvider(visitId).future);
    } on Object {
      return;
    }
  }

  /// The page closes: it stops listening, and a stretch that cannot be sent now waits for the next time.
  Future<void> leave() async {
    if (!ref.mounted) return;
    try {
      await pause();
    } on Failure {
      return;
    }
  }

  /// Without a yes, or once the visit is signed, nothing of the audio may stay on this phone.
  Future<void> forget() async {
    _tick?.cancel();
    final wasOn = state.on;
    state = const Listening(begun: true);
    if (wasOn) await ref.read(recorderProvider)!.stop();
  }
}
