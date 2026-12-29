import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../clock.dart';
import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';

/// The privacy notice and the terms in every version, newest first. Works before sign-in.
final noticeVersionsProvider = FutureProvider<List<NoticeVersion>>(
  (ref) => ask(() => ref.watch(apiProvider).care.listNoticeVersions()),
);

/// The nominee, and what the person has asked about their data.
final dataRightsProvider = FutureProvider.autoDispose<DataRights>(
  (ref) => ask(() => ref.watch(apiProvider).care.getDataRights()),
);

/// What we hold in short, and who receives it now.
final heldDataProvider = FutureProvider.autoDispose<HeldData>(
  (ref) => ask(() => ref.watch(apiProvider).care.getHeldData()),
);

/// Who answers complaints. Works before sign-in.
final grievanceOfficerProvider = FutureProvider.autoDispose<GrievanceOfficer>(
  (ref) => ask(() => ref.watch(apiProvider).care.getGrievanceOfficer()),
);

final complaintsProvider = FutureProvider.autoDispose<List<Complaint>>(
  (ref) => ask(() => ref.watch(apiProvider).care.listComplaints()),
);

/// New research on all conditions in one language, `en` or `hi`. What fits the person is picked on the phone, so the
/// server does not learn their conditions.
final researchProvider = AsyncNotifierProvider.autoDispose.family<ResearchNotifier, Paged<ResearchItem>, String>(
  ResearchNotifier.new,
);

class ResearchNotifier extends PagedNotifier<ResearchItem> {
  ResearchNotifier(this.language);
  final String language;

  @override
  Future<Paged<ResearchItem>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).care.listResearch(cursor: cursor, language: language));
    return Paged(page.items, next: page.next);
  }
}

/// Safety notices about medicines in one language, `en` or `hi`, for everybody. The phone picks the ones that fit.
final safetyNoticesProvider = FutureProvider.autoDispose.family<List<SafetyNotice>, String>(
  (ref, language) => ask(() => ref.watch(apiProvider).care.listSafetyNotices(language: language)),
);

/// The assistants that can read now. While the person signs in to a new one in the browser, it asks again until that
/// one is there.
final aiAssistantsProvider = FutureProvider.autoDispose<List<AiAssistant>>((ref) async {
  final signIn = ref.watch(_signInProvider);
  final all = await ask(() => ref.watch(apiProvider).care.listAiAssistants());
  final open = signIn != null && ref.mounted && ref.read(clockProvider).now().isBefore(signIn.until);
  if (open && all.every((a) => signIn.known.contains(a.id))) ref.again(const Duration(seconds: 3));
  return all;
});

/// The sign-in page that is open, and the assistants that were there before it.
typedef _SignIn = ({DateTime until, Set<String> known});
final _signInProvider = NotifierProvider<_SignInKeeper, _SignIn?>(_SignInKeeper.new);

class _SignInKeeper extends Notifier<_SignIn?> {
  @override
  _SignIn? build() => null;

  void open(_SignIn signIn) => state = signIn;
}

/// The one-page views that doctors can open now, newest first.
final doctorViewsProvider = FutureProvider.autoDispose<List<DoctorView>>(
  (ref) => ask(() => ref.watch(apiProvider).care.listDoctorViews()),
);

/// One page as the doctor sees it. Refused with `view_ended` after its time or when the person stopped it.
final doctorViewProvider = FutureProvider.autoDispose.family<DoctorView, String>(
  (ref, id) => ask(() => ref.watch(apiProvider).care.getDoctorView(viewId: id)),
);

final rightsRepository = Provider(RightsRepository.new);

/// What the person decides about their data, and complaints.
class RightsRepository {
  RightsRepository(this._ref);
  final Ref _ref;
  CareClient get _api => _ref.read(apiProvider).care;

  /// The files come later, in [dataRightsProvider].
  Future<DataRequest> askForDataCopy(DataCopyKind kind, {required String key}) => _change(
    [dataRightsProvider],
    () => _api.askForDataCopy(
      idempotencyKey: key,
      body: AskForDataCopyRequest(kind: kind),
    ),
  );

  /// For what cannot be changed in the app. [recordId] is the record it is about, if it is about one.
  Future<DataRequest> askForCorrection(String what, {String? recordId, required String key}) => _change(
    [dataRightsProvider],
    () => _api.askForCorrection(
      idempotencyKey: key,
      body: AskForCorrectionRequest(what: what, recordId: recordId),
    ),
  );

  /// One of the emergency contacts.
  Future<DataRights> setNominee(String contactId) =>
      _change([dataRightsProvider], () => _api.setDataNominee(body: SetDataNomineeRequest(contactId: contactId)));

  Future<DataRights> removeNominee() => _change([dataRightsProvider], () => _api.removeDataNominee());

  Future<Complaint> makeComplaint(MakeComplaintRequest complaint, {required String key}) =>
      _change([complaintsProvider], () => _api.makeComplaint(body: complaint, idempotencyKey: key));

  /// The answer is the page where the person signs in to the assistant. After that it is in [aiAssistantsProvider].
  Future<AiAssistantSignIn> connectAiAssistant(List<RecordKind> kinds) => ask(() async {
    final known = {for (final a in await _api.listAiAssistants()) a.id};
    final signIn = await _api.connectAiAssistant(body: ConnectAiAssistantRequest(recordKinds: kinds));
    _ref.read(_signInProvider.notifier).open((until: signIn.validUntil, known: known));
    return signIn;
  });

  Future<AiAssistant> stopAiAssistant(String id) =>
      _change([aiAssistantsProvider, heldDataProvider], () => _api.stopAiAssistant(assistantId: id));

  /// Shares exactly this page, which the person has seen.
  Future<DoctorView> shareDoctorView(ShareDoctorViewRequest request, {required String key}) =>
      _change([doctorViewsProvider, heldDataProvider], () => _api.shareDoctorView(body: request, idempotencyKey: key));

  Future<DoctorView> stopDoctorView(String id) =>
      _change([doctorViewsProvider, doctorViewProvider(id), heldDataProvider], () => _api.stopDoctorView(viewId: id));

  Future<T> _change<T>(List<ProviderOrFamily> touched, Future<T> Function() call) async {
    final done = await ask(call);
    touched.forEach(_ref.invalidate);
    return done;
  }
}
