import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';
import 'doctors.dart';
import 'record_shares.dart';

/// The coming visits, the soonest first, or the past ones, the newest first.
final visitsProvider = AsyncNotifierProvider.family<VisitsNotifier, Paged<Visit>, VisitWhen>(VisitsNotifier.new);

class VisitsNotifier extends KeptPages<Visit> {
  VisitsNotifier(this._when);
  final VisitWhen _when;

  @override
  Future<Paged<Visit>> load(String? cursor) async {
    final page = await ask(() => ref.read(keptApiProvider).doctors.listVisits(when2: _when, cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

final visitProvider = FutureProvider.autoDispose.family<Visit, String>(
  (ref, id) => ask(() => ref.watch(keptApiProvider).doctors.getVisit(visitId: id)),
);

/// Where the person stands at the clinic. It looks again every half minute until the visit is over.
final visitQueueProvider = FutureProvider.autoDispose.family<VisitQueue, String>((ref, visitId) async {
  final queue = await ask(() => ref.watch(apiProvider).doctors.getVisitQueue(visitId: visitId));
  if (ref.mounted && queue.state != VisitQueueState.over) ref.again(const Duration(seconds: 30));
  return queue;
});

/// A held time and its payment. It loads again by itself while the payment waits. With a `visitId` the visit is booked,
/// never before.
final visitOrderProvider = FutureProvider.autoDispose.family<VisitOrder, String>((ref, id) async {
  final order = await ask(() => ref.watch(apiProvider).doctors.getVisitOrder(orderId: id));
  if (!ref.mounted) return order;
  if (order.visitId != null) {
    _bookingsChanged(ref);
  } else if (order.payment?.state == PaymentState.waiting) {
    ref.again(const Duration(seconds: 2));
  }
  return order;
});

/// The call that was joined. It loads again by itself until the doctor is there. The token to connect is only in the
/// answer of [VisitsRepository.joinCall].
final callProvider = FutureProvider.autoDispose.family<VisitCall, String>((ref, visitId) async {
  final call = await ask(() => ref.watch(apiProvider).doctors.getCall(visitId: visitId));
  if (ref.mounted && call.state == CallState.waitingRoom) ref.again(const Duration(seconds: 2));
  return call;
});

/// The lists that show what is booked, the free times, which know the person's own visits, and who can be shared with.
void _bookingsChanged(Ref ref) => ref
  ..invalidate(visitsProvider)
  ..invalidate(freeTimesProvider)
  ..invalidate(doctorProvider)
  ..invalidate(doctorSearchProvider)
  ..invalidate(shareDoctorsProvider);

final visitsRepository = Provider(VisitsRepository.new);

/// Booking: [hold] a time, [pay] for it, look at [visitOrderProvider] until it has a visit. Then the visit and its
/// call.
class VisitsRepository {
  VisitsRepository(this._ref);
  final Ref _ref;
  DoctorsClient get _api => _ref.read(apiProvider).doctors;

  /// Keeps a time and a price for some minutes. A chat has no [startsAt]. Refused with `slot_taken` or `visit_clash`,
  /// for example.
  Future<VisitOrder> hold(
    String doctorId,
    VisitKind kind, {
    DateTime? startsAt,
    VisitTopic? topic,
    String? reason,
    required String key,
  }) => ask(
    () => _api.holdTime(
      idempotencyKey: key,
      body: HoldTimeRequest(doctorId: doctorId, kind: kind, startsAt: startsAt, topic: topic, reason: reason),
    ),
  );

  /// The first payment, or another one after a failure: the order stays the same, so it is never charged twice.
  /// [remoteConsent] is what the person agreed to on this screen. Every kind but a visit in person needs it.
  Future<VisitOrder> pay(String orderId, PaymentMethod method, {bool? remoteConsent, required String key}) =>
      _changeOrder(
        orderId,
        () => _api.payVisit(
          orderId: orderId,
          idempotencyKey: key,
          body: PayVisitRequest(method: method, remoteConsent: remoteConsent),
        ),
      );

  /// The time stays held and can be paid another way.
  Future<VisitOrder> cancelPayment(String orderId) =>
      _changeOrder(orderId, () => _api.cancelVisitPayment(orderId: orderId));

  /// Moves it to another free time of the same doctor. If that is refused, the old time stays.
  Future<Visit> move(String visitId, DateTime startsAt, {required String key}) => _changeVisit(
    visitId,
    () => _api.moveVisit(
      visitId: visitId,
      idempotencyKey: key,
      body: MoveVisitRequest(startsAt: startsAt),
    ),
  );

  /// Everything paid goes back. The payment of the answer says by when.
  Future<Visit> cancel(String visitId) => _changeVisit(visitId, () => _api.cancelVisit(visitId: visitId));

  /// The address works for a short time only, so ask again each time.
  Future<FileRef> invoice(String visitId) => ask(() => _api.getVisitInvoice(visitId: visitId));

  /// Joins the call, or comes back to it. Only after the check before the call, never by itself. [recordingConsent] is
  /// a question of its own, and a no changes nothing about the visit.
  Future<VisitCall> joinCall(String visitId, {required bool recordingConsent}) => _changeCall(
    visitId,
    () => _api.joinCall(
      visitId: visitId,
      body: JoinCallRequest(recordingConsent: recordingConsent),
    ),
  );

  Future<VisitCall> setRecording(String visitId, {required bool running}) => _changeCall(
    visitId,
    () => _api.setCallRecording(
      visitId: visitId,
      body: SetCallRecordingRequest(running: running),
    ),
  );

  Future<VisitOrder> _changeOrder(String id, Future<VisitOrder> Function() call) async {
    final order = await ask(call);
    _ref.invalidate(visitOrderProvider(id));
    if (order.visitId != null) _bookingsChanged(_ref);
    return order;
  }

  Future<Visit> _changeVisit(String id, Future<Visit> Function() call) async {
    final visit = await ask(call);
    _ref.invalidate(visitProvider(id));
    _bookingsChanged(_ref);
    return visit;
  }

  Future<VisitCall> _changeCall(String visitId, Future<VisitCall> Function() call) async {
    final now = await ask(call);
    _ref.invalidate(callProvider(visitId));
    return now;
  }
}
