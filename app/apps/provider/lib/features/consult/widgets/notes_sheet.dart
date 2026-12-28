import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../consult_controller.dart';
import '../listening.dart';
import 'consent_line.dart';

/// What was heard, and the doctor's own note, which only the clinic sees.
class NotesSheet extends ConsumerStatefulWidget {
  const NotesSheet(this.visitId, {super.key, required this.note, required this.onSave});
  final String visitId;
  final TextEditingController note;

  /// True when the note is saved.
  final Future<bool> Function() onSave;

  @override
  ConsumerState<NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends ConsumerState<NotesSheet> with Busy {
  Future<void> _done() async {
    if (await widget.onSave() && mounted) context.closeSheet<void>();
  }

  Future<void> _delete() => attempt(() async {
    final deleted = await deleteRecording(context, ref, widget.visitId);
    if (deleted && mounted) context.toast(context.words.consultDeleted, icon: EmdIcons.trash3);
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.visitId)).value;
    if (visit == null) return const SizedBox();
    final heard = visit.wasRecorded || ref.watch(listeningProvider(visit.id)).begun;
    return EmdSheet(
      title: w.consultNotes,
      foot: [EmdButton.secondary(w.done, onPressed: busy ? null : _done)],
      children: [
        TalkSoFar(visit),
        const Gap(),
        EmdField(w.consultOwnNote, controller: widget.note, hint: w.consultOnlyClinic, lines: 2),
        if (heard) ...[
          const Gap(),
          EmdButton.quiet(w.consultDeleteRecording, red: true, wide: true, onPressed: busy ? null : _delete),
        ],
      ],
    );
  }
}

/// What both have said until now.
class TalkSoFar extends StatelessWidget {
  const TalkSoFar(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (visit.transcript.isEmpty) Words(context.words.consultNothingHeard, tone: Tone.muted),
      for (final turn in visit.transcript) ...[
        _Turn(turn, name: context.firstNameOf(visit.name, starts: true)),
        const Gap(),
      ],
    ],
  );
}

/// What one of the two said, with what matters for the visit standing out.
class _Turn extends StatelessWidget {
  const _Turn(this.turn, {required this.name});
  final TranscriptTurn turn;
  final String name;

  @override
  Widget build(BuildContext context) {
    final mine = turn.speaker == TranscriptSpeaker.doctor;
    return EmdBubble(
      '',
      mine: mine,
      say: mine ? context.words.consultYou : name,
      children: [
        WordParts([for (final s in turn.spans) WordPart(s.text, strong: s.matters)]),
      ],
    );
  }
}
