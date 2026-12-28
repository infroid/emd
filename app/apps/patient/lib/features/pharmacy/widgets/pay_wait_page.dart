import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pay_ways.dart';
import '../checkout_controller.dart';

/// Nothing can be pressed twice here. While the order is on its way to the server the page can not be left, and while a UPI app or a
/// bank answers the server is asked again and again.
class PayWaitPage extends StatelessWidget {
  const PayWaitPage(this.now, {super.key});
  final Checkout now;

  @override
  Widget build(BuildContext context) => switch (now) {
    Paying(:final basket, :final order) => _Paying(basket!, order),
    Sending(:final basket, :final again) => PopScope(canPop: false, child: _Sending(basket, again: again)),
    _ => const PopScope(canPop: false, child: _Sending(null)),
  };
}

class _Sending extends StatelessWidget {
  const _Sending(this.basket, {this.again = false});
  final Basket? basket;
  final bool again;

  @override
  Widget build(BuildContext context) {
    final w = context.words, order = basket;
    return EmdPage(
      head: EmdHead(w.pharmacyPayment),
      children: [
        EmdMoment(
          again ? w.payWaiting : w.pharmacyPlacing,
          obj: Obj.bag,
          words: order == null ? null : w.payStay(context.say.money(order.bill.totalPaise), order.offer.pharmacy.name),
          children: [EmdWait(w.pharmacyOneMoment, center: true)],
        ),
      ],
    );
  }
}

class _Paying extends ConsumerWidget {
  const _Paying(this.basket, this.order);
  final Basket basket;
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keeper = ref.read(checkoutProvider.notifier), live = orderProvider(order.id), heard = ref.watch(live);
    ref.listen(live, (_, now) {
      if (now.hasValue && !now.isLoading && !now.hasError) keeper.heard(now.requireValue);
    });
    final latest = heard.value ?? order, page = latest.payment.payUrl;
    return EmdPage(
      head: EmdHead(context.words.pharmacyPayment, leading: const BackKey()),
      children: [
        PayWait(
          way: latest.payment.method,
          paise: latest.bill.totalPaise,
          to: latest.pharmacy.name,
          number: latest.number,
          silent: heard.hasError,
          onCheck: () => ref.invalidate(live),
          onOpen: page == null ? null : () => keeper.openPayPage(latest),
        ),
      ],
    );
  }
}
