import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'care_controller.dart';

/// What the doctors of the clinic have asked the nurse to do: a dressing, an injection, a vaccine.
class NuTodoScreen extends ConsumerWidget {
  const NuTodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.nurseToDo,
      value: ref.watch(jobsProvider),
      retry: () => ref.invalidate(jobsProvider),
      panes: (context, all) {
        final open = all.where((j) => j.doneAt == null).toList(), done = all.where((j) => j.doneAt != null).toList();
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoJobs, obj: Obj.tick)]),
          ];
        }
        return [
          Pane([
            EmdDayBar([
              for (final _ in done) BarPart.done,
              for (final _ in open) BarPart.waiting,
            ], label: w.nurseJobsSay(done.length, all.length)),
            const Gap(),
            if (open.isEmpty)
              EmdEmpty(w.allDone, obj: Obj.tick)
            else
              EmdSlab(
                children: [
                  for (final j in open)
                    EmdRow(
                      j.what,
                      obj: j.obj,
                      fact: '${j.person}, ${j.age}',
                      sub: w.nurseAskedBy(shortName(j.doctor)),
                      onPressed: () => context.open('nuJob', {'id': j.id}),
                    ),
                ],
              ),
          ], flex: 3),
          if (done.isNotEmpty)
            Pane([
              EmdSection(w.done, first: context.wide),
              EmdSlab(
                children: [
                  for (final j in done) EmdRow(j.what, obj: j.obj, sub: j.person, when: context.say.time(j.doneAt!)),
                ],
              ),
            ], flex: 2),
        ];
      },
    );
  }
}
