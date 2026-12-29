import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../payment_controller.dart';

/// What the price is made of, and what comes back when.
class FeesSheet extends StatelessWidget {
  const FeesSheet(this.order, {super.key});
  final VisitOrder order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, price = order.price, rule = order.refundRule, hours = order.freeHours;
    return EmdSheet(
      title: w.visitsFees,
      foot: [EmdButton.secondary(FrameWords.of(context).close, onPressed: context.closeSheet<void>)],
      children: [
        EmdFactLines(total: true, [
          FactLine(w.visitsFeeDoctor, context.say.money(price.doctorFeePaise)),
          FactLine(w.visitsFeePlatform, context.say.money(price.platformFeePaise)),
          if (price.insurancePaise > 0) FactLine(w.visitsFeeInsurance, '−${context.say.money(price.insurancePaise)}'),
          FactLine(w.visitsFeeTotal, context.say.money(price.totalPaise)),
        ]),
        const Gap(),
        // for a lawyer to confirm: the promises about money that comes back
        EmdSigns([
          SignItem(hours == null ? w.visitsFreeUntilAnswer : w.visitsFreeUntil(hours), obj: Obj.clock),
          SignItem(w.visitsRefundDays(rule.minDays, rule.maxDays), obj: Obj.cash),
          SignItem(w.visitsRefundMissed, obj: Obj.shield),
        ]),
        const Gap(),
        Words.small(w.visitsOrder(order.number), center: true),
        Words.small(w.visitsInvoiceAfter, center: true),
      ],
    );
  }
}
