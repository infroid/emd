import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/sample_desk.dart';

typedef _Machine = ({String name, String tests, int? passed, int running, List<double> control});

final _machinesProvider = AsyncNotifierProvider<_Machines, List<_Machine>>(_Machines.new);

/// Before patients' tubes, each machine runs a control whose value is known. Limits are samples. For a clinician to confirm.
class _Machines extends SampleDesk<List<_Machine>> {
  @override
  List<_Machine> filled() => const [
    (
      name: 'Machine 1',
      tests: 'Sugar, kidney, liver',
      passed: 485,
      running: 8,
      control: [4.0, 4.1, 3.9, 4.0, 4.2, 4.1],
    ),
    (name: 'Machine 2', tests: 'Blood count', passed: null, running: 0, control: [12.1, 12.0, 12.3, 12.2, 12.4]),
    (name: 'Suvidha Lab', tests: 'Thyroid, rare tests', passed: 500, running: 3, control: []),
  ];
  @override
  List<_Machine> empty() => const [];

  Future<void> pass(String name, int at) => change(
    (all) => all.withOne(
      (m) => m.name == name,
      (m) => (name: m.name, tests: m.tests, passed: at, running: m.running, control: m.control),
    ),
  );
}

/// Can I trust the machines today?
class LbMachinesScreen extends ConsumerStatefulWidget {
  const LbMachinesScreen({super.key});

  @override
  ConsumerState<LbMachinesScreen> createState() => _LbMachinesScreenState();
}

class _LbMachinesScreenState extends ConsumerState<LbMachinesScreen> with Busy {
  Future<void> _pass(_Machine m) async {
    final now = context.say.now;
    if (!await attempt(() => ref.read(_machinesProvider.notifier).pass(m.name, now.hour * 60 + now.minute))) return;
    if (mounted) context.toast(context.words.labControlOk);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labMachines,
      root: true,
      value: ref.watch(_machinesProvider),
      retry: () => ref.invalidate(_machinesProvider),
      panes: (context, all) => [
        if (all.isEmpty) Pane([EmdEmpty(w.labNoMachines, obj: Obj.microscope)]),
        for (final m in all)
          Pane([
            EmdSlab.pad(
              children: [
                EmdRow(
                  m.name,
                  lead: EmdAvatar('', icon: m.control.isEmpty ? EmdIcons.truckFront : EmdIcons.speedometer2),
                  sub: m.tests,
                  value: '${m.running}',
                  valueSub: m.control.isEmpty ? w.labOut : w.labRunning,
                ),
                if (m.control.isNotEmpty) ...[
                  const Gap.s(),
                  EmdTrend(
                    m.control,
                    lo: m.control.first - .5,
                    hi: m.control.first + .5,
                    height: 70,
                    label: w.labControlSay(m.control.join(', ')),
                  ),
                ],
                const Gap.s(),
                if (m.passed == null) ...[
                  EmdStateLine(w.labControlDue, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
                  const Gap(),
                  EmdButton(w.labRunControl, wide: true, onPressed: busy ? null : () => _pass(m)),
                ] else
                  EmdStateLine(
                    m.control.isEmpty
                        ? w.labPickup(context.say.clock(16 * 60))
                        : w.labControlPassed(context.say.clock(m.passed!)),
                    icon: EmdIcons.check2,
                  ),
              ],
            ),
          ]),
      ],
    );
  }
}
