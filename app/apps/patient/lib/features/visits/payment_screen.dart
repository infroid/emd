import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'booking_done_screen.dart';
import 'payment_controller.dart';
import 'widgets/pay_foot.dart';
import 'widgets/pay_form.dart';
import 'widgets/pay_waiting.dart';

/// What does it cost, and how do I pay? The time is held meanwhile. [id] is that of the order: whatever is pressed, it stays one order.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  PaymentMethod? _way;
  var _agreed = false, _missed = false;

  PayKeeper get _keeper => ref.read(payProvider(widget.id).notifier);

  /// The bank said yes, also when it did so while another page lay over this one.
  void _doneIfBooked(VisitOrder? order) {
    if (order == null || !order.booked || !(ModalRoute.isCurrentOf(context) ?? true)) return;
    context.swap('bookingDone', {'id': widget.id});
  }

  void _pay(VisitOrder order, PaymentMethod way) {
    if (order.remote && !_agreed) return setState(() => _missed = true);
    _keeper.pay(way, agreed: order.remote ? true : null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = visitOrderProvider(widget.id),
        heard = ref.watch(provider),
        step = ref.watch(payProvider(widget.id));
    ref
      ..listen(provider, (_, now) => _doneIfBooked(now.value))
      ..listen(payProvider(widget.id), (_, now) => _doneIfBooked(now is Answered ? now.order : null));
    final order = step is Answered ? step.order : heard.value;
    if (order == null) return _loading(heard);
    if (order.booked) return BookingDoneScreen(id: widget.id);
    if (step is Sending) return PaySending(order, step.way);
    if (order.asksBank) return PayWaiting(order, silent: heard.hasError);
    if (step case Ready(problem: 'hold_expired')) return _holdOver(order);
    return _form(order, step);
  }

  Widget _form(VisitOrder order, PayStep step) {
    final doctor = ref.watch(doctorProvider(order.doctor.id)).value;
    final way = step is Unsure
        ? step.way
        : order.methods.contains(_way)
        ? _way!
        : order.methods.first;
    return EmdPage(
      head: EmdHead(context.words.visitsPayment, leading: const BackKey()),
      foot: PayFoot(
        order,
        step,
        way: way,
        registration: doctor?.registration?.number,
        agreed: _agreed,
        missed: _missed,
        onAgree: step is Unsure
            ? null
            : (on) => setState(() {
                _agreed = on;
                _missed = false;
              }),
        onPay: () => _pay(order, way),
        onLook: _keeper.lookAgain,
      ),
      children: [
        PayForm(
          order,
          step,
          way: way,
          onWay: step is Unsure ? null : (way) => setState(() => _way = way),
          replyHours: order.startsAt == null ? doctor?.chatHours?.replyWithinHours : null,
        ),
      ],
    );
  }

  Widget _loading(AsyncValue<VisitOrder> heard) => _page(
    AsyncView(
      heard,
      onRetry: () => ref.invalidate(visitOrderProvider(widget.id)),
      refused: (code) => code == 'not_found' ? EmdEmpty(context.words.visitsNoOrder, obj: Obj.receipt) : null,
      builder: (_, _) => const SizedBox.shrink(),
    ),
  );

  Widget _holdOver(VisitOrder order) {
    final w = context.words;
    return _page(
      EmdEmpty(
        w.visitsHoldOver,
        obj: Obj.clock,
        words: w.visitsHoldOverWhy,
        action: w.visitsPickTime,
        onAction: () => context.backTo('booking')
            ? null
            : context.swap('booking', {'id': order.doctor.id, 'kind': order.kind.name}),
      ),
    );
  }

  Widget _page(Widget child) => EmdPage(
    head: EmdHead(context.words.visitsPayment, leading: const BackKey()),
    children: [child],
  );
}
