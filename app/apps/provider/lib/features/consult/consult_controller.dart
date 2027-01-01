import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension VisitFacts on ClinicVisit {
  bool get signed => signedAt != null;

  /// Under 18: a parent agrees for them, and the dose goes by weight.
  bool get isChild => age != null && age! < 18;

  /// The patient said yes, and that yes still holds.
  bool mayRecordAt(DateTime now) =>
      !signed && (recordingConsent?.agreed ?? false) && now.isBefore(recordingConsent!.until);
  bool get agreedAtCheckIn => recordingConsent?.asked == RecordingConsentAsked.atCheckIn;

  /// Something of the visit was heard, so there is audio to delete.
  bool get wasRecorded => recordedSeconds > 0 || transcript.isNotEmpty;
  DraftMedicine? lineOf(String? id) => draft.medicines.where((m) => m.id == id).firstOrNull;
  bool get hasDictated => draft.medicines.any((m) => m.source == DraftMedicineSource.dictated);
}

extension LineFacts on DraftMedicine {
  bool get toConfirm => change != null && !change!.confirmed;
  bool get isNew => comparedToLast == MedicineComparison.new2;

  /// The line as it stands, to be sent back. What the doctor said about it goes with it.
  DraftMedicineInput asInput({bool? changeConfirmed, String? allergyReason, bool? bothOnPurpose}) => DraftMedicineInput(
    id: id,
    medicine: medicine,
    changeConfirmed: changeConfirmed ?? change?.confirmed ?? false,
    allergyReason: allergyReason ?? this.allergyReason,
    bothOnPurpose: bothOnPurpose ?? this.bothOnPurpose,
  );
}

/// What stops the signature, the server's reasons first and in its order.
///
/// It lets a line pass that says when but not how much. Here that stops the signature too, because nobody may have to guess a dose.
/// For a clinician to confirm.
List<DraftProblem> whatStops(ClinicVisit visit) {
  final known = visit.draft.problems, listed = {for (final p in known) p.draftMedicineId};
  final noAmount = [
    for (final m in visit.draft.medicines)
      if ((m.medicine.amount == null || m.medicine.unit == null) &&
          m.medicine.instructions == null &&
          !listed.contains(m.id))
        DraftProblem(code: DraftProblemCode.lineIncomplete, draftMedicineId: m.id),
  ];
  return [...known, ...noAmount]..sort((a, b) => a.code.index.compareTo(b.code.index));
}

/// A draft while it is changed. Saving replaces the whole of it, so a change starts from all that is there.
class DraftEdit {
  DraftEdit(VisitDraft d)
    : clinicNote = d.clinicNote,
      medicines = [for (final m in d.medicines) m.asInput()],
      diagnoses = [...d.diagnoses],
      tests = [...d.tests],
      testsInMonths = d.testsInMonths,
      advice = d.advice,
      nextVisitInDays = d.nextVisitInDays,
      remindPatient = d.remindPatient,
      uncheckedSeen = d.uncheckedSeen;

  String? clinicNote, advice;
  List<DraftMedicineInput> medicines;
  List<VisitDiagnosis> diagnoses;
  List<String> tests;
  int? testsInMonths, nextVisitInDays;
  bool remindPatient, uncheckedSeen;

  /// The yes of the doctor to the line as it stands.
  void confirm(DraftMedicine line) => _put(line.id, line.asInput(changeConfirmed: true));

  /// Given in spite of the allergy. The reason stays in the record.
  void giveAllTheSame(DraftMedicine line, String reason) => _put(line.id, line.asInput(allergyReason: reason));

  /// The same medicine stands on two lines, and it should.
  void keepBoth(DraftMedicine line) => _put(line.id, line.asInput(bothOnPurpose: true));

  /// Another dose or another medicine on the same line. A yes to what stood there before does not count for it.
  void replace(String id, PrescribedMedicine medicine) =>
      _put(id, DraftMedicineInput(id: id, medicine: medicine, changeConfirmed: false));
  void add(PrescribedMedicine medicine) =>
      medicines.add(DraftMedicineInput(medicine: medicine, changeConfirmed: false));
  void remove(String id) => medicines.removeWhere((m) => m.id == id);

  void _put(String id, DraftMedicineInput line) => medicines = [for (final m in medicines) m.id == id ? line : m];

  SaveVisitDraftRequest get request => SaveVisitDraftRequest(
    clinicNote: clinicNote,
    medicines: medicines,
    diagnoses: diagnoses,
    tests: tests,
    testsInMonths: tests.isEmpty ? null : testsInMonths,
    advice: advice,
    nextVisitInDays: nextVisitInDays,
    remindPatient: remindPatient,
    uncheckedSeen: uncheckedSeen,
  );
}

/// The medicines that the doctor has taken off the draft of a visit. What the patient took until now stops with the signature.
final takenOffProvider = NotifierProvider.family<TakenOff, Set<String>, String>(TakenOff.new);

class TakenOff extends Notifier<Set<String>> {
  TakenOff(this.visitId);
  final String visitId;
  @override
  Set<String> build() => const {};
  void add(String medicine) => state = {...state, medicine};

  /// What is on the draft again was not taken off.
  Set<String> outOf(List<DraftMedicine> lines) => {
    for (final name in state)
      if (!lines.any((l) => sameMedicine(l.medicine.name, name))) name,
  };
}

extension ChangeDraft on WidgetRef {
  /// Changes the draft as it is now and saves it. A recording may have brought new lines since the sheet was opened.
  Future<VisitDraft> changeDraft(String visitId, void Function(DraftEdit edit) change) async {
    final visit = await read(clinicVisitProvider(visitId).future), edit = DraftEdit(visit.draft);
    change(edit);
    return read(clinicRepository).saveDraft(visitId, edit.request);
  }
}
