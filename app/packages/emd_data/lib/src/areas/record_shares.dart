import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import '../net/paged.dart';
import 'consents.dart';
import 'rights.dart';
import 'visits.dart';

/// The doctors the person can share with, the main doctor first.
final shareDoctorsProvider = FutureProvider.autoDispose<List<DoctorRef>>(
  (ref) => ask(() => ref.watch(apiProvider).records.listShareDoctors()),
);

/// What doctors can see now. One that ended or was stopped is not in it.
final recordSharesProvider = FutureProvider.autoDispose<List<RecordShare>>(
  (ref) => ask(() => ref.watch(apiProvider).records.listRecordShares()),
);

/// Everyone who opened or exported records, newest first.
final recordAccessesProvider = AsyncNotifierProvider.autoDispose<RecordAccessesNotifier, Paged<RecordAccess>>(
  RecordAccessesNotifier.new,
);

class RecordAccessesNotifier extends PagedNotifier<RecordAccess> {
  @override
  Future<Paged<RecordAccess>> load(String? cursor) async {
    final api = ref.read(apiProvider).records;
    final page = await ask(() => api.listRecordAccesses(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// All 23, with key values and records, and with score and state once a clinician has approved these. What the phone measures is not in it.
final bodyPartsProvider = FutureProvider.autoDispose<List<BodyPart>>(
  (ref) => ask(() => ref.watch(keptApiProvider).records.listBodyParts()),
);

final bodyPartProvider = FutureProvider.autoDispose.family<BodyPart, BodyPartId>(
  (ref, id) => ask(() => ref.watch(keptApiProvider).records.getBodyPart(bodyPartId: id)),
);

final recordSharesRepository = Provider(RecordSharesRepository.new);

/// Who may see the records, and what the person says about it.
class RecordSharesRepository {
  RecordSharesRepository(this._ref);
  final Ref _ref;
  RecordsClient get _api => _ref.read(apiProvider).records;

  /// Every record of these kinds and days, for this doctor, to look at only. Refused with `nothing_to_share` when there is none.
  Future<RecordShare> share(ShareRecordsRequest what, {required String key}) =>
      _change(() => _api.shareRecords(idempotencyKey: key, body: what));

  /// Ends it now. What the doctor saw before cannot be taken back.
  Future<RecordShare> stop(String shareId) => _change(() => _api.stopRecordShare(shareId: shareId));

  /// "I do not know this one." It does not end the consent behind it.
  Future<RecordAccess> report(String accessId) async {
    final access = await ask(() => _api.reportRecordAccess(accessId: accessId));
    _ref.invalidate(recordAccessesProvider);
    return access;
  }

  Future<BodyPart> track(BodyPartId id, {required bool on}) async {
    final part = await ask(
      () => _api.trackBodyPart(
        bodyPartId: id,
        body: TrackBodyPartRequest(tracked: on),
      ),
    );
    _ref
      ..invalidate(bodyPartsProvider)
      ..invalidate(bodyPartProvider(id));
    return part;
  }

  /// With an ABHA the share is also a consent, and a visit shows what its doctor can see.
  Future<RecordShare> _change(Future<RecordShare> Function() call) async {
    final share = await ask(call);
    _ref
      ..invalidate(recordSharesProvider)
      ..invalidate(consentsProvider)
      ..invalidate(consentProvider(share.id))
      ..invalidate(endedConsentsProvider)
      ..invalidate(heldDataProvider)
      ..invalidate(visitsProvider)
      ..invalidate(visitProvider);
    return share;
  }
}
