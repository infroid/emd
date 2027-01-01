import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../../../shared/store_items.dart';

/// The next two weeks, a piece for each day: as long as it lasts.
class LastsBar extends StatelessWidget {
  const LastsBar(this.item, {super.key});
  final StoreItem item;

  @override
  Widget build(BuildContext context) => EmdDayBar([
    for (var d = 0; d < 14; d++)
      d < item.days
          ? (item.toBuy ? BarPart.bad : BarPart.now)
          : item.coming > 0
          ? BarPart.waiting
          : BarPart.open,
  ], label: context.words.storeLastsSay(item.days));
}

class ItemView extends ConsumerStatefulWidget {
  const ItemView(this.id, {super.key});
  final String id;

  @override
  ConsumerState<ItemView> createState() => _ItemViewState();
}

class _ItemViewState extends ConsumerState<ItemView> with Busy {
  /// Broken, lost or used up: it leaves the shelf with a reason.
  Future<void> _gone(StoreItem i) async {
    final w = context.words;
    final why = await context.askOne(w.storeGone, const ['broken', 'expired', 'lost'], say: w.storeGoneWhy);
    if (why == null || !mounted) return;
    if (await attempt(() => ref.read(itemsProvider.notifier).take(i.id, 1)) && mounted) {
      context.toast(w.storeWritten(i.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, i = ref.watch(itemsProvider).requireValue.where((i) => i.id == widget.id).firstOrNull;
    if (i == null) return EmdEmpty(w.storeNoItems, obj: Obj.box);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: EmdObject(i.obj, size: 92)),
        const Gap(),
        Words.title(i.name, center: true),
        Words.small(w.storeShelf(i.shelf), center: true),
        const Gap(),
        EmdFacts([('${i.have}', i.unit), ('${i.aDay}', w.storeADay), ('${i.days}', w.storeDays)]),
        const Gap(),
        LastsBar(i),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.storeFrom, i.from),
              FactLine(w.storePrice, context.say.rupees(i.rupees)),
              if (i.coming > 0) FactLine(w.storeOnTheWay, '${i.coming}', Tone.act),
              if (i.ends != null) FactLine(w.storeUseFirst, i.ends!, Tone.warn),
            ]),
          ],
        ),
        const Gap.slab(),
        EmdButton.secondary(w.storeGone, wide: true, onPressed: busy ? null : () => _gone(i)),
      ],
    );
  }
}
