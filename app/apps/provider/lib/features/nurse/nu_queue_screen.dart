import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'care_controller.dart';

/// The nurse of a clinic: whose vitals does a doctor want before the visit? The next one stands large, the rest wait below.
class NuQueueScreen extends ConsumerWidget {
  const NuQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.nurseQueue,
      root: true,
      sub: 'Asha Clinic',
      value: ref.watch(waitingProvider),
      retry: () => ref.invalidate(waitingProvider),
      panes: (context, all) {
        final open = [
              for (final p in all)
                if (!p.done) p,
            ],
            done = [
              for (final p in all)
                if (p.done) p,
            ];
        final next = open.firstOrNull;
        return [
          Pane([
            if (next == null)
              EmdEmpty(w.nurseQueueDone, obj: Obj.tick)
            else
              EmdSlab.pad(
                children: [
                  const Center(child: EmdObject(Obj.cuff, size: 92)),
                  const Gap(),
                  Words.title('${next.token}, ${next.name}', center: true),
                  Words(next.why, center: true),
                  const Gap(),
                  EmdButton(
                    w.nurseTakeVitals,
                    wide: true,
                    onPressed: () => context.open('nuVitals', {'id': next.token}),
                  ),
                ],
              ),
          ], flex: 3),
          Pane([
            if (open.length > 1) ...[
              EmdSection(w.nurseThen, first: context.wide),
              EmdSlab(children: [for (final p in open.skip(1)) _row(context, p)]),
            ],
            if (done.isNotEmpty) ...[
              EmdSection(w.nurseWithDoctor),
              EmdSlab(children: [for (final p in done) _row(context, p)]),
            ],
          ], flex: 2),
        ];
      },
    );
  }

  Widget _row(BuildContext context, Waiting p) => EmdRow(
    p.name,
    lead: EmdAvatar(p.token),
    sub: p.why,
    end: p.done ? const EmdTick(on: true) : null,
    opens: !p.done,
    onPressed: () => context.open('nuVitals', {'id': p.token}),
  );
}
