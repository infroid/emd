import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pay_ways.dart';
import '../payment_controller.dart';

/// The press is on its way to the server. Nothing can be pressed here, and the page cannot be left.
class PaySending extends StatelessWidget {
  const PaySending(this.order, this.way, {super.key});
  final VisitOrder order;
  final PaymentMethod way;

  @override
  Widget build(BuildContext context) {
    final w = context.words, there = way == PaymentMethod.atClinic;
    return PopScope(
      canPop: false,
      child: EmdPage(
        head: EmdHead(w.visitsPayment),
        children: [
          EmdMoment(
            there ? w.visitsBooking : w.visitsPaying(context.say.money(order.price.totalPaise)),
            obj: there ? Obj.calendar : way.obj,
            children: [EmdWait(w.visitsOneMoment, center: true)],
          ),
        ],
      ),
    );
  }
}

/// A UPI app or a bank has to answer. The order is asked again and again meanwhile.
class PayWaiting extends ConsumerStatefulWidget {
  const PayWaiting(this.order, {super.key, required this.silent});
  final VisitOrder order;

  /// The last look at the order got no answer.
  final bool silent;

  @override
  ConsumerState<PayWaiting> createState() => _PayWaitingState();
}

class _PayWaitingState extends ConsumerState<PayWaiting> {
  /// After that long the page says that the bank is slow, and what happens then.
  static const _patience = Duration(seconds: 12);
  late final Timer _slowSoon;
  var _slow = false, _stopping = false;

  PayKeeper get _keeper => ref.read(payProvider(widget.order.id).notifier);

  @override
  void initState() {
    super.initState();
    _slowSoon = Timer(_patience, () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _slowSoon.cancel();
    super.dispose();
  }

  Future<void> _stop() async {
    setState(() => _stopping = true);
    try {
      await _keeper.stop();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _stopping = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, order = widget.order, payment = order.payment!;
    return EmdPage(
      head: EmdHead(w.visitsPayment, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton.quiet(w.visitsStopPaying, onPressed: _stopping ? null : _stop)]),
      children: [
        PayWait(
          way: payment.method,
          paise: payment.amountPaise,
          to: order.doctor.name,
          number: order.number,
          silent: widget.silent,
          small: true,
          onCheck: () => ref.invalidate(visitOrderProvider(order.id)),
          onOpen: payment.payUrl == null ? null : () => _keeper.openPayPage(order),
        ),
        if (_slow && !widget.silent) ...[const Gap.slab(), _Slow(order)],
      ],
    );
  }
}

class _Slow extends StatelessWidget {
  const _Slow(this.order);
  final VisitOrder order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, until = order.payment?.expiresAt, rule = order.refundRule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: true, child: Words.small(w.visitsBankSlow, center: true)),
        const Gap(),
        EmdSigns([
          if (until != null) SignItem(w.visitsBankUntil(context.say.time(until)), obj: Obj.clock),
          SignItem(w.visitsMoneyBack(rule.minDays, rule.maxDays), obj: Obj.cash),
        ]),
      ],
    );
  }
}
