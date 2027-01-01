import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/log.dart';
import '../people_controller.dart';
import 'serviced_sheet.dart';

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
  /// Out of use at once, back only after a question.
  Future<void> _set(Machine m, {required bool off}) async {
    final w = context.words, keep = ref.read(machinesProvider.notifier);
    if (!off && !await context.sure(w.hospitalBackInUse, sub: m.name, action: w.hospitalBackInUseYes)) return;
    await attempt(
      () => keep.set(m.id, off ? MachineState.stopped : MachineState.ready),
      log: (LogKind.house, off ? w.logMachineOff(m.name) : w.logMachineOn(m.name)),
    );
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
              end: EmdSwitch(
                on: off,
                label: w.hospitalOutOfUse,
                onChanged: busy || (off && !m.mayReturn) ? null : (on) => _set(m, off: on),
              ),
            ),
          ],
        ),
        if (off && !m.mayReturn) ...[const Gap.s(), Words.small(w.hospitalStaysOut, center: true)],
        const Gap(),
        if (m.booked == null)
          EmdButton(w.hospitalBookEngineer, wide: true, onPressed: busy ? null : () => attempt(() => keep.book(m.id)))
        else
          EmdButton(
            w.hospitalServiced,
            wide: true,
            onPressed: busy ? null : () => context.sheet<void>((_) => ServicedSheet(m)),
          ),
        if (m.past.isNotEmpty) ...[
          EmdSection(w.hospitalPast),
          EmdSlab(
            children: [
              for (final p in m.past)
                EmdRow(
                  w.hospitalMachineWhy(p.why.name),
                  sub: [p.by, if (p.paper.isNotEmpty) p.paper, if (!p.passed) w.hospitalCheckResult('no')].join(', '),
                  subTone: p.passed ? Tone.muted : Tone.bad,
                  value: context.say.date(p.day, year: true),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
