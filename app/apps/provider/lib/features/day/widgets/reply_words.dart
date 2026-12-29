import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/symptom_words.dart';

extension ReplyFacts on PatientReply {
  bool get isRed => flag == ReplyFlag.possibleRedFlag;

  /// Days since the visit when the answer came.
  int get day => repliedAt.indiaDay.since(visitedOn);

  /// What the doctor wrote last about this answer, if anything. An offered visit also goes out as a message: that one is not counted.
  ClinicMessage? get written => messages
      .where((m) => m.sender == ClinicMessageSender.doctor && m.sentAt.isAfter(repliedAt) && !_isOffer(m))
      .lastOrNull;

  bool _isOffer(ClinicMessage m) =>
      offeredVisit != null && m.sentAt.difference(offeredVisit!.offeredAt).abs() < const Duration(seconds: 5);

  /// Something was done about it, so it can be closed. A possible red flag needs a voice: a message is not enough, unless there is no
  /// number to call. For a clinician to confirm.
  bool get answered => calledAt != null || ((!isRed || phone == null) && written != null);
}

/// What a reply says, in the words of the clinic.
extension ReplyWords on BuildContext {
  /// "Fever, vomiting". Null when there is none.
  String? symptomsOf(Iterable<ReplySymptom> all) {
    final names = {for (final s in all) symptomOf(s.symptom).toLowerCase()};
    return names.isEmpty ? null : firstLetterUp(names.join(', '));
  }

  /// Why it was put here: what is new, what did not go away, and what was started at the visit. Only facts, no advice.
  String whyOf(PatientReply r) {
    final w = words,
        isNew = symptomsOf(r.symptoms.where((s) => s.isNew)),
        old = symptomsOf(r.symptoms.where((s) => !s.isNew));
    return [
      if (r.symptoms.isEmpty && r.feeling == CheckInFeeling.worse) w.dayFeelsWorse,
      if (old != null) w.dayStillThere(r.day, old.toLowerCase()),
      if (isNew != null) w.dayNewSince(isNew.toLowerCase()),
      if (r.startedMedicines.isNotEmpty) w.dayStarted(r.startedMedicines.join(', ')),
    ].join(' ');
  }

  /// What was done about it last. Null: nothing yet.
  String? didOf(PatientReply r) {
    final offer = r.offeredVisit, name = firstNameOf(r.name), w = words;
    final did = [
      if (r.seenAt case final at? when r.isRed) (at, w.daySeenAt(ago(at).toLowerCase())),
      if (r.calledAt case final at?) (at, w.dayYouCalled(ago(at).toLowerCase())),
      if (r.written case final m? when offer == null) (m.sentAt, w.dayYouWrote(ago(m.sentAt).toLowerCase())),
      if (offer != null)
        (
          offer.offeredAt,
          switch (offer.answer) {
            VisitOfferAnswer.waiting => w.dayOfferOpen(say.time(offer.startsAt)),
            VisitOfferAnswer.accepted => w.dayOfferTaken(name, say.time(offer.startsAt)),
            VisitOfferAnswer.otherTime => w.dayOfferOther(name, say.time(offer.startsAt)),
          },
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return did.isEmpty ? null : did.map((d) => d.$2).join(' ');
  }
}
