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
import 'widgets/handover_rows.dart';

/// The nurse who comes reads the handover, bed by bed, and then takes the beds. Until then they belong to the one who leaves.
class NuAcceptScreen extends ConsumerStatefulWidget {
  const NuAcceptScreen({super.key});

  @override
  ConsumerState<NuAcceptScreen> createState() => _NuAcceptScreenState();
}

class _NuAcceptScreenState extends ConsumerState<NuAcceptScreen> with Busy {
  final _read = <String>{};

  void _tick(String bed) => setState(() => _read.add(bed));

  Future<void> _take() async {
    if (await attempt(ref.read(handoverProvider.notifier).take) && mounted) context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, news = handoverNews(context, ref);
    final left = [...news.where((n) => !_read.contains(n.bed.no))];
    return CarePage(
      w.nurseTakeOver(HandoverKeeper.next.split(' ').first),
      value: ref.watch(handoverProvider),
      retry: () => ref.invalidate(handoverProvider),
      panes: (context, h) => [
        Pane(
          [
            HandoverRows(news, read: _read, onRead: _tick),
            if (h.note.isNotEmpty) ...[const Gap(), EmdNote(h.note, icon: EmdIcons.pencil)],
            const Gap(),
            EmdMore(w.nurseLeftForYou, children: [LeftTasks(ref.watch(tasksProvider).value ?? const [])]),
          ],
          foot: [
            if (left.isEmpty)
              EmdButton(w.nurseITake, onPressed: !busy && h.step != HandoverStep.taken ? _take : null)
            else
              EmdButton(
                w.nurseReadLeft(left.length),
                onPressed: () => openHandover(context, news, left.first, read: _read, onRead: _tick),
              ),
          ],
        ),
      ],
    );
  }
}
