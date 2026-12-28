import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../net/api.dart';
import '../net/paged.dart';
import 'abha.dart';
import 'record_shares.dart';
import 'rights.dart';
import 'visits.dart';

/// Everybody who waits for an answer, newest first. None of them can see anything yet.
final consentRequestsProvider = FutureProvider.autoDispose<List<ConsentRequest>>(
  (ref) => ask(() => ref.watch(apiProvider).abha.listConsentRequests()),
);

/// Refused with `request_gone` once it was answered or withdrawn.
final consentRequestProvider = FutureProvider.autoDispose.family<ConsentRequest, String>(
  (ref, id) => ask(() => ref.watch(apiProvider).abha.getConsentRequest(requestId: id)),
);

/// Everybody who can read some of the records now, newest first.
final consentsProvider = FutureProvider.autoDispose<List<Consent>>(
  (ref) => ask(() => ref.watch(apiProvider).abha.listConsents()),
);

/// Refused with `consent_gone` once it has ended.
final consentProvider = FutureProvider.autoDispose.family<Consent, String>(
  (ref, id) => ask(() => ref.watch(apiProvider).abha.getConsent(consentId: id)),
);

/// What was denied, stopped or ended by itself, newest first.
final endedConsentsProvider = AsyncNotifierProvider.autoDispose<EndedConsentsNotifier, Paged<EndedConsent>>(
  EndedConsentsNotifier.new,
);

class EndedConsentsNotifier extends PagedNotifier<EndedConsent> {
  @override
  Future<Paged<EndedConsent>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).abha.listEndedConsents(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// The record at ABDM behind a request or a consent, by its `artefactId`. To show, copy and save, not to read.
final consentArtefactProvider = FutureProvider.autoDispose.family<ConsentArtefact, String>(
  (ref, artefactId) => ask(() => ref.watch(apiProvider).abha.getConsentArtefact(artefactId: artefactId)),
);

final consentsRepository = Provider(ConsentsRepository.new);

/// What the person answers to those who want to read their records. After a refusal nothing is shared.
class ConsentsRepository {
  ConsentsRepository(this._ref);
  final Ref _ref;
  AbhaClient get _api => _ref.read(apiProvider).abha;

  /// Gives what was asked for, or less. More is refused with `more_than_asked`.
  Future<Consent> approve(
    String requestId, {
    required List<RecordKind> kinds,
    required DateRange recordDates,
    required int accessDays,
  }) => _change(
    [consentRequestsProvider, consentRequestProvider(requestId), consentsProvider, abhaProvider, heldDataProvider],
    () => _api.approveConsentRequest(
      requestId: requestId,
      body: ApproveConsentRequest(kinds: kinds, recordDates: recordDates, accessDays: accessDays),
    ),
  );

  /// Says no. The answer is the receipt.
  Future<EndedConsent> deny(String requestId) => _change([
    consentRequestsProvider,
    consentRequestProvider(requestId),
    endedConsentsProvider,
    abhaProvider,
  ], () => _api.denyConsentRequest(requestId: requestId));

  /// Ends it now. What was seen or saved before cannot be taken back. Without an answer it goes on.
  Future<EndedConsent> stop(String consentId) => _change([
    consentsProvider,
    consentProvider(consentId),
    endedConsentsProvider,
    recordSharesProvider,
    heldDataProvider,
    visitsProvider,
    visitProvider,
  ], () => _api.stopConsent(consentId: consentId));

  /// Tells support that something looks wrong. It denies and stops nothing.
  Future<ConsentReport> report(String artefactId, {String? note}) => ask(
    () => _api.reportConsent(
      body: ReportConsentRequest(artefactId: artefactId, note: note),
    ),
  );

  Future<T> _change<T>(List<ProviderOrFamily> touched, Future<T> Function() call) async {
    final done = await ask(call);
    touched.forEach(_ref.invalidate);
    return done;
  }
}
