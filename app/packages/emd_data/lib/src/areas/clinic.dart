import 'dart:typed_data';

import 'package:dio/dio.dart' show MultipartFile, Options;
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../net/again.dart';
import '../net/api.dart';
import 'my_visits.dart';

/// The clinic the person works at. The API has no list of them yet, so it is the one of the samples.
final clinicIdProvider = Provider<String>((ref) => 'nair-family-clinic');

/// The queue. It moves the whole day without the person: people book, arrive, and answer an offer.
final clinicDayProvider = FutureProvider<ClinicDay>((ref) {
  ref.again(const Duration(minutes: 1));
  return ask(() => ref.watch(apiProvider).clinic.getClinicDay(clinicId: ref.watch(clinicIdProvider)));
});

final clinicVisitProvider = FutureProvider.autoDispose.family<ClinicVisit, String>(
  (ref, visitId) =>
      ask(() => ref.watch(apiProvider).clinic.getClinicVisit(clinicId: ref.watch(clinicIdProvider), visitId: visitId)),
);

/// Replies, refills and who is on track. New replies come in the whole day.
final followUpsProvider = FutureProvider<FollowUps>((ref) {
  ref.again(const Duration(minutes: 1));
  return ask(() => ref.watch(apiProvider).clinic.getFollowUps(clinicId: ref.watch(clinicIdProvider)));
});

/// The one page a patient shares. Every load is written into the patient's log of who saw their records.
final sharedPatientPageProvider = FutureProvider.autoDispose.family<SharedPatientPage, String>(
  (ref, patientId) => ask(
    () =>
        ref.watch(apiProvider).clinic.getSharedPatientPage(clinicId: ref.watch(clinicIdProvider), patientId: patientId),
  ),
);

final clinicRepository = Provider(ClinicRepository.new);

/// What the clinic does during the day and after a visit.
class ClinicRepository {
  ClinicRepository(this._ref);
  final Ref _ref;
  ClinicClient get _api => _ref.read(apiProvider).clinic;
  String get _clinic => _ref.read(clinicIdProvider);

  Future<QueuedVisit> addWalkIn(AddWalkInRequest who, {required String key}) =>
      _change([clinicDayProvider], () => _api.addWalkIn(clinicId: _clinic, idempotencyKey: key, body: who));

  /// Refused with `not_here_yet` for somebody who has not arrived.
  Future<ClinicDay> takeNext(String visitId) =>
      _change([clinicDayProvider], () => _api.takeNext(clinicId: _clinic, visitId: visitId));

  /// A no after a yes deletes the audio and the transcript at once.
  Future<ClinicVisit> setRecordingConsent(String visitId, {required bool agreed, String? agreedBy}) => _change(
    [clinicVisitProvider(visitId)],
    () => _api.setRecordingConsent(
      clinicId: _clinic,
      visitId: visitId,
      body: SetRecordingConsentRequest(agreed: agreed, agreedBy: agreedBy),
    ),
  );

  /// Sends one stretch of recording: M4A, OGG or WAV, told by the end of [name]. This takes longer than other calls.
  Future<ClinicVisit> draftFromRecording(
    String visitId,
    Uint8List audio, {
    required String name,
    required String key,
  }) => _change(
    [clinicVisitProvider(visitId)],
    () => _api.draftFromRecording(
      clinicId: _clinic,
      visitId: visitId,
      idempotencyKey: key,
      audio: MultipartFile.fromBytes(audio, filename: name),
      options: Options(sendTimeout: const Duration(minutes: 2), receiveTimeout: const Duration(minutes: 2)),
    ),
  );

  Future<ClinicVisit> recordAllergies(String visitId, PatientAllergies allergies) => _change([
    clinicVisitProvider(visitId),
    sharedPatientPageProvider,
  ], () => _api.recordAllergies(clinicId: _clinic, visitId: visitId, body: allergies));

