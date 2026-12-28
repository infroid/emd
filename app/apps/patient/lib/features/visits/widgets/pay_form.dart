import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/pay_ways.dart';
import '../payment_controller.dart';
import 'fees_sheet.dart';
import 'pay_trouble.dart';

/// Who, when, how much, and how it is paid.
class PayForm extends StatelessWidget {
  const PayForm(this.order, this.step, {super.key, required this.way, required this.onWay, this.replyHours});
  final VisitOrder order;
  final PayStep step;
  final PaymentMethod way;

  /// Null: the last try has no answer yet, so nothing can be changed.
  final ValueChanged<PaymentMethod>? onWay;

  /// How long a written answer takes, for a chat. What the doctor aims for.
  final int? replyHours;

  @override
  Widget build(BuildContext context) {
    final w = context.words, who = order.doctor.name, off = order.price.insurancePaise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (PayTrouble.shows(order, step))
          PayTrouble(order, step)
        else ...[
          if (step case Ready(:final problem?)) ...[
            EmdNote(w.visitsWhyNot(problem), title: w.payNotDone, tone: Tone.bad, alert: true),
            const Gap(),
          ],
          Center(child: EmdAvatar(initialsOf(who), pic: pictureOf(who), size: 88)),
          const Gap.s(),
          Words.title(who, center: true),
          for (final line in _when(context)) Words(line, tone: Tone.muted, center: true),
          const Gap.s(),
          EmdBig(context.say.money(order.price.totalPaise), center: true),
        ],
        const Gap(),
        PayWayKeys(order.methods, chosen: way, onChanged: onWay),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.visitsFees,
              obj: Obj.receipt,
              sub: off > 0 ? w.visitsInsuranceOff('−${context.say.money(off)}') : null,
              onPressed: () => context.sheet<void>((_) => FeesSheet(order)),
            ),
          ],
        ),
      ],
    );
  }

  List<String> _when(BuildContext context) {
    final w = context.words, at = order.startsAt;
    if (at == null) return [w.visitsNoFixedTime, if (replyHours != null) w.visitsAimsToReply(replyHours!)];
    return [if (!order.remote) order.doctor.hospital, context.say.dayTime(at)];
  }
}
