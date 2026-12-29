import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/again.dart';
import '../net/api.dart';
import '../net/failure.dart';
import '../net/paged.dart';
import 'inbox.dart';

const _fewSeconds = Duration(seconds: 3);

/// Every SOS, test and shared position, newest first. One that is still open is in here too, so the app can bring it
/// back after a restart. An SOS that never left the phone is not: the phone keeps that one itself.
final emergencyRequestsProvider = AsyncNotifierProvider<EmergencyRequests, Paged<EmergencyRequest>>(
  EmergencyRequests.new,
);

class EmergencyRequests extends PagedNotifier<EmergencyRequest> {
  /// Loads again until a service has answered an SOS. What is open for longer is followed by
  /// [emergencyRequestProvider], because loading again goes back to the first page.
  @override
  Future<Paged<EmergencyRequest>> build() async {
    final first = await super.build();
    final undecided = first.items.any(
      (r) => r.state == EmergencyRequestState.sending || r.state == EmergencyRequestState.waiting,
    );
    if (undecided && ref.mounted) ref.again(_fewSeconds);
    return first;
  }

  @override
  Future<Paged<EmergencyRequest>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).emergency.listEmergencyRequests(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// One request. While it is open it is asked for again every few seconds, also after a lost connection: then the last
/// known state stays, together with the error.
final emergencyRequestProvider = FutureProvider.autoDispose.family<EmergencyRequest, String>((ref, id) async {
  final request = await ask(() => ref.watch(apiProvider).emergency.getEmergencyRequest(requestId: id));
  final open = switch (request.state) {
    EmergencyRequestState.sending ||
    EmergencyRequestState.waiting ||
    EmergencyRequestState.answered ||
    EmergencyRequestState.sharing => true,
    EmergencyRequestState.notSent || EmergencyRequestState.cancelled || EmergencyRequestState.ended => false,
  };
  if (open && ref.mounted) ref.again(_fewSeconds);
  return request;
}, retry: (_, error) => error is Offline || error is TooSlow || error is ServerDown ? _fewSeconds : null);

/// Whether a verified emergency requester may ask for a few facts through ABHA. It turns itself off at `until`.
final emergencyAccessProvider = FutureProvider.autoDispose<EmergencyAccess>(
  (ref) => ask(() => ref.watch(apiProvider).emergency.getEmergencyAccess()),
);

/// What the person approved as the nominee of somebody who could not consent.
final emergencyAuthorisationProvider = FutureProvider.autoDispose.family<EmergencyAuthorisation, String>(
  (ref, id) => ask(() => ref.watch(apiProvider).emergency.getEmergencyAuthorisation(authorisationId: id)),
);

final emergencyRepository = Provider(EmergencyRepository.new);

/// Sends an SOS and what belongs to it. No answer here means that help is coming: the app keeps 112 in reach.
class EmergencyRepository {
  EmergencyRepository(this._ref);
  final Ref _ref;
  EmergencyClient get _api => _ref.read(apiProvider).emergency;

  /// The real alarm. A refusal or a fault means that it was not sent. Without any reply nobody knows: send it again
  /// with the same [key], that never makes a second alarm.
  Future<EmergencyRequest> sendSos({required String key, EmergencyLocation? location}) => _change(
    () => _api.startEmergencyRequest(
      idempotencyKey: key,
      body: StartEmergencyRequest(location: location),
    ),
  );

  /// A new attempt after `not_sent`, with its own [key].
  Future<EmergencyRequest> retry(String id, {required String key, EmergencyLocation? location}) => _change(
    () => _api.retryEmergencyRequest(
      requestId: id,
      idempotencyKey: key,
      body: StartEmergencyRequest(location: location),
    ),
  );

  /// Calls nobody off. A service that has answered may still come.
  Future<EmergencyRequest> cancel(String id) => _change(() => _api.cancelEmergencyRequest(requestId: id));

  /// The newest position for an open SOS or an open shared position.
  Future<EmergencyRequest> updateLocation(String id, EmergencyLocation location) =>
      _change(() => _api.updateEmergencyLocation(requestId: id, body: location));

  /// Tells nobody. It only leaves a line in the past requests and in the activity.
  Future<EmergencyRequest> runTest() async {
    final test = await _change(() => _api.runTestAlert());
    _ref.invalidate(activityProvider);
    return test;
  }

  /// Lets contacts see the position until [endsAt], without an SOS.
  Future<EmergencyRequest> shareLocation({
    required List<String> contactIds,
    required EmergencyLocation location,
    required DateTime endsAt,
    required String key,
  }) => _change(
    () => _api.shareLocation(
      idempotencyKey: key,
      body: ShareLocationRequest(contactIds: contactIds, location: location, endsAt: endsAt),
    ),
  );

  Future<EmergencyRequest> endShare(String id) => _change(() => _api.endLocationShare(requestId: id));

  /// Only after the person has read what it allows, confirmed it and unlocked the phone. [until] goes with `untilDate`.
  Future<EmergencyAccess> turnOnAccess(EmergencyAccessLength lasts, {DateTime? until}) => _changeAccess(
    () => _api.turnOnEmergencyAccess(
      body: TurnOnEmergencyAccessRequest(lasts: lasts, until: until),
    ),
  );

  /// Refuses new requests from now on. What was seen already cannot be taken back.
  Future<EmergencyAccess> turnOffAccess() => _changeAccess(() => _api.turnOffEmergencyAccess());

  Future<EmergencyRequest> _change(Future<EmergencyRequest> Function() call) async {
    final done = await ask(call);
    _ref
      ..invalidate(emergencyRequestsProvider)
      ..invalidate(emergencyRequestProvider(done.id));
    return done;
  }

  Future<EmergencyAccess> _changeAccess(Future<EmergencyAccess> Function() call) async {
    final done = await ask(call);
    _ref.invalidate(emergencyAccessProvider);
    return done;
  }
}
