import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'people_controller.dart';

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
    context.sheet<void>((_) => _MachineSheet(m.id));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalMachines,
      root: true,
      value: ref.watch(machinesProvider),
      retry: () => ref.invalidate(machinesProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoMachines, obj: Obj.heartmonitor)]),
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

class _MachineSheet extends StatelessWidget {
  const _MachineSheet(this.id);
  final String id;

  @override
  Widget build(BuildContext context) => EmdSheet(title: context.words.hospitalMachine, children: [MachineView(id)]);
}

/// One machine: what is due, who comes, and the switch that takes it out of use.
class MachineView extends ConsumerStatefulWidget {
  const MachineView(this.id, {super.key});
  final String id;

  @override
  ConsumerState<MachineView> createState() => _MachineViewState();
}

class _MachineViewState extends ConsumerState<MachineView> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, m = ref.watch(machinesProvider).requireValue.firstWhere((m) => m.id == widget.id);
    final keep = ref.read(machinesProvider.notifier), off = m.state != MachineState.ready;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: EmdObject(m.obj, size: 92)),
        const Gap(),
        Words.title(m.name, center: true),
        Words.small(m.place, center: true),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(
                w.hospitalMachineWhy(m.why.name),
                m.days < 0 ? w.hospitalLate(-m.days) : w.hospitalIn(m.days),
                m.days < 0 ? Tone.bad : Tone.plain,
              ),
              FactLine(w.hospitalEngineer, m.booked ?? w.hospitalNotBooked, m.booked == null ? Tone.warn : Tone.plain),
            ]),
          ],
        ),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.hospitalOutOfUse,
              sub: w.hospitalOutOfUseWhat,
              end: EmdSwitch(
                on: off,
                label: w.hospitalOutOfUse,
                onChanged: busy
                    ? null
                    : (on) => attempt(() => keep.set(m.id, on ? MachineState.stopped : MachineState.ready)),
              ),
            ),
          ],
        ),
        const Gap(),
        if (m.booked == null)
          EmdButton(w.hospitalBookEngineer, wide: true, onPressed: busy ? null : () => attempt(() => keep.book(m.id))),
      ],
    );
  }
}
