import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/symptom_words.dart';
import '../check_in.dart';

/// One question with its answers.
class CheckInStep extends StatelessWidget {
  const CheckInStep(this.visit, this.now, this.checkIn, {super.key});
  final MyVisit visit;
  final CheckInAnswers now;
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final (question, help) = switch (now.step) {
      0 => (w.linkPagesHowAreYou, _since(context)),
      1 => (w.linkPagesAnyOfThese, w.linkPagesAllThatFit),
      _ => (w.linkPagesAnythingElse(shortName(visit.doctor.name)), w.linkPagesCanBeEmpty),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSteps(
          at: now.step + 1,
          of: CheckInAnswers.steps,
          label: w.linkPagesStep(now.step + 1, CheckInAnswers.steps),
        ),
        const Gap(),
        Words.title(question, center: true),
        const Gap.s(),
        Words(help, tone: Tone.muted, center: true),
        const Gap(),
        ...switch (now.step) {
          0 => [_feelings(context)],
          1 => [_symptoms(context)],
          _ => _note(context),
        },
      ],
    );
  }

  /// "3 days on Glimepiride" when the visit started one medicine, else the day of the visit.
  String _since(BuildContext context) {
    final w = context.words, days = context.say.now.indiaDay.since(visit.visitedOn);
    final started = visit.medicines.where((m) => m.comparedToLast == MedicineComparison.new2).toList();
    return days > 0 && started.length == 1
        ? w.linkPagesDaysOn(days, started.single.medicine.name)
        : w.linkPagesSinceVisit(context.say.date(visit.visitedOn));
  }

  Widget _feelings(BuildContext context) => EmdKeys.big([
    for (final f in CheckInFeeling.values)
      KeyItem(context.feelingOf(f), obj: f.obj, on: now.feeling == f, onPressed: () => checkIn.feel(f)),
  ]);

  Widget _symptoms(BuildContext context) => EmdKeys.big([
    for (final s in visit.checkIn.symptoms)
      KeyItem(context.symptomOf(s), obj: s.obj, on: now.symptoms.contains(s), onPressed: () => checkIn.flip(s)),
    KeyItem(context.words.linkPagesNoneOfThese, obj: Obj.tick, on: now.none, onPressed: checkIn.chooseNone),
  ]);

  List<Widget> _note(BuildContext context) => [
    EmdField(
      context.words.linkPagesYourWords,
      nameHidden: true,
      hint: context.words.linkPagesYourWords,
      start: now.note,
      lines: 3,
      capitals: TextCapitalization.sentences,
      onChanged: checkIn.write,
    ),
    const Gap.group(),
    CheckInGiven(now),
  ];
}

/// The answers so far, as pictures.
class CheckInGiven extends StatelessWidget {
  const CheckInGiven(this.now, {super.key});
  final CheckInAnswers now;

  @override
  Widget build(BuildContext context) => EmdRings([
    if (now.feeling case final f?) RingItem(context.feelingOf(f), obj: f.obj),
    for (final s in now.symptoms) RingItem(context.symptomOf(s), obj: s.obj),
    if (now.none) RingItem(context.words.linkPagesNoneOfThese, obj: Obj.tick),
  ], size: 72);
}

/// The clinic has it. That does not mean that anybody has read it, and the page says so.
class CheckInSent extends StatelessWidget {
  const CheckInSent(this.visit, this.now, {super.key});
  final MyVisit visit;
  final CheckInAnswers now;

  @override
  Widget build(BuildContext context) {
    final w = context.words, note = now.note.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(
          w.linkPagesSentTo(shortName(visit.doctor.name)),
          obj: Obj.chat,
          words: w.linkPagesNotRead,
          small: true,
        ),
        const Gap.group(),
        CheckInGiven(now),
        if (note.isNotEmpty) ...[const Gap(), EmdBubble(note, mine: true)],
      ],
    );
  }
}
