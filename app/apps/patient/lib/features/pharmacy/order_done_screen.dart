import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'order_track_screen.dart';
import 'pharmacy_controller.dart';
import 'widgets/leave_order.dart';
import 'widgets/order_way.dart';
import 'widgets/order_words.dart';

/// Did it work? Yes, and this is what happens next.
class OrderDoneScreen extends ConsumerWidget {
  const OrderDoneScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, order = ref.watch(orderProvider(id)), placed = order.value;
    // an old link to an order that was never paid or was cancelled must not say that it is placed
    if (placed != null && (placed.status == OrderStatus.awaitingPayment || placed.status == OrderStatus.cancelled)) {
      return OrderTrackScreen(id: id, fresh: true);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (left, _) => left ? null : leaveOrder(context),
      child: EmdPage(
        head: const EmdHead(''),
        foot: EmdFoot(
          children: [
            EmdButton(w.pharmacyTrack, onPressed: () => context.swap('orderTrack', {'id': id, 'fresh': 'true'})),
            EmdButton.quiet(w.pharmacyGoHome, onPressed: () => context.start('home')),
          ],
        ),
        children: [
          AsyncView(
            order,
            onRetry: () => ref.invalidate(orderProvider(id)),
            refused: (code) => code == 'order_not_found' ? EmdEmpty(w.pharmacyNotFound, obj: Obj.bag) : null,
            builder: (_, order) => _Placed(order),
          ),
        ],
      ),
    );
  }
}

class _Placed extends StatelessWidget {
  const _Placed(this.order);
  final Order order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, n = order.lines.length, due = order.payment.state != PaymentState.paid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(
          w.pharmacyPlaced,
          obj: Obj.bag,
          words: _now(context),
          children: [Words(_next(context), tone: Tone.muted, center: true)],
        ),
        const Gap.slab(),
        OrderPath(order),
        const Gap.slab(),
        EmdFacts([
          (context.say.money(order.bill.totalPaise), due ? w.pharmacyDueAtDoor : w.pharmacyPaid),
          ('$n', w.pharmacyCountMedicines(n)),
        ]),
        const Gap(),
        Words.small(w.pharmacyOrderNumber(order.number), center: true),
      ],
    );
  }

  String _now(BuildContext context) => switch (order.status) {
    OrderStatus.checkingPrescription => context.words.pharmacyIsChecking(order.pharmacy.name),
    OrderStatus.packing => context.words.pharmacyIsPacking(order.pharmacy.name),
    _ => context.orderWhen(order),
  };

  String _next(BuildContext context) {
    final w = context.words, address = order.address, when = context.orderWhen(order);
    if (order.pickup) return w.pharmacyWeTell;
    return address == null ? when : w.pharmacyComesTo(when, context.placeOf(address));
  }
}
