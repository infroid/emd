import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/log.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import '../../shared/store_items.dart';
import '../../shared/store_orders.dart';

/// The basket fills itself with what lasts under a week, sorted by supplier. Above a limit the manager or the owner says yes
/// first. Who can say it needs to ask nobody.
class SkBuyScreen extends ConsumerStatefulWidget {
  const SkBuyScreen({super.key});

  @override
  ConsumerState<SkBuyScreen> createState() => _SkBuyScreenState();
}

class _SkBuyScreenState extends ConsumerState<SkBuyScreen> with Busy {
  final _less = <String, int>{};

  int _many(StoreItem i) => (i.buys + (_less[i.id] ?? 0)).clamp(0, 9990);

  Future<void> _send(List<StoreItem> buys, int sum, {required bool asks}) async {
    final w = context.words, say = context.say, role = RoleScope.of(context);
    final basket = {
      for (final i in buys)
        if (_many(i) > 0) i: _many(i),
    };
    final sums = <String, int>{};
    for (final MapEntry(key: i, value: many) in basket.entries) {
      sums.update(i.from, (s) => s + many * i.rupees, ifAbsent: () => many * i.rupees);
    }
    final what = [for (final s in sums.entries) '${s.key} ${say.rupees(s.value)}'].join(', ');
    final orders = ref.read(ordersProvider.notifier), owner = ref.read(asksProvider(role.firm).notifier);
    final ok = await attempt(() async {
      final ids = await orders.send(basket, say.date(say.now.indiaDay), asks: asks);
      if (!asks) return;
      final low = w.storeLowSoon(basket.length);
      await owner.add(AskKind.order, seatOf(role).person, role, what, low, no: ids.join(','), sum: sum);
    }, log: asks ? null : (LogKind.house, w.logOrder(say.rupees(sum), sums.keys.join(', '))));
    if (!ok || !mounted) return;
    setState(_less.clear);
    context.toast(asks ? w.storeManagerAsked : w.storeSent);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.storeToBuy,
      value: ref.watch(itemsProvider),
      retry: () => ref.invalidate(itemsProvider),
      panes: (context, all) {
        final buys = [
          for (final i in all)
            if (i.toBuy) i,
        ];
        if (buys.isEmpty) {
          return [
            Pane([EmdEmpty(w.storeNothingToBuy, obj: Obj.tick)]),
          ];
        }
        final sum = buys.fold(0, (a, i) => a + _many(i) * i.rupees), from = {for (final i in buys) i.from};
        final asks = sum > OrdersKeeper.limit && RoleScope.of(context) != StaffRole.hospitalOwner;
        return [
          Pane([
            for (final (n, f) in from.indexed) ...[
              EmdSection(f, first: n == 0),
              EmdSlab(
                children: [
                  for (final i in buys)
                    if (i.from == f)
                      EmdRow(
                        i.name,
                        sub: context.say.rupees(_many(i) * i.rupees),
                        end: EmdStepper(
                          value: _many(i),
                          step: 10,
                          max: 9990,
                          less: w.storeLess(i.name),
                          more: w.storeMore(i.name),
                          onChanged: (n) => setState(() => _less[i.id] = n.toInt() - i.buys),
                        ),
                      ),
                ],
              ),
            ],
          ], flex: 3),
          Pane(
            [
              Center(child: EmdObject(Obj.box, size: context.wide ? 120 : 72)),
              const Gap(),
              EmdBig(context.say.rupees(sum), over: w.storeBeforeTax, center: true),
              if (asks)
                Words.small(w.storeOverLimit(context.say.rupees(OrdersKeeper.limit)), center: true, tone: Tone.warn),
            ],
            flex: 2,
            foot: [
              EmdButton(
                asks ? w.storeAskManager : w.storeSendOrder,
                wide: true,
                onPressed: busy || sum == 0 ? null : () => _send(buys, sum, asks: asks),
              ),
            ],
          ),
        ];
      },
    );
  }
}
