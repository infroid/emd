import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'location_controller.dart';
import 'sos_run.dart';
import 'sos_trial.dart';

/// The SOS of this phone, from the hold until the person closes it. Null: none.
final sosProvider = NotifierProvider<SosKeeper, SosRun?>(SosKeeper.new);

class SosKeeper extends Notifier<SosRun?> {
  /// How long an SOS waits for a position. After that it goes without one, and the position follows.
  static const _patience = Duration(seconds: 1);

  Future<void>? _sending;

  @override
  SosRun? build() => null;

  DateTime get _now => ref.read(clockProvider).now();

  /// Sends an SOS. While one is here it does nothing, so a second press never makes a second alarm. [another] is for when that one is
  /// over, or the person was told of it and wants a new one.
  Future<void> start({bool another = false}) async {
    if (state != null && (!another || state!.busy)) return;
    state = SosRun(key: newKey(), startedAt: _now, triedAt: _now, busy: true);
    await _send();
  }

  /// Goes on with an open SOS that the server knows and this phone does not, as after a restart.
  void follow(EmergencyRequest open) => state = SosRun.of(open);

  /// Sends it once more, after it was not sent. Until the server has answered it is the same key, so it is still one alarm.
  Future<void> tryAgain() async {
    final run = state;
    if (run == null || run.busy) return;
    state = run.again(_now, key: run.trouble == null ? newKey() : run.key);
    await _send();
  }

  Future<void> _send() => _sending = _call(state!);

  Future<void> _call(SosRun run) async {
    if (usesMock) ref.read(sosTrialProvider.notifier).play();
    final place = ref.read(whereabouts).now(), known = run.request;
    final soon = await place.timeout(_patience, onTimeout: () => null);
    final repository = ref.read(emergencyRepository);
    try {
      final sent = known == null
          ? await repository.sendSos(key: run.key, location: soon)
          : await repository.retry(known.id, key: run.key, location: soon);
      _put(run.known(sent));
      if (soon == null) unawaited(_addPlace(sent.id, place));
    } on Object catch (e) {
      // whatever went wrong, the person has to see that nothing is confirmed
      if (known == null || e is! Refused) return _put(run.troubled(e));
      // it was sent or closed meanwhile: the server knows how it stands
      _put(run.known(known));
      ref.invalidate(emergencyRequestProvider(known.id));
    }
  }

  /// The person can be signed out while a call is on its way.
  void _put(SosRun run) => ref.mounted ? state = run : null;

  Future<void> _addPlace(String id, Future<EmergencyLocation?> place) async {
    if (await place != null) await ref.read(whereabouts).send(id);
  }

  /// Closes it and answers with the record that stays. It calls nobody off. Throws a [Failure], and leaves it open, when a service may
  /// have it and the server could not be told.
  Future<EmergencyRequest> cancel() async {
    await _sending;
    final run = state!, known = run.request ?? await _arrived(run);
    final record = known == null ? ref.read(unsentSosProvider.notifier).keep(run, _now) : await _cancel(known);
    close();
    return record;
  }

  Future<EmergencyRequest> _cancel(EmergencyRequest known) async {
    final last = newestOf(known, ref.read(emergencyRequestProvider(known.id)).value);
    try {
      return await ref.read(emergencyRepository).cancel(known.id);
    } on Refused {
      return last; // it is over already
    } on Failure {
      if (last.state == EmergencyRequestState.notSent) return last; // nobody has it, so there is nobody to tell
      rethrow;
    }
  }

  /// No reply came to this phone. If it got through all the same, the server lists it.
  Future<EmergencyRequest?> _arrived(SosRun run) async {
    final since = run.startedAt.subtract(const Duration(minutes: 2)); // the two clocks may differ
    try {
      final listed = openSosIn(await ref.newestRequests());
      return listed != null && listed.startedAt.isAfter(since) ? listed : null;
    } on Failure {
      return null;
    }
  }

  /// Puts away one that is over.
  void close() {
    state = null;
    if (usesMock) ref.read(sosTrialProvider.notifier).rest();
  }
}

extension on Ref {
  /// Asks for the list anew. It listens until the answer is there, because a provider that nobody listens to stands still.
  Future<List<EmergencyRequest>> newestRequests() async {
    await Future<void>.value(); // while a page is being built, nothing can be asked for anew
    if (!mounted) return const [];
    invalidate(emergencyRequestsProvider);
    final list = listen(emergencyRequestsProvider.future, (_, _) {});
    try {
      return (await list.read()).items;
    } finally {
      list.close();
    }
  }
}

/// How the SOS of this phone stands now, asked again every few seconds.
final sosNowProvider = Provider.autoDispose<SosNow?>((ref) {
  final run = ref.watch(sosProvider);
  if (run == null) return null;
  final own = run.request, asked = own == null ? null : ref.watch(emergencyRequestProvider(own.id));
  return SosNow(
    run,
    request: own == null || run.busy ? null : newestOf(own, asked?.value),
    offline: asked?.error is Offline,
    placeOn: ref.watch(placeProvider) == Place.on,
  );
});

/// The newest open SOS that the server knows.
final openSosProvider = Provider.autoDispose<EmergencyRequest?>(
  (ref) => openSosIn(ref.watch(emergencyRequestsProvider).value?.items ?? const []),
);

/// One that was sent before and is not closed: that of this phone, or one that only the server knows, as after a restart.
@immutable
class StillOpen {
  const StillOpen(this.startedAt, {this.failed = false, this.listed});
  final DateTime startedAt;

  /// Nobody is known to have it.
  final bool failed;
  final EmergencyRequest? listed;

  void show(SosKeeper keeper) => listed == null ? null : keeper.follow(listed!);
}

final stillOpenProvider = Provider.autoDispose<StillOpen?>((ref) {
  final now = ref.watch(sosNowProvider);
  if (now != null && now.phase != SosPhase.over) return StillOpen(now.run.startedAt, failed: now.phase.failed);
  final listed = ref.watch(openSosProvider);
  return listed == null ? null : StillOpen(listed.startedAt, listed: listed);
});

/// Whether the server can be reached. Asked again while someone looks, more often without a connection. It is asked anew for each
/// attempt, because an answer from before says nothing about one that did not get through. 0: before anything was sent.
final onlineProvider = FutureProvider.autoDispose.family<bool, int>((ref, attempt) async {
  var online = true;
  try {
    await ref.newestRequests();
    for (final part in [medicalIdProvider, contactsProvider, settingsProvider]) {
      if (ref.read(part).hasError) ref.invalidate(part);
    }
  } on Offline {
    online = false;
  } on Failure {
    online = true;
  }
  ref.again(Duration(seconds: online ? 30 : 5));
  return online;
});

/// The time, once a second, for how long an answer is waited for.
final secondProvider = Provider.autoDispose<DateTime>((ref) {
  ref.again(const Duration(seconds: 1));
  return ref.watch(clockProvider).now();
});

/// Every SOS that was closed before the server had answered. It does not know them, so they stay on this phone.
final unsentSosProvider = NotifierProvider<UnsentSos, List<EmergencyRequest>>(UnsentSos.new);

class UnsentSos extends Notifier<List<EmergencyRequest>> {
  @override
  List<EmergencyRequest> build() => const [];

  EmergencyRequest keep(SosRun run, DateTime now) {
    final record = run.asRecord(now);
    state = [record, ...state];
    return record;
  }
}
