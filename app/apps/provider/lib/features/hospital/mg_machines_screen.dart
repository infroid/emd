import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'people_controller.dart';
import 'widgets/machine_view.dart';
import 'widgets/new_machine_sheet.dart';

/// Which machine must nobody use, and which one is due next?
class MgMachinesScreen extends ConsumerStatefulWidget {
  const MgMachinesScreen({super.key});

  @override
  ConsumerState<MgMachinesScreen> createState() => _MgMachinesScreenState();
}

class _MgMachinesScreenState extends ConsumerState<MgMachinesScreen> with Busy {
  String? _picked;

  void _open(Machine m) {
    if (context.wide) return setState(() => _picked = m.id);
    context.sheet<void>((_) => MachineSheet(m.id));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalMachines,
      root: true,
      value: ref.watch(machinesProvider),
      retry: () => ref.invalidate(machinesProvider),
      acts: [Act(w.hospitalAddMachine, EmdIcons.plusLg, () => context.sheet<void>((_) => const NewMachineSheet()))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoMachines, obj: Obj.wrench)]),
          ];
        }
        final now = all.where((m) => m.id == _picked).firstOrNull ?? all.first;
        return [
          Pane([
            EmdSlab(
              children: [
                for (final m in all)
                  EmdRow(
                    m.name,
                    obj: m.obj,
                    sub: machineNews(context, m),
                    subTone: m.state == MachineState.ready ? Tone.muted : Tone.bad,
                    value: '${m.days}',
                    unit: w.hospitalDays,
                    valueTone: m.days < 0 ? Tone.bad : Tone.plain,
                    opens: true,
                    onPressed: () => _open(m),
                  ),
              ],
            ),
          ], flex: 3),
          Pane([MachineView(now.id)], flex: 2, phone: false),
        ];
      },
    );
  }
}

String machineNews(BuildContext context, Machine m) => m.state == MachineState.ready
    ? context.words.hospitalMachineWhy(m.why.name)
    : context.words.hospitalMachineState(m.state.name);
