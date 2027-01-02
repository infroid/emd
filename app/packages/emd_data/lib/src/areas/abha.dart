import 'dart:typed_data';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';
import 'consents.dart';
import 'emergency.dart';
import 'person.dart';
import 'record_shares.dart';
import 'rights.dart';
import 'visits.dart';

/// The ABHA, if there is one, and what is waiting.
final abhaProvider = FutureProvider<AbhaOverview>((ref) => ask(() => ref.watch(keptApiProvider).abha.getAbha()));

/// The card as a file to save.
final abhaCardProvider = FutureProvider.autoDispose<FileRef>(
  (ref) => ask(() => ref.watch(apiProvider).abha.getAbhaCard()),
);

/// `wanted` is the whole address, `aarav.patel@abdm`. `checkId` is needed as long as there is no ABHA.
typedef AbhaAddressQuery = ({String? wanted, String? checkId});

/// Free addresses, and whether the wanted one is free.
final abhaAddressOptionsProvider = FutureProvider.autoDispose.family<AbhaAddressOptions, AbhaAddressQuery>(
  (ref, q) => ask(() => ref.watch(apiProvider).abha.getAbhaAddressOptions(wanted: q.wanted, checkId: q.checkId)),
);

/// Hospitals and labs that are linked, and those that were asked. It loads again until each of them has answered.
final abhaFacilitiesProvider = FutureProvider<List<AbhaFacility>>((ref) async {
  final all = await ask(() => ref.watch(apiProvider).abha.listAbhaFacilities());
  final waiting = all.any((f) => f.link == AbhaFacilityLink.asked);
  if (waiting && ref.mounted) ref.again(const Duration(seconds: 3));
  return all;
});

typedef AbhaPlace = ({double latitude, double longitude});

/// Hospitals and labs that can still be linked, nearest first. Without a place they come by name.
final nearbyAbhaFacilitiesProvider = FutureProvider.autoDispose.family<List<AbhaFacility>, AbhaPlace?>(
  (ref, at) =>
      ask(() => ref.watch(apiProvider).abha.listNearbyAbhaFacilities(latitude: at?.latitude, longitude: at?.longitude)),
);

/// What came in over ABDM. To ask for new records there is `refresh` in the area of the records.
final abhaRecordsProvider = AsyncNotifierProvider.autoDispose<AbhaRecordsNotifier, Paged<AbhaRecord>>(
  AbhaRecordsNotifier.new,
);

