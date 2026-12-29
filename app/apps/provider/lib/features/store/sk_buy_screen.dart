import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'items_controller.dart';

/// The basket fills itself with what lasts under a week, sorted by supplier. Above a limit the manager says yes first.
class SkBuyScreen extends ConsumerStatefulWidget {
  const SkBuyScreen({super.key});

  @override
  ConsumerState<SkBuyScreen> createState() => _SkBuyScreenState();
}

class _SkBuyScreenState extends ConsumerState<SkBuyScreen> with Busy {
  static const _limit = 25000;
  final _less = <String, int>{};

  int _many(StoreItem i) => (i.buys + (_less[i.id] ?? 0)).clamp(0, 9990);

  Future<void> _send(int sum) async {
    if (!await attempt(() => ref.read(itemsProvider.notifier).ordered()) || !mounted) return;
    context.toast(sum > _limit ? context.words.storeManagerAsked : context.words.storeSent);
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
              if (sum > _limit)
                Words.small(w.storeOverLimit(context.say.rupees(_limit)), center: true, tone: Tone.warn),
            ],
            flex: 2,
            foot: [
              EmdButton(
                sum > _limit ? w.storeAskManager : w.storeSendOrder,
                wide: true,
                onPressed: busy || sum == 0 ? null : () => _send(sum),
              ),
            ],
          ),
        ];
      },
    );
  }
}
