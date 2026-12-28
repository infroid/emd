import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/money_now.dart';
import '../../../shared/pay_ways.dart';
import '../checkout_controller.dart';
import 'pay_facts.dart';

/// The frame of the payment page.
class PayPage extends StatelessWidget {
  const PayPage({super.key, required this.children, this.foot});
  final List<Widget> children;
  final Widget? foot;

  @override
  Widget build(BuildContext context) => EmdPage(
    head: EmdHead(context.words.pharmacyPayment, leading: const BackKey()),
    foot: foot,
    children: [
      EmdSteps(at: 3, of: 3, label: context.words.pharmacyStep(3)),
      ...children,
    ],
  );
}

/// What went wrong before, the amount, the choices, and who gets to see what.
class PayView extends ConsumerWidget {
  const PayView(this.now, {super.key, required this.basket, required this.rows, required this.onWay});
  final Checkout now;
  final Basket basket;
  final Widget rows;

  /// Another way to pay, when the last one failed.
  final ValueChanged<PaymentMethod> onWay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, share = basket.offer.prescriptionShare, note = _refused(context), money = _money(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null) ...[note, const Gap.slab()],
        money ?? PayAmount(basket),
        if (now is NotPaid) ...[
          const Gap.slab(),
          PayWayKeys(
            [
              for (final way in basket.ways)
                if (way != PaymentMethod.cash) way,
            ],
            chosen: basket.way,
            onChanged: onWay,
          ),
        ],
        if (now case NotPaid(:final order)) ...[const Gap(), Words.small(w.payNumber(order.number), center: true)],
        const Gap.slab(),
        rows,
        const Gap(),
        if (share != null)
          EmdNote(w.pharmacySees(share.recipient, context.say.date(share.until)), icon: EmdIcons.fileEarmarkLock),
        BillMore(basket),
        SellerMore(basket.offer.pharmacy),
      ],
    );
  }

  /// The server said no to the order itself.
  Widget? _refused(BuildContext context) {
    final w = context.words;
    final (title, code) = switch (now) {
      Choosing(:final refused?) => (w.pharmacyNotOrdered, refused),
      NotPaid(:final refused?) => (w.payNotDone, refused),
      _ => (null, null),
    };
    return title == null ? null : EmdNote(w.pharmacyRefused(code!), title: title, tone: Tone.bad, alert: true);
  }

  /// After a try that did not work: where the money is. Only what is certain, so not when the server gave no reason.
  Widget? _money(BuildContext context) {
    final w = context.words;
    final (at, why, about) = switch (now) {
      NotPaid(refused: null, :final order) when order.payment.failure != null => (
        MoneyAt.you,
        order.payment.failure == OrderPaymentFailure.timedOut ? w.payTimedOut : w.payDeclined,
        order.id,
      ),
      Unsure(why: Offline()) => (MoneyAt.notSent, w.pharmacyOfflineWhy, ''),
      Unsure() => (MoneyAt.unknown, w.pharmacyNoAnswerWhy, ''),
      _ => (null, null, ''),
    };
    if (at == null) return null;
    return MoneyNow(
      at,
      title: at == MoneyAt.unknown ? w.pharmacyNoAnswer : null,
      to: basket.offer.pharmacy.name,
      paise: basket.bill.totalPaise,
      way: basket.way,
      about: about,
      why: [why!],
    );
  }
}
