import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where an order stands.
extension OrderState on Order {
  bool get arrived => status == OrderStatus.delivered || status == OrderStatus.collected;
  bool get live => !arrived && status != OrderStatus.cancelled;

  /// It has not left the pharmacy yet.
  bool get canCancel => status == OrderStatus.checkingPrescription || status == OrderStatus.packing;
  bool get pickup => handover == Handover.pickup;
}

/// The medicines somebody is bringing already, by their ids, so that no page asks for them again.
Set<String> comingIn(Iterable<Order> orders) => {
  for (final o in orders.where((o) => o.live))
    for (final line in o.lines) ?line.medicineId,
};

/// The same for a page that does not wait for the orders. Empty as long as they are not known.
final comingProvider = Provider.autoDispose<Set<String>>(
  (ref) => comingIn(ref.watch(ordersProvider).value?.items ?? const []),
);
