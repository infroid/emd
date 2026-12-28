import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import 'queue_sheets.dart';

/// The day as a ring, a piece for each visit, and the person who is next in its middle.
class NextPatient extends StatelessWidget {
  const NextPatient(this.day, {super.key});
  final ClinicDay day;

  @override
  Widget build(BuildContext context) {
    final w = context.words, next = day.queue.first, name = context.patientName(next.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.parts(
            [for (var i = 0; i < day.seen; i++) RingPart.done, for (final _ in day.queue) RingPart.todo],
            size: 212,
            label: w.daySayDial(name, day.seen, day.queue.length),
            children: [PatientFace.large(next.name)],
          ),
        ),
        const Gap(),
        Words.title(name, center: true),
        WordParts(
          [
            WordPart(context.say.time(next.startsAt)),
            for (final part in context.toKnow(next)) ...[const WordPart(', '), part],
          ],
          tone: Tone.muted,
          center: true,
        ),
        const Gap(),
        EmdButton(w.dayStart, wide: true, onPressed: () => context.open('dxConsult', {'id': next.id})),
      ],
    );
  }
}
