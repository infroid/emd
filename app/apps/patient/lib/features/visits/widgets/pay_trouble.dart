import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../payment_controller.dart';

/// What went wrong with the last try, above the form. "Nothing was charged" stands here only when the server said so.
class PayTrouble extends StatelessWidget {
  const PayTrouble(this.order, this.step, {super.key});
  final VisitOrder order;
  final PayStep step;

  /// Is there something to say?
  static bool shows(VisitOrder order, PayStep step) =>
      step is Unsure || (step is Ready && step.problem != null) || order.payment != null;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return switch (step) {
      Unsure(why: Offline()) => EmdStateLine.offline(w.visitsKept),
      Unsure() => EmdNote(w.payNoAnswerWhy, title: w.payNoAnswer, tone: Tone.warn, alert: true),
      Ready(problem: 'none_arrived') when order.payment == null => EmdNote(
        w.visitsNotCharged,
        title: w.visitsNoneArrived,
        alert: true,
        icon: EmdIcons.infoCircle,
      ),
      _ when order.payment != null => _NotPaid(order),
      _ => EmdNote(w.visitsWhyNot(''), title: w.payNotDone, tone: Tone.bad, alert: true),
    };
  }
}

/// The server says that the last payment failed or was cancelled.
class _NotPaid extends StatelessWidget {
  const _NotPaid(this.order);
  final VisitOrder order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, stopped = order.payment!.state == PaymentState.cancelled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdNote(
          context.chargeOf(order),
          title: stopped ? w.visitsStopped : w.payNotDone,
          tone: stopped && order.chargedPaise == 0 ? Tone.muted : Tone.bad,
          icon: stopped ? EmdIcons.xCircle : null,
          alert: true,
        ),
        const Gap(),
        EmdButtons([
          _WasCharged(order.id),
          EmdButton.secondary(
            w.visitsGetHelp,
            small: true,
            onPressed: () => context.open('supportChat', {'topic': 'payment', 'about': order.id}),
          ),
        ]),
      ],
    );
  }
}

/// Asks the server again, and says what the bank took.
class _WasCharged extends ConsumerStatefulWidget {
  const _WasCharged(this.orderId);
  final String orderId;

  @override
  ConsumerState<_WasCharged> createState() => _WasChargedState();
}

class _WasChargedState extends ConsumerState<_WasCharged> {
  var _busy = false;

  Future<void> _ask() async {
    setState(() => _busy = true);
    try {
      final order = await ref.read(payProvider(widget.orderId).notifier).look();
      if (mounted) {
        context.toast(
          order.chargedPaise == 0 ? context.words.visitsNoCharge : context.chargeOf(order),
          kind: ToastKind.news,
          icon: EmdIcons.receipt,
        );
      }
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) =>
      EmdButton.secondary(context.words.visitsWasI, small: true, onPressed: _busy ? null : _ask);
}

extension on BuildContext {
  /// What was taken for an order without a visit, and when it is back.
  String chargeOf(VisitOrder order) {
    final amount = say.money(order.chargedPaise), due = order.payment?.refundDueOn;
    if (order.chargedPaise == 0) return words.visitsNotCharged;
    return due == null ? words.visitsWasChargedOpen(amount) : words.visitsWasCharged(amount, say.date(due));
  }
}
