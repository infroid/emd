import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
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

  /// Asks for another way to pay.
  final VoidCallback onWay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, share = basket.offer.prescriptionShare, note = _note(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null) ...[note, const Gap.slab()],
        PayAmount(basket),
        if (now case NotPaid(:final order)) Words.small(w.payNumber(order.number), center: true),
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

  /// Only what is certain. Whether anything was charged is said by the server or not at all.
  Widget? _note(BuildContext context) {
    final w = context.words, frame = FrameWords.of(context);
    return switch (now) {
      Choosing(:final refused?) => _bad(w.pharmacyNotOrdered, w.pharmacyRefused(refused)),
      NotPaid(:final refused?) => _bad(w.payNotDone, w.pharmacyRefused(refused)),
      NotPaid(:final order) => PayFailed(why: order.payment.failure, onOther: onWay),
      Unsure(why: Offline()) => _bad(frame.offlineTitle, w.pharmacyOfflineWhy, icon: EmdIcons.cloudSlash),
      Unsure() => _bad(w.pharmacyNoAnswer, w.pharmacyNoAnswerWhy, tone: Tone.warn),
      _ => null,
    };
  }

  Widget _bad(String title, String words, {Tone tone = Tone.bad, EmdIcon? icon}) =>
      EmdNote(words, title: title, tone: tone, icon: icon, alert: true);
}
