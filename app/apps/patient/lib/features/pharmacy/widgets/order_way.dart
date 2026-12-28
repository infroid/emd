import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/order_state.dart';
import 'order_words.dart';

/// From the shop to the door. When it is collected: from the person to the shop where it waits.
class OrderWay extends ConsumerWidget {
  const OrderWay(this.order, {super.key});
  final Order order;

  double get _at => switch (order.status) {
    OrderStatus.packing => .2,
    OrderStatus.outForDelivery => .55,
    OrderStatus.delivered || OrderStatus.collected => 1,
    _ => .04,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = WayEnd(order.pharmacy.name, pic: Obj.shop), address = order.address;
    final label = '${context.orderState(order)}. ${context.orderWhen(order)}';
    if (order.pickup) {
      final me = ref.watch(personProvider).value?.name ?? '';
      final you = WayEnd(context.words.pharmacyYou, pic: pictureOf(me), initials: initialsOf(me));
      return EmdWay(from: you, to: shop, ride: Obj.bag, at: .96, label: label);
    }
    return EmdWay(
      from: shop,
      to: address == null
          ? WayEnd(context.words.pharmacyPlace(DeliveryAddressKind.home.name), pic: Obj.home)
          : WayEnd(context.placeOf(address), pic: address.obj),
      ride: order.obj,
      at: _at,
      label: label,
    );
  }
}

/// What the order is at now. Null when nothing goes on any more.
OrderStepKind? _nowAt(Order order) => switch (order.status) {
  OrderStatus.awaitingPayment => OrderStepKind.placed,
  OrderStatus.checkingPrescription => OrderStepKind.prescriptionChecked,
  OrderStatus.packing => OrderStepKind.packed,
  OrderStatus.outForDelivery => OrderStepKind.outForDelivery,
  OrderStatus.readyToCollect => OrderStepKind.readyToCollect,
  _ => null,
};

/// The stations of the order. Only times that have come stand under them, the others are in [OrderSteps].
class OrderPath extends StatelessWidget {
  const OrderPath(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = _nowAt(order);
    return EmdPath([
      for (final s in order.steps)
        Station(
          s.kind == now ? w.pharmacyStationNow(s.kind.name) : w.pharmacyStation(s.kind.name),
          icon: _icon(s.kind),
          state: s.kind == now ? StationState.now : (s.at == null ? StationState.todo : StationState.done),
          time: s.at == null ? null : splitTime(context.say.time(s.at!)).$1,
        ),
    ], label: w.pharmacySayPath);
  }

  EmdIcon _icon(OrderStepKind kind) => switch (kind) {
    OrderStepKind.placed => EmdIcons.bag,
    OrderStepKind.prescriptionChecked => EmdIcons.fileMedical,
    OrderStepKind.packed => EmdIcons.boxSeam,
    OrderStepKind.outForDelivery => EmdIcons.scooter,
    OrderStepKind.delivered => EmdIcons.house,
    OrderStepKind.readyToCollect => EmdIcons.shop,
    OrderStepKind.collected => EmdIcons.bagCheck,
  };
}

/// The same with words and full times.
class OrderSteps extends StatelessWidget {
  const OrderSteps(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, now = _nowAt(order);
    return EmdTimeline([
      for (final s in order.steps)
        Stop(
          s.kind == now ? w.pharmacyStationNow(s.kind.name) : w.pharmacyStation(s.kind.name),
          state: s.kind == now ? StopState.now : (s.at == null ? StopState.todo : StopState.done),
          sub: s.at != null
              ? say.dayTime(s.at!)
              : s.expectedAt != null
              ? w.pharmacyAbout(context.timeOf(s.expectedAt!))
              : null,
        ),
    ]);
  }
}
