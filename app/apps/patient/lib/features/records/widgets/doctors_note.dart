import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// What the doctor wrote, to read without opening a file: what to do now, what was found, and when to go to a hospital.
///
/// For a clinician to confirm: how a note is put into plain words, and who checks it. The signed paper stays the one that counts.
class DoctorsNote extends StatelessWidget {
  const DoctorsNote(this.note, {super.key});
  final VisitNote note;

  @override
  Widget build(BuildContext context) {
    final w = context.words, warning = note.warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note.steps.isNotEmpty) ...[
          EmdSection(w.recordsToDo),
          EmdSlab(
            children: [for (final step in note.steps) EmdRow(step.title, obj: _picture(step.kind), sub: step.detail)],
          ),
        ],
        if (warning != null) ...[const Gap.slab(), EmdNote(warning, title: w.recordsGoToHospital, tone: Tone.bad)],
        if (note.findings.isNotEmpty) ...[
          EmdSection(w.recordsDoctorWrote),
          EmdFactLines([for (final f in note.findings) FactLine(f.name, f.value)]),
        ],
      ],
    );
  }

  static Obj _picture(NoteStepKind kind) => switch (kind) {
    NoteStepKind.medicine => Obj.tablet,
    NoteStepKind.measure => Obj.heartmonitor,
    NoteStepKind.test => Obj.lab,
    NoteStepKind.nextVisit => Obj.calendar,
    _ => Obj.tick,
  };
}
