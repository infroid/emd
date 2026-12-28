import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'orders_controller.dart';
import 'widgets/order_view.dart';

/// Where is each order? One whose bill does not match stands on top.
class SkOrdersScreen extends ConsumerStatefulWidget {
  const SkOrdersScreen({super.key});

  @override
  ConsumerState<SkOrdersScreen> createState() => _SkOrdersScreenState();
}

class _SkOrdersScreenState extends ConsumerState<SkOrdersScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.storeOrders,
      root: true,
      value: ref.watch(ordersProvider),
      retry: () => ref.invalidate(ordersProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.storeNoOrders, obj: Obj.box)]),
          ];
        }
        final now = all.where((o) => o.id == picked).firstOrNull ?? all.first;
        return [
          Pane([
            EmdSlab(
              children: [
                for (final o in all)
                  EmdRow(
                    o.from,
                    sub: o.clash ? w.storeClash : w.storeStage(o.stage.name),
                    subTone: o.clash ? Tone.bad : Tone.muted,
                    under: [const Gap(), OrderWay(o)],
                    value: context.say.rupees(o.sum),
                    opens: true,
                    onPressed: () => pick(o.id, 'skOrder'),
                  ),
              ],
            ),
          ], width: 380),
          Pane([OrderView(now.id)], phone: false, foot: [OrderAct(now.id)]),
        ];
      },
    );
  }
}
