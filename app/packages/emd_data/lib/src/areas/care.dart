import 'dart:typed_data';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';

/// The one in force first. Empty when no insurance is known.
final insurancePoliciesProvider = FutureProvider<List<InsurancePolicy>>(
  (ref) => ask(() => ref.watch(keptApiProvider).care.listInsurancePolicies()),
);

/// Every claim with its steps and documents, newest first.
final claimsProvider = FutureProvider.autoDispose<List<Claim>>(
  (ref) => ask(() => ref.watch(apiProvider).care.listClaims()),
);

/// All questions and answers in one language, `en` or `hi`. Stays loaded, so it can be searched without a connection.
final helpTopicsProvider = FutureProvider.family<List<HelpTopic>, String>(
  (ref, language) => ask(() => ref.watch(keptApiProvider).care.listHelpTopics(language: language)),
);

/// The chat with the support team, newest first. It asks for new messages as long as somebody looks at it.
final supportMessagesProvider = AsyncNotifierProvider.autoDispose<SupportMessagesNotifier, Paged<SupportMessage>>(
  SupportMessagesNotifier.new,
);

class SupportMessagesNotifier extends PagedNotifier<SupportMessage> {
  /// Asking again brings the newest page only. Older pages that were already loaded stay.
  @override
  Future<Paged<SupportMessage>> build() async {
    ref.again(const Duration(seconds: 5));
    final before = state.value;
    final newest = await load(null);
    final last = before?.items.indexWhere((m) => m.id == newest.items.lastOrNull?.id) ?? -1;
    if (before == null || last < 0) return newest;
    return Paged([...newest.items, ...before.items.skip(last + 1)], next: before.next);
  }

  @override
  Future<Paged<SupportMessage>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).care.listSupportMessages(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

final careRepository = Provider(CareRepository.new);

/// Claims, help, and the files that go with them.
class CareRepository {
  CareRepository(this._ref);
  final Ref _ref;
  CareClient get _api => _ref.read(apiProvider).care;

  /// The first step before a file goes into a claim, a support message or a complaint: the answer has its id.
  /// JPG, PNG, HEIC or PDF, up to 25 MB.
  Future<FileRef> uploadFile(String name, Uint8List bytes) =>
      ask(() => _api.uploadCareFile(file: MultipartFile.fromBytes(bytes, filename: name)));

  Future<Claim> startReimbursement(StartReimbursementRequest request, {required String key}) =>
      _changeClaims(() => _api.startReimbursement(body: request, idempotencyKey: key));

  /// Cashless approval before a planned stay, in one of the `cashlessHospitals` of the policy.
  Future<Claim> requestPreApproval(RequestPreApprovalRequest request, {required String key}) =>
      _changeClaims(() => _api.requestPreApproval(body: request, idempotencyKey: key));

  Future<Claim> sendClaimDocument(String claimId, {required String documentId, required String fileId}) =>
      _changeClaims(
        () => _api.sendClaimDocument(
          claimId: claimId,
          body: SendClaimDocumentRequest(documentId: documentId, fileId: fileId),
        ),
      );

  /// At least one of text, topic and file. A reply comes later, in [supportMessagesProvider].
  Future<SupportMessage> sendSupportMessage(SendSupportMessageRequest message) async {
    final sent = await ask(() => _api.sendSupportMessage(body: message));
    _ref.invalidate(supportMessagesProvider);
    return sent;
  }

  /// The team calls the number of the account. Refused with `call_already_asked` while a call is still to come.
  Future<SupportCall> askForSupportCall({required String key}) =>
      ask(() => _api.askForSupportCall(idempotencyKey: key));

  Future<Claim> _changeClaims(Future<Claim> Function() call) async {
    final claim = await ask(call);
    _ref.invalidate(claimsProvider);
    return claim;
  }
}
