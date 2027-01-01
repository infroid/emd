import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/store_items.dart';
import 'widgets/item_view.dart';
import 'widgets/new_item_sheet.dart';

/// How long does each thing last? The one that runs out first is on top.
class SkStockScreen extends ConsumerStatefulWidget {
  const SkStockScreen({super.key});

  @override
  ConsumerState<SkStockScreen> createState() => _SkStockScreenState();
}

class _SkStockScreenState extends ConsumerState<SkStockScreen> with Picks {
  String _find = '';
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words, buys = ref.watch(itemsProvider).value?.where((i) => i.toBuy).length ?? 0;
    return CarePage(
      w.storeStock,
      root: true,
      value: ref.watch(itemsProvider),
      retry: () => ref.invalidate(itemsProvider),
      acts: [
        Act(w.storeBasket(buys), EmdIcons.bagCheck, () => context.open('skBuy'), main: buys > 0),
        Act(w.storeNew, EmdIcons.plusLg, () => context.sheet<void>((_) => const NewItemSheet())),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.storeNoItems, obj: Obj.box)]),
          ];
        }
        final find = _find.toLowerCase(), sorted = [...all]..sort((a, b) => a.days.compareTo(b.days));
        final shown = [
          for (final i in sorted)
            if (i.name.toLowerCase().contains(find)) i,
        ];
        final now = all.where((i) => i.id == picked).firstOrNull ?? shown.firstOrNull ?? sorted.first;
        return [
          Pane([
            EmdSearch(w.storeFind, onChanged: (t) => setState(() => _find = t.trim())),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.nothingHere, obj: Obj.box)
            else
              EmdTable<StoreItem>(
                rows: context.wide ? shown : (_all || find.isNotEmpty ? shown : shown.take(5).toList()),
                isOpen: context.wide ? (i) => i == now : null,
                onOpen: (i) => pick(i.id, 'skItem'),
                columns: [
                  EmdCol(w.storeThing, (i) => EmdCell(i.name, strong: true), flex: 3, by: (i) => i.name),
                  EmdCol(w.storeShelfWord, (i) => EmdCell(i.shelf), flex: 1, from: 520, by: (i) => i.shelf),
                  EmdCol(w.storeLeft, (i) => EmdCell('${i.have}', end: true), flex: 1, end: true, by: (i) => i.have),
                  EmdCol(w.storeLasts, LastsBar.new),
                  EmdCol(
                    w.storeDaysHead,
                    (i) => EmdCell('${i.days}', tone: i.toBuy ? Tone.warn : Tone.plain),
                    flex: 1,
                    by: (i) => i.days,
                  ),
                ],
                row: (i) => EmdRow(
                  i.name,
                  obj: i.obj,
                  sub: i.coming > 0 ? w.storeComing(i.coming) : w.storeHave(i.have, i.unit),
                  subTone: i.coming > 0 ? Tone.act : Tone.muted,
                  value: '${i.days}',
                  unit: w.storeDays,
                  valueTone: i.toBuy ? Tone.warn : Tone.plain,
                  opens: true,
                  onPressed: () => pick(i.id, 'skItem'),
                ),
              ),
            if (!context.wide && !_all && find.isEmpty && shown.length > 5) ...[
              const Gap(),
              EmdButton.quiet(w.storeSeeAll(shown.length), onPressed: () => setState(() => _all = true)),
            ],
          ], flex: 3),
          Pane([ItemView(now.id)], flex: 2, phone: false),
        ];
      },
    );
  }
}
