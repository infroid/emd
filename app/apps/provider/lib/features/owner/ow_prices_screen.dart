import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/prices.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'widgets/price_sheet.dart';

/// One price list for the desk, the bills, the set-up and the web page. No bill can ask for more than what stands here.
class OwPricesScreen extends ConsumerWidget {
  const OwPricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerPrices,
      value: ref.watch(pricesProvider(firm)),
      retry: () => ref.invalidate(pricesProvider(firm)),
      acts: [
        Act(w.ownerPriceAdd, EmdIcons.plusLg, () => context.sheet<void>((_) => PriceSheet(firm)), main: context.wide),
        Act(w.ownerRateCard, EmdIcons.printer, () => context.toast(w.printing)),
      ],
      panes: (context, all) => [
        Pane([
          if (all.isEmpty) EmdEmpty(w.ownerNoPrices, obj: Obj.pricetag),
          for (final (i, group) in [
            for (final g in PriceGroup.values)
              if (all.any((p) => p.group == g)) g,
          ].indexed) ...[
            EmdSection(w.ownerPriceGroup(group.name), first: i == 0),
            EmdSlab(
              children: [
                for (final p in all)
                  if (p.group == group) _row(context, firm, p),
              ],
            ),
          ],
        ], flex: 3),
        Pane([
          // For a lawyer to confirm: rates on display in Marathi, Hindi and English, by the new law of Maharashtra.
          EmdMoment(w.ownerCardTitle, obj: Obj.pricetag, words: w.ownerCardWhat, small: true),
        ], flex: 2),
      ],
    );
  }

  Widget _row(BuildContext context, Firm firm, Price p) {
    final w = context.words, today = context.say.now.indiaDay, soon = p.from != null && p.from! > today;
    return EmdRow(
      p.name,
      obj: p.picture,
      sub: soon
          ? w.ownerPriceSoon(context.say.rupees(p.price), context.say.date(p.from!))
          : p.was != null
          ? w.ownerPriceWas(context.say.rupees(p.was!))
          : p.agreed.isEmpty
          ? null
          : w.ownerAgreed(p.agreed.length),
      subTone: p.was != null ? Tone.warn : Tone.muted,
      value: context.say.rupees(p.on(today)),
      onPressed: () => context.sheet<void>((_) => PriceSheet(firm, price: p)),
    );
  }
}
