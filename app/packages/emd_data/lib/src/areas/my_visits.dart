import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import 'clinic.dart';

/// The visit as the patient gets it. There is one as soon as the doctor has signed.
final myVisitProvider = FutureProvider.autoDispose.family<MyVisit, String>(
  (ref, visitId) => ask(() => ref.watch(apiProvider).clinic.getMyVisit(visitId: visitId)),
);

/// Who can see the patient's records because of this visit, and the consent to messages.
final myVisitSharingProvider = FutureProvider.autoDispose.family<MyVisitSharing, String>(
  (ref, visitId) => ask(() => ref.watch(apiProvider).clinic.getMyVisitSharing(visitId: visitId)),
);

/// A made-up WhatsApp chat to try out. Nothing in it is sent.
final sampleChatProvider = FutureProvider.autoDispose.family<SampleChat, SampleChatKind>(
  (ref, kind) => ask(() => ref.watch(apiProvider).clinic.getSampleChat(chatKind: kind)),
);

final myVisitsRepository = Provider(MyVisitsRepository.new);

/// What the patient does after a visit.
class MyVisitsRepository {
  MyVisitsRepository(this._ref);
  final Ref _ref;
  ClinicClient get _api => _ref.read(apiProvider).clinic;

  /// Can be sent before the day and as often as needed. It does not mean that a doctor has read it.
  Future<MyVisitCheckIn> sendCheckIn(String visitId, SendCheckInRequest answer, {required String key}) async {
    final sent = await ask(() => _api.sendCheckIn(visitId: visitId, idempotencyKey: key, body: answer));
    _ref
      ..invalidate(myVisitProvider(visitId))
      ..invalidate(followUpsProvider);
    return sent;
  }

  /// All that they may see from now on. To share nothing, [withdrawShare].
  Future<MyVisitShare> changeShare(String visitId, String shareId, List<RecordKind> kinds) => _changeSharing(
    visitId,
    () => _api.changeMyVisitShare(
      visitId: visitId,
      shareId: shareId,
      body: ChangeMyVisitShareRequest(kinds: kinds),
    ),
  );

  /// Ends it now, for the clinic also the one page that the patient shares with it.
  Future<MyVisitShare> withdrawShare(String visitId, String shareId) =>
      _changeSharing(visitId, () => _api.withdrawMyVisitShare(visitId: visitId, shareId: shareId));

  Future<FollowUpConsent> setFollowUp(String visitId, {required bool agreed}) => _changeSharing(
    visitId,
    () => _api.setFollowUpConsent(
      visitId: visitId,
      body: SetFollowUpConsentRequest(agreed: agreed),
    ),
  );

  Future<T> _changeSharing<T>(String visitId, Future<T> Function() call) async {
    final done = await ask(call);
    _ref
      ..invalidate(myVisitSharingProvider(visitId))
      ..invalidate(sharedPatientPageProvider);
    return done;
  }
}