  /// Says who a visit belongs to, when somebody walked in without a name. Refused with `patient_known` when it has a file already.
  Future<ClinicVisit> identify(String visitId, IdentifyPatientRequest who) => _change([
    clinicVisitProvider(visitId),
    clinicDayProvider,
  ], () => _api.identifyPatient(clinicId: _clinic, visitId: visitId, body: who));

  /// Replaces the whole draft. It is saved also with mistakes: what stops the signature comes back in `problems`.
  Future<VisitDraft> saveDraft(String visitId, SaveVisitDraftRequest draft) => _change([
    clinicVisitProvider(visitId),
  ], () => _api.saveVisitDraft(clinicId: _clinic, visitId: visitId, body: draft));

  /// Signs the draft the doctor has just read, by its [version], and sends it to the patient. It cannot be taken back.
  /// Also after a no the visit loads again, because `draft_changed` means that there is another draft to read.
  Future<ClinicVisit> sign(String visitId, {required int version, required String key}) async {
    try {
      return await _change(
        [clinicDayProvider, sharedPatientPageProvider, myVisitProvider(visitId), myVisitSharingProvider(visitId)],
        () => _api.signPrescription(
          clinicId: _clinic,
          visitId: visitId,
          idempotencyKey: key,
          body: SignPrescriptionRequest(version: version),
        ),
      );
    } finally {
      _ref.invalidate(clinicVisitProvider(visitId));
    }
  }

  /// Stops the ringing for a possible red flag, on every phone of the clinic.
  Future<PatientReply> noteSeen(String replyId) =>
      _change([followUpsProvider], () => _api.noteReplySeen(clinicId: _clinic, replyId: replyId));

  /// Somebody without the app was called for the check-in.
  Future<PatientToCall> noteCheckInCall(String visitId) =>
      _change([followUpsProvider], () => _api.noteCheckInCall(clinicId: _clinic, visitId: visitId));

  /// Only keeps the moment. The phone makes the call.
  Future<PatientReply> noteCall(String replyId) =>
      _change([followUpsProvider], () => _api.noteReplyCall(clinicId: _clinic, replyId: replyId));

  /// Refused with `follow_up_off` when the patient has stopped messages.
  Future<PatientReply> writeTo(String replyId, String text, {required String key}) => _change(
    [followUpsProvider],
    () => _api.sendReplyMessage(
      clinicId: _clinic,
      replyId: replyId,
      idempotencyKey: key,
      body: SendReplyMessageRequest(text: text),
    ),
  );

  /// Holds the next free time of today and asks the patient.
  Future<PatientReply> offerVisit(String replyId, {required String key}) => _change([
    followUpsProvider,
    clinicDayProvider,
  ], () => _api.offerVisit(clinicId: _clinic, replyId: replyId, idempotencyKey: key));

  /// The only thing that closes a reply, or puts it back.
  Future<PatientReply> setReplyDone(String replyId, {required bool done}) => _change(
    [followUpsProvider],
    () => _api.setReplyDone(
      clinicId: _clinic,
      replyId: replyId,
      body: SetReplyDoneRequest(done: done),
    ),
  );

  /// All of them or none.
  Future<List<ClinicRefillRequest>> approveRefills(List<String> ids) => _change(
    [followUpsProvider],
    () => _api.approveRefills(
      clinicId: _clinic,
      body: ApproveRefillsRequest(refillRequestIds: ids),
    ),
  );

  /// Marks the group that was on the screen as read. An answer that came in later stays unread.
  Future<OnTrackGroup> readOnTrack(OnTrackGroup seen) => _change(
    [followUpsProvider],
    () => _api.readOnTrack(
      clinicId: _clinic,
      body: ReadOnTrackRequest(until: seen.until),
    ),
  );

  Future<T> _change<T>(List<ProviderOrFamily> touched, Future<T> Function() call) async {
    final done = await ask(call);
    touched.forEach(_ref.invalidate);
    return done;
  }
}
