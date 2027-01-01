import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'lab_controller.dart';
import 'machines_controller.dart';

/// Can I trust the machines today?
class LbMachinesScreen extends ConsumerWidget {
  const LbMachinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, tubes = ref.watch(tubesProvider).value ?? const <Tube>[];
    int on(LabMachine m) => tubes.where((t) => t.stage == TubeStage.running && t.where == m.name).length;
    return CarePage(
      w.labMachines,
      root: true,
      value: ref.watch(machinesProvider),
      retry: () => ref.invalidate(machinesProvider),
      panes: (context, all) => [
        if (all.isEmpty) Pane([EmdEmpty(w.labNoMachines, obj: Obj.microscope)]),
        for (final m in all)
          Pane([
            EmdSlab.pad(
              children: [
                EmdRow(
                  m.name,
                  lead: EmdAvatar('', icon: m.outside ? EmdIcons.truckFront : EmdIcons.speedometer2),
                  sub: m.tests,
                  value: '${on(m)}',
                  valueSub: m.outside ? w.labOut : w.labRunning,
                ),
                if (!m.outside) ...[
                  const Gap.s(),
                  EmdTrend(m.control, lo: m.lo, hi: m.hi, height: 70, label: w.labControlSay(m.control.join(', '))),
                ],
                const Gap.s(),
                ..._state(context, m),
              ],
            ),
          ]),
      ],
    );
  }

  List<Widget> _state(BuildContext context, LabMachine m) {
    final w = context.words;
    if (m.outside) return [EmdStateLine(w.labPickup(context.say.clock(16 * 60)), icon: EmdIcons.check2)];
    if (m.passed case final at?) {
      return [EmdStateLine(w.labControlPassed(context.say.clock(at)), icon: EmdIcons.check2)];
    }
    return [
      EmdStateLine(
        m.failed == null ? w.labControlDue : w.labControlFailed(context.say.clock(m.failed!)),
        icon: EmdIcons.exclamationTriangle,
        tone: m.failed == null ? Tone.warn : Tone.bad,
      ),
      const Gap(),
      EmdButton(
        m.failed == null ? w.labRunControl : w.labControlAgain,
        wide: true,
        onPressed: () => context.sheet<void>((_) => _ControlSheet(m)),
      ),
    ];
  }
}

/// What the control gave. Outside its limits the machine stands still until a control passes.
class _ControlSheet extends ConsumerStatefulWidget {
  const _ControlSheet(this.machine);
  final LabMachine machine;

  @override
  ConsumerState<_ControlSheet> createState() => _ControlSheetState();
}

class _ControlSheetState extends ConsumerState<_ControlSheet> with Busy {
  double? _value;

  Future<void> _save() async {
    final w = context.words, m = widget.machine, now = context.say.now.minuteOfDay, value = _value!;
    final keep = ref.read(machinesProvider.notifier);
    if (!await attempt(() => keep.ran(m.name, value, now)) || !mounted) return;
    final fits = value >= m.lo && value <= m.hi;
    context
      ..toast(fits ? w.labControlOk : w.labControlStops(m.name), kind: fits ? ToastKind.done : ToastKind.news)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.machine;
    String n(double x) => context.say.number(x, decimals: 1);
    return EmdSheet(
      title: w.labControlValue,
      sub: w.labControlRange(n(m.lo), n(m.hi)),
      foot: [EmdButton(w.save, onPressed: _value == null || busy ? null : _save)],
      children: [
        const Center(child: EmdObject(Obj.microscope, size: 92)),
        const Gap(),
        EmdField(
          m.name,
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (t) => setState(() => _value = double.tryParse(t.trim().replaceAll(',', '.'))),
        ),
      ],
    );
  }
}
