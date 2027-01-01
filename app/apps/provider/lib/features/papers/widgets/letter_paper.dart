import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../letters_controller.dart';

/// A letter word for word, as it comes out of the printer. For a clinician and a lawyer to confirm: every sentence here.
class LetterPaper extends StatelessWidget {
  const LetterPaper(this.letter, {super.key, this.signed = true});
  final Letter letter;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final w = context.words, l = letter;
    return EmdSlab.pad(
      children: [
        SideBySide(
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Words.head(l.doctor), Words.small('${l.place}\n${w.papersRegistration(l.registration)}')],
          ),
          end: Words.small(context.say.date(l.at.indiaDay, year: true)),
        ),
        const Gap.slab(),
        EmdProse(_text(context)),
        const Gap.slab(),
        Words.small(
          signed ? w.papersSignedAt(context.say.dayTime(l.at)) : w.papersNotSigned,
          tone: signed ? Tone.muted : Tone.warn,
        ),
      ],
    );
  }

  List<ProsePart> _text(BuildContext context) {
    final w = context.words, l = letter, name = l.name.isEmpty ? w.papersThePatient : l.name;
    String day(int after) => context.say.date(l.at.indiaDay.add(after));
    final own = [if (l.words.isNotEmpty) ProsePart.quote(l.words)];
    return [
      ProsePart.head(w.papersLetter(l.kind.name)),
      ...switch (l.kind) {
        LetterKind.sick => [
          ProsePart(w.papersExamined(name, day(0))),
          ...own,
          ProsePart(w.papersAdviseRest(l.days, day(0), day(l.days - 1))),
          ProsePart(w.papersMayReturn(day(l.days))),
        ],
        LetterKind.fit => [ProsePart(w.papersExamined(name, day(0))), ProsePart(w.papersFitFor(name)), ...own],
        LetterKind.referral => [
          ProsePart.part(w.papersToWhom(l.to.isEmpty ? '…' : l.to)),
          ProsePart(w.papersPleaseSee(name)),
          ...own,
          ProsePart(w.papersSummaryGoes),
        ],
      },
    ];
  }
}

/// The whole letter to read, and what can be done with it. Closes with true when somebody does it.
class LetterSheet extends StatelessWidget {
  const LetterSheet(this.letter, {super.key, required this.act, required this.icon, this.signed = true});
  final Letter letter;
  final String act;
  final EmdIcon icon;
  final bool signed;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.papersLetter(letter.kind.name),
    foot: [EmdButton(act, icon: icon, onPressed: () => context.closeSheet(true))],
    children: [LetterPaper(letter, signed: signed)],
  );
}
