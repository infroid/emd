import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/incidents.dart';

/// One thing that went wrong, and the one question about it: what changes?
class IncidentSheet extends ConsumerStatefulWidget {
  const IncidentSheet(this.incident, {super.key});
  final Incident incident;

  @override
  ConsumerState<IncidentSheet> createState() => _IncidentSheetState();
}

class _IncidentSheetState extends ConsumerState<IncidentSheet> with Busy {
  String _answer = '';

  Future<void> _save() async {
    final ok = await attempt(() => ref.read(incidentsProvider.notifier).close(widget.incident.id, _answer.trim()));
    if (ok && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, i = widget.incident;
    return EmdSheet(
      title: w.incidentKind(i.kind.name),
      sub: '${i.where}, ${context.say.onDay(i.at.indiaDay)}',
      foot: [if (i.open) EmdButton(w.save, onPressed: busy || _answer.trim().isEmpty ? null : _save)],
      children: [
        Words(i.what),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.hospitalHurt, w.incidentHurt(i.hurt.name), i.hurt == Hurt.badly ? Tone.bad : Tone.plain),
            ]),
          ],
        ),
        const Gap(),
        if (i.open)
          EmdField(
            w.hospitalWhatChanges,
            hint: w.hospitalWhatChangesHint,
            lines: 2,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => setState(() => _answer = t),
          )
        else
          EmdNote(i.answer, title: w.hospitalWhatChanges),
      ],
    );
  }
}
