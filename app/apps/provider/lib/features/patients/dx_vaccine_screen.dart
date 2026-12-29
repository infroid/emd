import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/children.dart';

/// Gives one vaccine: the batch, where, and that a parent said yes. Which vaccine is due when is for a clinician to confirm.
class DxVaccineScreen extends ConsumerStatefulWidget {
  const DxVaccineScreen({super.key, required this.id, required this.vaccine});

  /// The child.
  final String id, vaccine;

  @override
  ConsumerState<DxVaccineScreen> createState() => _DxVaccineScreenState();
}

class _DxVaccineScreenState extends ConsumerState<DxVaccineScreen> with Busy {
  String _batch = '', _arm = 'left';
  bool _well = false, _agreed = false, _tried = false;

  Future<void> _give(ChildFile c, Vaccine v) async {
    setState(() => _tried = true);
    if (_batch.trim().isEmpty || !_well || !_agreed) return;
    final done = await attempt(() => ref.read(childrenProvider.notifier).give(c.id, v, batch: _batch.trim()));
    if (!done || !mounted) return;
    context.toast(context.words.patientsOnCard(v.name));
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.patientsVaccine,
      value: ref.watch(childrenProvider),
      retry: () => ref.invalidate(childrenProvider),
      panes: (context, all) {
        final c = all.where((c) => c.id == widget.id).firstOrNull;
        final v = c?.vaccines.where((v) => v.id == widget.vaccine && v.givenAt == null).firstOrNull;
        if (c == null || v == null) {
          return [
            Pane([EmdEmpty(w.patientsNoVaccine, obj: Obj.vial)]),
          ];
        }
        return [
          Pane(
            [
              EmdRow(v.name, obj: Obj.vial, sub: '${c.name}, ${c.age}'),
              if (!v.due) ...[const Gap.s(), EmdNote(w.patientsNotDue(v.when), tone: Tone.warn)],
              const Gap(),
              EmdField(
                w.patientsBatch,
                help: w.patientsBatchWhere,
                error: _tried && _batch.trim().isEmpty ? w.patientsBatchNeeded : null,
                onChanged: (t) => setState(() => _batch = t),
              ),
              const Gap(),
              EmdSeg(
                label: w.patientsWhere,
                options: [
                  for (final a in const ['left', 'right', 'thigh']) (a, w.patientsArm(a)),
                ],
                chosen: _arm,
                onChanged: (a) => setState(() => _arm = a),
              ),
              const Gap(),
              EmdCheck(
                w.patientsWell,
                on: _well,
                wrong: _tried && !_well,
                onChanged: (on) => setState(() => _well = on),
              ),
              EmdCheck(
                w.patientsParentYes(c.guardian),
                on: _agreed,
                wrong: _tried && !_agreed,
                onChanged: (on) => setState(() => _agreed = on),
              ),
            ],
            foot: [EmdButton(w.patientsGiven, onPressed: busy ? null : () => _give(c, v))],
          ),
        ];
      },
    );
  }
}
