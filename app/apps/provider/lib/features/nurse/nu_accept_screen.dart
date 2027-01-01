import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/ward_tasks.dart';
import 'care_controller.dart';
import 'handover_news.dart';
import 'nu_handover_screen.dart';

/// The nurse who comes reads the handover, bed by bed, and then takes the beds. Until then they belong to the one who leaves.
class NuAcceptScreen extends ConsumerStatefulWidget {
  const NuAcceptScreen({super.key});

  @override
  ConsumerState<NuAcceptScreen> createState() => _NuAcceptScreenState();
}

class _NuAcceptScreenState extends ConsumerState<NuAcceptScreen> with Busy {
  final _read = <String>{};

  Future<void> _take() async {
    if (await attempt(ref.read(handoverProvider.notifier).take) && mounted) context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, news = handoverNews(context, ref);
    final left = news.where((n) => !_read.contains(n.bed.no)).length;
    return CarePage(
      w.nurseTakeOver,
      value: ref.watch(handoverProvider),
      retry: () => ref.invalidate(handoverProvider),
      panes: (context, h) => [
        Pane(
          [
            const Center(child: EmdObject(Obj.clipboard, size: 72)),
            const Gap(),
            const EmdRow(HandoverKeeper.next),
            const Gap(),
            HandoverRows(
              news,
              read: _read,
              onRead: (bed) => setState(() => _read.contains(bed) ? _read.remove(bed) : _read.add(bed)),
            ),
            if (h.note.isNotEmpty) ...[const Gap(), EmdNote(h.note, icon: EmdIcons.pencil)],
            const Gap(),
            EmdMore(w.nurseLeftForYou, children: [LeftTasks(ref.watch(tasksProvider).value ?? const [])]),
          ],
          foot: [
            EmdButton(
              left == 0 ? w.nurseITake : w.nurseReadLeft(left),
              onPressed: left == 0 && !busy && h.step != HandoverStep.taken ? _take : null,
            ),
          ],
        ),
      ],
    );
  }
}
