import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/leavers.dart';
import '../../../shared/move_bed.dart';
import '../../../shared/ward.dart';

/// What happens at a bed now and then: a check, another bed, going, or something that went wrong.
/// [onMoved] gets the new bed.
Future<void> openBedMore(BuildContext context, String bed, {required ValueChanged<String> onMoved}) =>
    context.sheet<void>((_) => _BedMore(bed, onMoved));

class _BedMore extends ConsumerStatefulWidget {
  const _BedMore(this.bed, this.onMoved);
  final String bed;
  final ValueChanged<String> onMoved;

  @override
  ConsumerState<_BedMore> createState() => _BedMoreState();
}

class _BedMoreState extends ConsumerState<_BedMore> with Busy {
  void _go(String page) {
    final id = widget.bed, open = context.open;
    context.closeSheet<void>();
    open(page, {'id': id});
  }

  Future<void> _move(List<WardBed> free) async {
    final w = context.words;
    final to = await context.askOne(
      w.nurseMoveTo,
      free,
      say: (b) => w.nurseBed(b.no),
      sub: (b) => b.news,
      obj: (_) => Obj.bed,
    );
    if (to == null || !mounted) return;
    if (!await attempt(() => ref.read(bedThingsProvider).move(widget.bed, to.no)) || !mounted) return;
    final moved = widget.onMoved;
    context
      ..toast(w.nurseMoved(to.no))
      ..closeSheet<void>();
    moved(to.no);
  }

  /// Nobody leaves while the summary, the bill or the medicines are open. Whoever goes all the same is written down by the doctor.
  Future<void> _left(WardBed b, Leaver? leaver) async {
    final w = context.words;
    if (!await context.sure(w.nurseLeftAsk(b.name!), action: w.nurseHasLeft) || !mounted) return;
    if (!await attempt(() => ref.read(bedThingsProvider).left(b.no)) || !mounted) return;
    context
      ..toast(w.nurseLeftDone(b.no))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(myWardProvider).value ?? const <WardBed>[];
    final b = all.where((b) => b.no == widget.bed).firstOrNull;
    final leaver = ref.watch(leaversProvider).value?.where((l) => l.bed == widget.bed).firstOrNull;
    final free = [
      for (final b in all)
        if (b.state == PlaceState.free) b,
    ];
    if (b == null || !b.isUsed) return EmdSheet(title: w.nurseBed(widget.bed));
    final ready = leaver?.holds.isEmpty ?? false;
    return EmdSheet(
      title: w.nurseBed(b.no),
      sub: b.name,
      children: [
        EmdSlab(
          children: [
            EmdRow(w.nurseUsed, obj: Obj.injection, onPressed: () => _go('nuUse')),
            EmdRow(
              w.nurseOtherBed,
              obj: Obj.bed,
              sub: free.isEmpty ? w.nurseNoFreeBed : null,
              onPressed: busy || free.isEmpty ? null : () => _move(free),
            ),
            EmdRow(
              w.nurseHasLeft,
              obj: Obj.door,
              sub: leaver == null
                  ? w.nurseNotSentHome
                  : ready
                  ? null
                  : w.nurseStillOpen(leaver.holds.length),
              onPressed: ready && !busy ? () => _left(b, leaver) : null,
            ),
            EmdRow(w.wentWrong, obj: Obj.flag, onPressed: () => _go('stWrong')),
          ],
        ),
      ],
    );
  }
}
