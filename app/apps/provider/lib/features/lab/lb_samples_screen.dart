import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'lab_controller.dart';
import 'widgets/tube_view.dart';
import 'widgets/walk_in_sheet.dart';

/// Where is each tube, and which one is late?
class LbSamplesScreen extends ConsumerStatefulWidget {
  const LbSamplesScreen({super.key});

  @override
  ConsumerState<LbSamplesScreen> createState() => _LbSamplesScreenState();
}

class _LbSamplesScreenState extends ConsumerState<LbSamplesScreen> with Picks {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labSamples,
      root: true,
      value: ref.watch(tubesProvider),
      retry: () => ref.invalidate(tubesProvider),
      numbers: (all) => context.wide
          ? [
              ('${all.where((t) => t.stage != TubeStage.released).length}', w.labOpen),
              ('${all.where((t) => t.stage == TubeStage.checked).length}', w.labToSign),
              ('${all.where((t) => t.late).length}', w.labLate),
            ]
          : const [],
      acts: [
        Act(w.labScanTube, EmdIcons.qrCodeScan, () => pick('4468', 'lbSample')),
        if (RoleScope.of(context) == StaffRole.lab)
          Act(w.labAddPerson, EmdIcons.personPlus, () => context.sheet<void>((_) => const WalkInSheet())),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.labNoTubes, obj: Obj.lab)]),
          ];
        }
        final shown = [
          for (final t in all)
            if ((t.stage != TubeStage.released) == _open) t,
        ]..sort((a, b) => a.late == b.late ? a.due.compareTo(b.due) : (a.late ? -1 : 1));
        final now = all.where((t) => t.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane([
            EmdSeg(
              label: w.labShow,
              options: [(true, w.labInLab), (false, w.labReleased)],
              chosen: _open,
              onChanged: (on) => setState(() => _open = on),
            ),
            const Gap(),
            EmdTable<Tube>(
              rows: shown,
              onOpen: (t) => pick(t.id, 'lbSample'),
              isOpen: context.wide ? (t) => t.id == now.id : null,
              columns: [
                EmdCol(w.labTube, (t) => EmdCell(t.id, strong: true), by: (t) => t.id),
                EmdCol(
                  w.labPatient,
                  (t) => EmdCell(t.name, sub: '${t.age}, ${w.sex(t.sex)}'),
                  flex: 3,
                  by: (t) => t.name,
                ),
                EmdCol(w.labTests, (t) => EmdCell(t.tests), flex: 2, by: (t) => t.tests),
                EmdCol(w.labWhere, (t) => _where(context, t), flex: 2, by: (t) => t.stage.index),
                EmdCol(
                  w.labDue,
                  (t) => EmdCell(context.say.clock(t.due), tone: t.late ? Tone.bad : Tone.plain, end: true),
                  end: true,
                  by: (t) => t.due,
                ),
              ],
              row: (t) => EmdRow(
                t.name,
                lead: EmdAvatar(t.id),
                sub: t.trouble == null ? t.tests : w.labTrouble(t.trouble!),
                subTone: t.trouble == null ? Tone.muted : Tone.bad,
                end: EmdStages(
                  at: t.stage.index,
                  of: TubeStage.values.length,
                  bad: t.trouble != null,
                  label: w.labStage(t.stage.name),
                ),
                opens: true,
                onPressed: () => pick(t.id, 'lbSample'),
              ),
            ),
          ], flex: 3),
          Pane([TubeView(now.id)], phone: false, foot: [TubeActs(now.id)]),
        ];
      },
    );
  }

  Widget _where(BuildContext context, Tube t) {
    final w = context.words;
    if (t.trouble != null) return EmdCell(w.labTrouble(t.trouble!), tone: Tone.bad);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        EmdStages(at: t.stage.index, of: TubeStage.values.length, label: w.labStage(t.stage.name)),
        Words.small(t.where ?? w.labStage(t.stage.name)),
      ],
    );
  }
}
