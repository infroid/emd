import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/order_state.dart';
import 'invoice_button.dart';
import 'items_sheet.dart';
import 'order_way.dart';
import 'order_words.dart';

/// The whole order: how far it is, who brings it, the code, and what is in it.
class OrderView extends ConsumerWidget {
  const OrderView(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, rider = order.rider, code = order.handoverCode, share = order.prescriptionShare;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderWay(order),
        const Gap.slab(),
        if (order.status == OrderStatus.cancelled || order.status == OrderStatus.awaitingPayment)
          _stopped(context)
        else ...[
          OrderTime(order),
          const Gap.slab(),
          OrderPath(order),
        ],
        const Gap.slab(),
        EmdSlab(
          children: [
            if (rider != null && !order.arrived) _rider(context, ref, rider),
            if (code != null)
              EmdRow(
                w.pharmacyCode,
                lead: const EmdAvatar('', pic: Obj.key),
                sub: order.pickup ? w.pharmacyCodeCounter : w.pharmacyCodeDoor,
                // read digit by digit, as it is said at the door
                end: Semantics(label: code.split('').join(' '), excludeSemantics: true, child: Words.title(code)),
              ),
            EmdRow(
              w.pharmacyMedicines(order.lines.length),
              lead: const EmdAvatar('', pic: Obj.bag),
              value: context.say.money(order.bill.totalPaise),
              onPressed: () => _items(context),
            ),
          ],
        ),
        if (order.status != OrderStatus.cancelled) EmdMore(w.pharmacyEveryStep, children: [OrderSteps(order)]),
        if (share != null && share.until.since(context.say.now.indiaDay) >= 0)
          EmdNote(w.pharmacySees(share.recipient, context.say.date(share.until)), icon: EmdIcons.fileEarmarkLock),
        const Gap(),
        Words.small(w.pharmacyOrderNumber(order.number), center: true),
      ],
    );
  }

  /// Why it does not move, and what happened to the money as far as the server says it.
  Widget _stopped(BuildContext context) {
    final w = context.words, why = order.cancelReason;
    if (order.status == OrderStatus.awaitingPayment) {
      return EmdNote(w.pharmacyNotPaid, title: context.orderState(order), tone: Tone.warn);
    }
    final back = order.payment.state == PaymentState.refunded;
    return EmdNote(
      [
        w.pharmacyCancelReason(why?.name ?? ''),
        if (back) w.pharmacySentBack(context.say.money(order.bill.totalPaise)),
      ].join(' '),
      title: context.orderState(order),
      tone: Tone.bad,
    );
  }

  Widget _rider(BuildContext context, WidgetRef ref, DeliveryRider rider) {
    final w = context.words, phone = rider.phone;
    return EmdRow(
      rider.name,
      lead: EmdAvatar(initialsOf(rider.name), pic: pictureOf(rider.name)),
      sub: [w.pharmacyVehicle(rider.vehicle.name), ?rider.plate].join(', '),
      end: phone == null
          ? null
          : EmdKey(
              EmdIcons.telephone,
              label: w.pharmacyCall(rider.name),
              onPressed: () => ref.read(phoneToolsProvider).call(phone),
            ),
    );
  }

  void _items(BuildContext context) => context.sheet<void>(
    (_) => ItemsSheet(
      [for (final l in order.lines) (l.product, l.pricePaise)],
      title: '${context.words.pharmacyMedicines(order.lines.length)}, ${context.say.money(order.bill.totalPaise)}',
      foot: [
        if (order.status != OrderStatus.awaitingPayment && order.status != OrderStatus.cancelled)
          InvoiceButton(order.id),
      ],
    ),
  );
}

/// The one number of the page: when it is here, or when it came.
class OrderTime extends StatelessWidget {
  const OrderTime(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, came = order.arrived ? order.steps.last.at : null;
    final at = came ?? order.expectedAt,
        planned = order.slot?.from != null && order.status != OrderStatus.outForDelivery;
    if (at == null || (came == null && planned)) {
      return Column(
        children: [
          Words.title(context.orderWhen(order), center: true),
          if (order.live && order.status != OrderStatus.readyToCollect) Words.small(w.pharmacyEstimate, center: true),
        ],
      );
    }
    final (time, half) = splitTime(say.time(at));
    final late = came == null && at.isBefore(say.now);
    final over = late ? w.pharmacyLater : (came == null ? w.pharmacyEstimatedTime : say.day(came));
    return EmdBig(time, unit: half, over: over, tone: late ? Tone.warn : Tone.muted, center: true);
  }
}
