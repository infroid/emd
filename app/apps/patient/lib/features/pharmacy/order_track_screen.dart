import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/order_state.dart';
import 'widgets/leave_order.dart';
import 'widgets/order_view.dart';
import 'widgets/order_words.dart';

/// Where is it, and when is it here?
class OrderTrackScreen extends ConsumerWidget {
  const OrderTrackScreen({super.key, required this.id, required this.fresh});
  final String id;

  /// It was placed just now: Back does not return to the payment.
  final bool fresh;

  /// The medicines in it that are on the person's list.
  List<String> _again(Order order) => [for (final line in order.lines) ?line.medicineId];

  /// For a lawyer to confirm: free until it leaves the pharmacy, and nothing that was handed over comes back.
  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final w = context.words;
    final sure = await context.sure(
      w.pharmacyCancelAsk,
      sub: w.pharmacyCancelSub,
      action: w.pharmacyCancel,
      stay: w.pharmacyCancelKeep,
    );
    if (!sure) return;
    try {
      await ref.read(pharmacyRepository).cancel(id, key: newKey());
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e, refused: (_) => w.pharmacyCancelLate);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, order = ref.watch(orderProvider(id)), known = order.value;
    return PopScope(
      canPop: !fresh,
      onPopInvokedWithResult: (left, _) => left ? null : leaveOrder(context),
      child: EmdPage(
        head: EmdHead(
          known == null ? w.pharmacyOrders : context.orderState(known),
          leading: BackKey(onPressed: fresh ? () => leaveOrder(context) : null),
          trailing: [
            EmdKey(
              EmdIcons.chatDots,
              label: w.pharmacyHelp,
              onPressed: () => context.open('supportChat', {'topic': 'order', 'about': id}),
            ),
          ],
        ),
        foot: known != null && known.canCancel
            ? EmdFoot(children: [EmdButton.quiet(w.pharmacyCancel, red: true, onPressed: () => _cancel(context, ref))])
            : known == null || known.live || _again(known).isEmpty
            ? null
            : EmdFoot(
                children: [
                  EmdButton.secondary(
                    w.pharmacyAgain,
                    onPressed: () => context.open('refillCart', {'add': _again(known).join(',')}),
                  ),
                ],
              ),
        children: [
          AsyncView(
            order,
            onRetry: () => ref.invalidate(orderProvider(id)),
            refused: (code) => code == 'order_not_found'
                ? EmdEmpty(
                    w.pharmacyNotFound,
                    obj: Obj.bag,
                    action: w.pharmacyOrders,
                    onAction: () => context.swap('orders'),
                  )
                : null,
            builder: (_, order) => OrderView(order),
          ),
        ],
      ),
    );
  }
}
