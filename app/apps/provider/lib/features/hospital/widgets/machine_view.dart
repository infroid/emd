import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/reason_sheet.dart';
import '../people_controller.dart';

class MachineSheet extends StatelessWidget {
  const MachineSheet(this.id, {super.key});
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
  /// Who did it goes into the past of the machine.
  Future<void> _serviced(Machine m) async {
    final w = context.words;
    final by = await context.askReason(
      w.hospitalServicedBy,
      sub: m.name,
      offered: const ['Kaveri Engineering', 'Biocare Service'],
      action: w.save,
    );
    if (by == null || !mounted) return;
    await attempt(() => ref.read(machinesProvider.notifier).serviced(m.id, by));
  }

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
          EmdButton(w.hospitalBookEngineer, wide: true, onPressed: busy ? null : () => attempt(() => keep.book(m.id)))
        else
          EmdButton(w.hospitalServiced, wide: true, onPressed: busy ? null : () => _serviced(m)),
        if (m.past.isNotEmpty) ...[
          EmdSection(w.hospitalPast),
          EmdSlab(
            children: [
              for (final p in m.past)
                EmdRow(w.hospitalMachineWhy(p.why.name), sub: p.by, value: context.say.date(p.day, year: true)),
            ],
          ),
        ],
      ],
    );
  }
}
