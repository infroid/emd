import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../round_controller.dart';

/// Takes the blood of one person. The person first, then each tube at the bedside, so that no tube is ever labelled later. It works
/// without a network. The order of the tubes is a sample. For a clinician to confirm.
class CollectCard extends ConsumerStatefulWidget {
  const CollectCard(this.id, {super.key});
  final String id;

  @override
  ConsumerState<CollectCard> createState() => _CollectCardState();
}

class _CollectCardState extends ConsumerState<CollectCard> with Busy {
  bool _person = false;

  @override
  void didUpdateWidget(CollectCard old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) _person = false;
  }

  Future<void> _failed() async {
    final w = context.words;
    final why = await context.askOne(w.labWhyNot, const ['away', 'vein', 'food', 'no'], say: w.labReason);
    if (why != null && mounted) context.toast(w.labWardTold);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = ref.watch(roundProvider).requireValue.where((c) => c.id == widget.id).firstOrNull;
    if (c == null) return EmdEmpty(w.labNoRound, obj: Obj.scooter);
    if (c.isDone) return EmdMoment(w.labCollected, obj: Obj.vial, words: c.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.vial, size: 92)),
        const Gap(),
        Words.title('${c.name}, ${c.age}', center: true),
        Words.small(c.place, center: true),
        if (c.note != null) ...[const Gap(), EmdNote(w.labNote(c.note!), tone: Tone.warn)],
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.labPerson,
              obj: Obj.idcard,
              sub: _person ? w.labPersonRight : w.labPersonAsk,
              subTone: _person ? Tone.act : Tone.muted,
              end: _person
                  ? const EmdTick(on: true)
                  : EmdButton.secondary(w.labScan, small: true, onPressed: () => setState(() => _person = true)),
            ),
            for (final (i, (colour, test)) in c.tubes.indexed)
              EmdRow(
                w.labColour(colour),
                obj: Obj.lab,
                sub: test,
                end: i < c.done
                    ? const EmdTick(on: true)
                    : EmdButton.secondary(
                        w.labScan,
                        small: true,
                        onPressed: _person && i == c.done && !busy
                            ? () => attempt(() => ref.read(roundProvider.notifier).took(c.id))
                            : null,
                      ),
              ),
          ],
        ),
        const Gap(),
        EmdButton.quiet(w.labCouldNot, onPressed: _failed),
      ],
    );
  }
}
