import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'console_controller.dart';
import 'widgets/check_doctor.dart';

/// Which doctor waits for us? Nobody can sign a prescription before a person at EMD has looked at the register.
class EmHomeScreen extends ConsumerStatefulWidget {
  const EmHomeScreen({super.key});

  @override
  ConsumerState<EmHomeScreen> createState() => _EmHomeScreenState();
}

class _EmHomeScreenState extends ConsumerState<EmHomeScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.consoleChecks,
      root: true,
      sub: w.consoleStaffOnly,
      value: ref.watch(checksProvider),
      retry: () => ref.invalidate(checksProvider),
      panes: (context, all) {
        final open = [
          for (final d in all)
            if (d.state == CheckState.open) d,
        ];
        final done = [
          for (final d in all)
            if (d.state != CheckState.open) d,
        ];
        final now = all.where((d) => d.id == picked).firstOrNull ?? open.firstOrNull ?? all.firstOrNull;
        return [
          Pane([
            if (open.isEmpty)
              EmdEmpty(w.consoleNoChecks, obj: Obj.tick)
            else ...[
              const Center(child: EmdObject(Obj.doctor, size: 92)),
              const Gap(),
              _list(context, open),
            ],
            if (done.isNotEmpty) ...[EmdSection(w.done), _list(context, done)],
            EmdSection(w.consoleHealth),
            EmdSlab(
              children: [
                EmdRow(w.consoleFailed, obj: Obj.letter, value: '2', unit: w.consoleOf(418), valueTone: Tone.warn),
                EmdRow(w.consoleOpenNow, obj: Obj.lock, value: '0'),
              ],
            ),
          ], width: 380),
          if (now != null) Pane([CheckDoctor(now.id)], phone: false, foot: [CheckActs(now.id)]),
        ];
      },
    );
  }

  Widget _list(BuildContext context, List<DoctorCheck> list) => EmdSlab(
    children: [
      for (final d in list)
        EmdRow(
          d.name,
          sub: d.state == CheckState.open
              ? context.words.consoleSays(d.says.name)
              : context.words.consoleState(d.state.name),
          subTone: d.state != CheckState.open || d.says == RegisterSays.same ? Tone.act : Tone.warn,
          when: d.state == CheckState.open ? context.words.consoleMin(d.waits) : null,
          opens: true,
          onPressed: () => pick(d.id, 'emCheck'),
        ),
    ],
  );
}
