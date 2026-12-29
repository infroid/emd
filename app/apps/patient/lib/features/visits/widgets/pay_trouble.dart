import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/money_now.dart';
import '../payment_controller.dart';

/// After a try that did not work, in the place of the doctor and the price: where the money is, and until when the time is kept.
class PayTrouble extends ConsumerWidget {
  const PayTrouble(this.order, this.step, {super.key});
  final VisitOrder order;
  final PayStep step;

  /// Is there something to say?
  static bool shows(VisitOrder order, PayStep step) => _where(order, step) != null;

  static MoneyAt? _where(VisitOrder order, PayStep step) => switch (step) {
    Unsure(why: Offline()) => MoneyAt.notSent,
    Unsure() => MoneyAt.unknown,
    Ready(problem: 'none_arrived') when order.payment == null => MoneyAt.you,
    _ when order.payment != null => order.chargedPaise > 0 ? MoneyAt.goingBack : MoneyAt.you,
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, say = context.say, at = _where(order, step)!, starts = order.startsAt;
    final kept = order.heldUntil.isAfter(ref.watch(clockProvider).now())
        ? w.visitsKeptUntil(say.time(order.heldUntil))
        : null;
    final due = order.payment?.refundDueOn, stopped = order.payment?.state == PaymentState.cancelled;
    return MoneyNow(
      at,
      to: order.doctor.name,
      toSub: starts == null ? null : say.dayTime(starts),
      paise: at == MoneyAt.goingBack ? order.chargedPaise : order.price.totalPaise,
      way: order.payment?.method ?? order.methods.first,
      about: order.id,
      why: [
        ...switch (at) {
          MoneyAt.unknown => [w.moneyCheckFirst],
          MoneyAt.goingBack => [due == null ? w.visitsNothingBooked : w.visitsBackBy(say.date(due))],
          MoneyAt.you when order.payment == null => [w.visitsNoneArrived],
          MoneyAt.you => [stopped ? w.visitsStopped : w.visitsNotDone],
          MoneyAt.notSent => const <String>[],
        },
        if (kept != null && at != MoneyAt.unknown) kept,
      ],
      onAsk: () async => ref.read(payProvider(order.id).notifier).look(),
    );
  }
}
