import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'lab_controller.dart';
import 'widgets/check_view.dart';

/// Reports that wait for the second check, the critical ones on top.
class LbVerifyScreen extends ConsumerStatefulWidget {
  const LbVerifyScreen({super.key});

  @override
  ConsumerState<LbVerifyScreen> createState() => _LbVerifyScreenState();
}

class _LbVerifyScreenState extends ConsumerState<LbVerifyScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labToSignTitle,
      root: true,
      value: ref.watch(tubesProvider),
      retry: () => ref.invalidate(tubesProvider),
      panes: (context, all) {
        final wait = [
          for (final t in all)
            if (t.stage == TubeStage.checked) t,
        ]..sort((a, b) => a.critical == b.critical ? a.due.compareTo(b.due) : (a.critical ? -1 : 1));
        if (wait.isEmpty) {
          return [
            Pane([EmdEmpty(w.labAllSigned, obj: Obj.tick)]),
          ];
        }
        final now = wait.where((t) => t.id == picked).firstOrNull ?? wait.first;
        return [
          Pane([
            const Center(child: EmdObject(Obj.report, size: 92)),
            const Gap(),
            EmdSlab(
              children: [
                for (final t in wait)
                  EmdRow(
                    '${t.name}, ${t.age}',
                    lead: EmdAvatar(t.id),
                    sub: t.critical
                        ? w.labCritical(t.values.firstWhere((v) => v.critical).name)
                        : t.values.isEmpty
                        ? t.tests
                        : w.labOffIn(t.off, t.tests),
                    subTone: t.critical ? Tone.bad : (t.off > 0 ? Tone.warn : Tone.muted),
                    when: context.say.clock(t.due),
                    onPressed: () => pick(t.id, 'lbCheck'),
                  ),
              ],
            ),
          ], width: 380),
          Pane([CheckView(now.id)], phone: false, foot: [CheckActs(now.id)]),
        ];
      },
    );
  }
}
