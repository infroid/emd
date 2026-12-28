import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../day_controller.dart';
import 'reply_words.dart';

/// What was finished, and a way back for a reply that was closed too early.
class DoneList extends ConsumerStatefulWidget {
  const DoneList(this.all, {super.key, required this.onPutBack});
  final FollowUps all;
  final VoidCallback onPutBack;

  @override
  ConsumerState<DoneList> createState() => _DoneListState();
}

class _DoneListState extends ConsumerState<DoneList> with Busy {
  Future<void> _putBack(PatientReply reply) async {
    if (!await attempt(() => ref.read(clinicRepository).setReplyDone(reply.id, done: false)) || !mounted) return;
    context.toast(context.words.dayNeedsAgain(reply.name), kind: ToastKind.news);
    widget.onPutBack();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, finished = widget.all.finished;
    if (finished.isEmpty) return EmdEmpty(w.dayNothingDone, obj: Obj.tick);
    const lead = EmdAvatar('', icon: EmdIcons.check2All);
    return EmdSlab(
      children: [
        for (final f in finished)
          switch (f) {
            FinishedReply(:final reply) => EmdRow(
              reply.name,
              lead: lead,
              sub: context.didOf(reply),
              end: EmdKey(
                EmdIcons.arrowCounterclockwise,
                kind: KeyKind.flat,
                label: w.dayPutBack(reply.name),
                onPressed: busy ? null : () => _putBack(reply),
              ),
            ),
            FinishedRefill(:final refill) => EmdRow(
              refill.name,
              lead: lead,
              sub: w.dayRefillDone('${refill.medicine} ${refill.strength}'),
            ),
            FinishedOnTrack(:final group) => EmdRow(w.dayOnTrackMany(group.count), lead: lead, sub: w.dayReadDone),
          },
      ],
    );
  }
}
