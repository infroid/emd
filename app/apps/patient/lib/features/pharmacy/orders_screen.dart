import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import '../../shared/order_state.dart';
import 'widgets/order_way.dart';
import 'widgets/order_words.dart';

/// What have I ordered? The ones on their way come first, each with its picture.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, orders = ref.watch(ordersProvider);
    return EmdPage(
      head: EmdHead(w.pharmacyOrders, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton.secondary(w.pharmacyOrderMore, onPressed: () => context.open('refillCart'))]),
      children: [
        AsyncView(
          orders,
          onRetry: () => ref.invalidate(ordersProvider),
          builder: (_, page) => page.items.isEmpty
              ? EmdEmpty(w.pharmacyNoOrders, obj: Obj.bag, words: w.pharmacyNoOrdersWhy)
              : _Orders(page.items),
        ),
        if (orders.value?.next != null) Older(ref.read(ordersProvider.notifier).more),
      ],
    );
  }
}

class _Orders extends StatelessWidget {
  const _Orders(this.all);
  final List<Order> all;

  @override
  Widget build(BuildContext context) {
    final live = all.where((o) => o.live).toList(), past = all.where((o) => !o.live).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in live) ...[_live(context, o), const Gap()],
        if (past.isNotEmpty) ...[
          EmdSection(context.words.pharmacyEarlier, first: live.isEmpty),
          EmdSlab(children: [for (final o in past) _past(context, o)]),
        ],
      ],
    );
  }

  void _open(BuildContext context, Order o) => context.open('orderTrack', {'id': o.id});

  Widget _live(BuildContext context, Order o) {
    final names = context.namesIn(o), when = context.orderWhen(o), total = context.say.money(o.bill.totalPaise);
    return EmdSlab(
      onPressed: () => _open(context, o),
      label: '$names, ${context.orderState(o)}. $when. $total',
      children: [
        OrderWay(o),
        EmdRow(names, sub: when, value: total),
      ],
    );
  }

  Widget _past(BuildContext context, Order o) {
    final cancelled = o.status == OrderStatus.cancelled;
    return EmdRow(
      context.namesIn(o),
      obj: cancelled ? Obj.bag : Obj.tick,
      sub: context.orderWhen(o),
      subTone: cancelled ? Tone.warn : Tone.muted,
      value: context.say.money(o.bill.totalPaise),
      onPressed: () => _open(context, o),
    );
  }
}
