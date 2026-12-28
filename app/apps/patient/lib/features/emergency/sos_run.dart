import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';

/// Where an SOS stands. Only [answered] means that a service has it, and not even that says that anybody has left.
enum SosPhase {
  sending,

  /// It was delivered and nobody has answered.
  waiting,
  answered,

  /// The server or the line to a service said no.
  notSent,

  /// Without a connection, so nothing left the phone.
  offline,

  /// No reply came. Nobody knows if it was sent.
  unsure,

  /// Cancelled or ended somewhere else.
  over;

  /// Nobody is known to have it, and it can be sent again.
  bool get failed => this == notSent || this == offline || this == unsure;
}

/// One SOS as this phone sent it.
@immutable
class SosRun {
  const SosRun({
    required this.key,
    required this.startedAt,
    required this.triedAt,
    this.tries = 1,
    this.busy = false,
    this.maybeSent = false,
    this.request,
    this.trouble,
  });
  SosRun.of(EmergencyRequest r)
    : this(
        key: newKey(),
        startedAt: r.startedAt,
        triedAt: r.attempt?.startedAt ?? r.startedAt,
        tries: r.attempt?.number ?? 1,
        request: r,
      );

  /// The key of this attempt. The server never makes two alarms of one key.
  final String key;
  final DateTime startedAt, triedAt;
  final int tries;

  /// The call is still on its way.
  final bool busy;

  /// An attempt before this one got no reply. It may have arrived, so a later one that fails does not mean that nobody has it.
  final bool maybeSent;

  /// What the server said last. Null: it has never answered.
  final EmergencyRequest? request;

  /// Why the last call brought no answer.
  final Object? trouble;

  SosRun again(DateTime now, {required String key}) => SosRun(
    key: key,
    startedAt: startedAt,
    triedAt: now,
    tries: tries + 1,
    busy: true,
    maybeSent: phase == SosPhase.unsure,
    request: request,
  );
  SosRun known(EmergencyRequest request) => _done(request, null);
  SosRun troubled(Object trouble) => _done(request, trouble);
  SosRun _done(EmergencyRequest? request, Object? trouble) => SosRun(
    key: key,
    startedAt: startedAt,
    triedAt: triedAt,
    tries: tries,
    maybeSent: maybeSent,
    request: request,
    trouble: trouble,
  );

  SosPhase get phase => phaseWith(request);
  SosPhase phaseWith(EmergencyRequest? newest) => switch (trouble) {
    _ when busy => SosPhase.sending,
    != null when maybeSent => SosPhase.unsure,
    Offline() => SosPhase.offline,
    Refused() || ServerDown() || SignedOut() => SosPhase.notSent,
    null => _phaseOf(newest?.state),
    _ => SosPhase.unsure,
  };

  static SosPhase _phaseOf(EmergencyRequestState? state) => switch (state) {
    null || EmergencyRequestState.sending => SosPhase.sending,
    EmergencyRequestState.waiting => SosPhase.waiting,
    EmergencyRequestState.answered => SosPhase.answered,
    EmergencyRequestState.notSent => SosPhase.notSent,
    EmergencyRequestState.sharing || EmergencyRequestState.cancelled || EmergencyRequestState.ended => SosPhase.over,
  };

  /// What the past requests show of one that the server never answered.
  EmergencyRequest asRecord(DateTime now) => EmergencyRequest(
    id: 'phone-${startedAt.millisecondsSinceEpoch}',
    kind: EmergencyRequestKind.sos,
    state: EmergencyRequestState.cancelled,
    startedAt: startedAt,
    attempt: EmergencyAttempt(number: tries, startedAt: triedAt),
    includes: const [],
    contacts: const [],
    timeline: [
      EmergencyTimelineEntry(at: startedAt, event: EmergencyEvent.started),
      if (tries > 1) EmergencyTimelineEntry(at: triedAt, event: EmergencyEvent.triedAgain),
      if (phase != SosPhase.unsure) EmergencyTimelineEntry(at: triedAt, event: EmergencyEvent.deliveryFailed),
      EmergencyTimelineEntry(at: now, event: EmergencyEvent.cancelled),
    ],
  );
}

/// An SOS with the newest that is known of it.
@immutable
class SosNow {
  const SosNow(this.run, {required this.request, required this.offline, required this.placeOn});
  final SosRun run;

  /// Null while an attempt is on its way: what was answered to an earlier one no longer counts.
  final EmergencyRequest? request;

  /// The connection was lost after it was sent. What is shown can be old.
  final bool offline;
  final bool placeOn;

  SosPhase get phase => run.phaseWith(request);
  EmergencyAnswer? get answer => phase == SosPhase.answered ? request?.answer : null;
  EmergencyCrew? get crew => answer?.crew;

  /// Whether the position goes with it. Once a service has answered: whether that service has it.
  bool get located => switch (request) {
    null => placeOn,
    final r => (answer?.accepted ?? r.includes).contains(EmergencyItem.location),
  };
}

/// An answer to an earlier attempt never stands in for the newest one.
EmergencyRequest newestOf(EmergencyRequest own, EmergencyRequest? asked) =>
    asked != null && (asked.attempt?.number ?? 0) >= (own.attempt?.number ?? 0) ? asked : own;

/// The newest SOS that a service has or may get. One that was not sent is not among them.
EmergencyRequest? openSosIn(List<EmergencyRequest> all) => all.where((r) => r.isOpenSos).firstOrNull;

extension OpenRequest on EmergencyRequest {
  bool get isOpenSos => switch (state) {
    EmergencyRequestState.sending || EmergencyRequestState.waiting || EmergencyRequestState.answered => true,
    _ => false,
  };
}
