import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../checkout_controller.dart';

/// The one button of the payment page. What it does follows from where the order stands.
class PayFoot extends ConsumerWidget {
  const PayFoot(this.now, {super.key, required this.basket, required this.onPlace});
  final Checkout now;
  final Basket basket;
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, amount = context.say.money(basket.bill.totalPaise);
    final keeper = ref.read(checkoutProvider.notifier);
    return EmdFoot(
      children: [
        switch (now) {
          Unsure(why: Offline()) => EmdButton(w.pharmacyTryAgain(amount), onPressed: keeper.askAgain),
          Unsure() => EmdButton(w.pharmacyCheckAgain, onPressed: keeper.askAgain),
          NotPaid() => EmdButton(w.pharmacyTryAgain(amount), onPressed: keeper.payAgain),
          _ when basket.way == PaymentMethod.cash => EmdButton(w.pharmacyPayCash(amount), onPressed: onPlace),
          _ => EmdButton(w.pharmacyPay(amount), onPressed: onPlace),
        },
      ],
    );
  }
}
