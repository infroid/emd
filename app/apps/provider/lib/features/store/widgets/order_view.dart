import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../../../shared/store_orders.dart';

class OrderWay extends StatelessWidget {
  const OrderWay(this.order, {super.key});
  final StoreOrder order;

  @override
  Widget build(BuildContext context) => EmdStages(
    at: order.stage == OrderStage.paid ? OrderStage.values.length : order.stage.index,
    of: OrderStage.values.length,
    bad: order.clash,
    label: order.says(context.words),
  );
}

extension OrderWords on StoreOrder {
  /// Where the order is, in words.
  String says(AppWords w) => clash
      ? w.storeClash
      : refused
      ? w.storeRefused
      : w.storeStage(stage.name);
}

/// What we ordered, what came, and what is on the bill, side by side. The goods go to the shelf at once. Only the money waits.
class OrderView extends ConsumerWidget {
  const OrderView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, o = ref.watch(ordersProvider).requireValue.where((o) => o.id == id).firstOrNull;
    if (o == null) return EmdEmpty(w.storeNoOrders, obj: Obj.box);
    String n(int? n) => n == null ? '' : '$n';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(o.from, obj: Obj.box, sub: o.day, value: context.say.rupees(o.sum)),
        Row(
          children: [
            SizedBox(width: 88, child: OrderWay(o)),
            Expanded(child: Words.small(o.says(w), tone: o.clash ? Tone.bad : Tone.muted)),
          ],
        ),
        const Gap(),
        EmdTable<OrderLine>(
          rows: o.lines,
          columns: [
            EmdCol(w.storeThing, (l) => EmdCell(l.name, strong: true), flex: 3),
            EmdCol(w.storeOrdered, (l) => EmdCell('${l.ordered}', end: true), end: true),
            EmdCol(
              w.storeCame,
              (l) => EmdCell(n(l.came), end: true, tone: l.missing > 0 ? Tone.bad : Tone.plain),
              end: true,
            ),
            EmdCol(w.storeBilled, (l) => EmdCell(n(l.billed), end: true), end: true),
            EmdCol(
              w.storePrice,
              (l) =>
                  EmdCell(context.say.rupees(l.asks ?? l.price), end: true, tone: l.dearer > 0 ? Tone.bad : Tone.plain),
              end: true,
            ),
          ],
          row: (l) => EmdRow(
            l.name,
            sub: l.missing > 0
                ? w.storeMissing(l.missing)
                : l.dearer > 0
                ? w.storeDearer(context.say.rupees(l.dearer))
                : l.came == null
                ? null
                : w.storeFits,
            subTone: l.off ? Tone.bad : Tone.muted,
            value: '${l.came ?? l.ordered}',
          ),
        ),
        if (o.stage == OrderStage.here) ...[
          const Gap.slab(),
          if (o.held > 0)
            EmdBig(context.say.rupees(o.held), over: w.storeHeld, center: true)
          else
            EmdStateLine(w.storeFits, icon: EmdIcons.check2, tone: Tone.act),
        ],
      ],
    );
  }
}

class OrderAct extends ConsumerStatefulWidget {
  const OrderAct(this.id, {super.key});
  final String id;

  @override
  ConsumerState<OrderAct> createState() => _OrderActState();
}

class _OrderActState extends ConsumerState<OrderAct> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, o = ref.watch(ordersProvider).requireValue.where((o) => o.id == widget.id).firstOrNull;
    if (o == null) return const SizedBox();
    if (o.asked) return EmdStateLine(w.storeCreditAsked, icon: EmdIcons.check2, tone: Tone.act);
    return switch (o.stage) {
      OrderStage.sent => EmdButton(w.storeIsHere, wide: true, onPressed: () => context.open('skReceive', {'id': o.id})),
      OrderStage.here when o.clash => EmdButton(
        w.storeCredit,
        wide: true,
        onPressed: busy ? null : () => attempt(() => ref.read(ordersProvider.notifier).credit(o.id)),
      ),
      _ => const SizedBox(),
    };
  }
}