class AbhaRecordsNotifier extends PagedNotifier<AbhaRecord> {
  @override
  Future<Paged<AbhaRecord>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).abha.listAbhaRecords(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// The counter behind a scanned code, unchanged as the camera read it. Shares nothing yet.
final abhaCounterProvider = FutureProvider.autoDispose.family<AbhaCounter, String>(
  (ref, qrContent) => ask(() => ref.watch(apiProvider).abha.findAbhaCounter(qrContent: qrContent)),
);

/// The place in the queue. It loads again until the person is next.
final abhaCounterTokenProvider = FutureProvider.autoDispose.family<AbhaCounterToken, String>((ref, id) async {
  final token = await ask(() => ref.watch(apiProvider).abha.getCounterToken(tokenId: id));
  if (token.aheadCount > 0 && ref.mounted) ref.again(const Duration(seconds: 10));
  return token;
});

/// The children under 18 the person looks after. It loads again while a paper is being checked.
final abhaChildrenProvider = FutureProvider.autoDispose<List<AbhaChild>>((ref) async {
  final all = await ask(() => ref.watch(apiProvider).abha.listAbhaChildren());
  final waiting = all.any((x) => x.status == AbhaChildStatus.checkingPaper);
  if (waiting && ref.mounted) ref.again(const Duration(seconds: 3));
  return all;
});

final abhaRepository = Provider(AbhaRepository.new);

/// Changes to the ABHA and to what is linked to it.
class AbhaRepository {
  AbhaRepository(this._ref);
  final Ref _ref;
  AbhaClient get _api => _ref.read(apiProvider).abha;

  // ── The one-time code. Works before sign-in for `create` and `link` ──

  /// Sends a code. [consented] is what the person ticked, never filled in for them.
  Future<AbhaCheck> startCheck(AbhaCheckGoal goal, AbhaCheckMethod method, String idValue, {required bool consented}) =>
      ask(
        () => _api.startAbhaCheck(
          body: StartAbhaCheckRequest(goal: goal, method: method, idValue: idValue, consented: consented),
        ),
      );

  /// Refused with `too_soon` before `resendAt`.
  Future<AbhaCheck> resendCode(String checkId) => ask(() => _api.resendAbhaCode(checkId: checkId));

  /// The right code does what the goal says. `create` goes on with [create], unless the answer already has an account.
  Future<AbhaCheck> verifyCode(String checkId, String code) => _changeAll(
    () => _api.verifyAbhaCode(
      checkId: checkId,
      body: VerifyAbhaCodeRequest(code: code),
    ),
  );

  // ── The account ──

  /// The last step after a verified check with the goal `create`.
  Future<AbhaAccount> create({required String checkId, required String address}) => _changeAll(
    () => _api.createAbha(
      body: CreateAbhaRequest(checkId: checkId, address: address),
    ),
  );

  /// Changes only what is given.
  Future<AbhaAccount> update({String? address, bool? linkNewRecords}) => _change(
    [abhaProvider, abhaCardProvider, abhaAddressOptionsProvider],
    () => _api.updateAbha(
      body: UpdateAbhaRequest(address: address, linkNewRecords: linkNewRecords),
    ),
  );

  /// Takes it out of this app only. Consents that were given go on until they end.
  Future<AbhaOverview> unlink() => _changeAll(_api.unlinkAbha);

  // ── Hospitals, labs and the counter ──

  /// The answer comes later, in [abhaFacilitiesProvider].
  Future<AbhaFacility> linkFacility(String id) =>
      _changeFacilities(() => _api.linkAbhaFacility(body: LinkAbhaFacilityRequest(facilityId: id)));

  Future<AbhaFacility> unlinkFacility(String id) => _changeFacilities(() => _api.unlinkAbhaFacility(facilityId: id));

  /// Shares exactly the parts of the profile that [seen] showed. The queue is in [abhaCounterTokenProvider], and for a booked visit in
  /// [visitQueueProvider].
  Future<AbhaCounterToken> shareAtCounter(AbhaCounter seen, {required String key}) => _change(
    [visitsProvider, visitProvider],
    () => _api.shareAtCounter(
      idempotencyKey: key,
      body: ShareAtCounterRequest(counterId: seen.id, shares: seen.shares),
    ),
  );

  // ── Children ──

  Future<AbhaChild> addChild(AddAbhaChildRequest child) =>
      _change([abhaChildrenProvider], () => _api.addAbhaChild(body: child));

  /// Hands in a photo or a PDF of the paper. The ABHA comes later, in [abhaChildrenProvider].
  Future<AbhaChild> createChildAbha(
    String childId,
    AbhaChildPaperKind kind, {
    required String fileName,
    required Uint8List bytes,
  }) => _change(
    [abhaChildrenProvider],
    () => _api.createChildAbha(
      childId: childId,
      paperKind: kind,
      file: MultipartFile.fromBytes(bytes, filename: fileName),
    ),
  );

  Future<AbhaFacility> _changeFacilities(Future<AbhaFacility> Function() call) =>
      _change([abhaProvider, abhaFacilitiesProvider, nearbyAbhaFacilitiesProvider, heldDataProvider], call);

  /// For what links, unlinks, deactivates or deletes the ABHA: with it goes everything that hangs on it.
  Future<T> _changeAll<T>(Future<T> Function() call) => _change([
    abhaProvider,
    abhaCardProvider,
    abhaAddressOptionsProvider,
    abhaFacilitiesProvider,
    nearbyAbhaFacilitiesProvider,
    abhaRecordsProvider,
    abhaChildrenProvider,
    consentRequestsProvider,
    consentRequestProvider,
    consentsProvider,
    consentProvider,
    endedConsentsProvider,
    recordSharesProvider,
    personProvider,
    heldDataProvider,
    emergencyAccessProvider,
    visitsProvider,
    visitProvider,
  ], call);

  Future<T> _change<T>(List<ProviderOrFamily> touched, Future<T> Function() call) async {
    final done = await ask(call);
    touched.forEach(_ref.invalidate);
    return done;
  }
}
