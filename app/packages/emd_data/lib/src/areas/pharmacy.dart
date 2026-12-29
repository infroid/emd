import 'package:dio/dio.dart' show DioMediaType, MultipartFile;
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';
import 'inbox.dart';

/// The next pack of each medicine that is taken now. Which ones run low is known on the phone: see `local/doses.dart`.
final refillsProvider = FutureProvider.autoDispose<List<RefillLine>>(
  (ref) => ask(() => ref.watch(apiProvider).pharmacy.listRefills()),
);

/// Medicines to buy, by a part of the name.
final productsProvider = AsyncNotifierProvider.autoDispose.family<ProductsNotifier, Paged<Product>, String>(
  ProductsNotifier.new,
);

class ProductsNotifier extends PagedNotifier<Product> {
  ProductsNotifier(this.query);
  final String query;

  @override
  Future<Paged<Product>> load(String? cursor) async {
    final page = await ask(() => ref.read(apiProvider).pharmacy.searchProducts(q: query, cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// Pharmacies nearby. Null counts the distance from the home address. A place only when the person allowed it.
final pharmaciesProvider = FutureProvider.autoDispose.family<List<Pharmacy>, ({double latitude, double longitude})?>(
  (ref, place) =>
      ask(() => ref.watch(apiProvider).pharmacy.listPharmacies(latitude: place?.latitude, longitude: place?.longitude)),
);

final deliveryAddressesProvider = FutureProvider.autoDispose<List<DeliveryAddress>>(
  (ref) => ask(() => ref.watch(apiProvider).pharmacy.listDeliveryAddresses()),
);

/// The live ones first. One that is not paid yet is not in here.
final ordersProvider = AsyncNotifierProvider.autoDispose<OrdersNotifier, Paged<Order>>(OrdersNotifier.new);

class OrdersNotifier extends KeptPages<Order> {
  @override
  Future<Paged<Order>> load(String? cursor) async {
    final page = await ask(() => ref.read(keptApiProvider).pharmacy.listOrders(cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

/// One order. It is asked again while it moves on: often while a payment waits, seldom while it is on its way.
final orderProvider = AsyncNotifierProvider.autoDispose.family<OrderNotifier, Order, String>(OrderNotifier.new);

class OrderNotifier extends AsyncNotifier<Order> {
  OrderNotifier(this.id);
  final String id;

  @override
  Future<Order> build() async {
    final before = state.value?.status;
    final order = await ask(() => ref.watch(apiProvider).pharmacy.getOrder(orderId: id));
    if (!ref.mounted) return order;
    if (before != null && before != order.status) {
      ref
        ..invalidate(ordersProvider)
        ..invalidate(activityProvider);
    }
    switch (order.status) {
      case OrderStatus.delivered || OrderStatus.collected || OrderStatus.cancelled:
        break;
      case OrderStatus.awaitingPayment when order.payment.state == PaymentState.waiting:
        ref.again(const Duration(seconds: 2));
      default:
        ref.again(const Duration(seconds: 30));
    }
    return order;
  }
}

/// Refused with `invoice_not_ready` until it is packed.
final orderInvoiceProvider = FutureProvider.autoDispose.family<FileRef, String>(
  (ref, orderId) => ask(() => ref.watch(apiProvider).pharmacy.getOrderInvoice(orderId: orderId)),
);

final pharmacyRepository = Provider(PharmacyRepository.new);

/// From a list of medicines to an order that is paid.
class PharmacyRepository {
  PharmacyRepository(this._ref);
  final Ref _ref;
  PharmacyClient get _api => _ref.read(apiProvider).pharmacy;

  /// Orders nothing. To order again, ask with the lines of the old order.
  Future<RefillQuote> quote(List<QuoteItem> items) => ask(() => _api.quoteRefill(body: QuoteRequest(items: items)));

  /// For the lines whose prescription is missing. The order names it in `prescriptionIds`.
  Future<OrderPrescription> uploadPrescription(List<int> bytes, {required String name, required String mime}) => ask(
    () => _api.uploadOrderPrescription(
      file: MultipartFile.fromBytes(bytes, filename: name, contentType: DioMediaType.parse(mime)),
    ),
  );

  /// With UPI or a card it is only placed once it is paid: open the `payUrl` and watch [orderProvider].
  Future<Order> place(PlaceOrderRequest order, {required String key}) async {
    final placed = await ask(() => _api.placeOrder(body: order, idempotencyKey: key));
    _ref
      ..invalidate(ordersProvider)
      ..invalidate(deliveryAddressesProvider)
      ..invalidate(activityProvider);
    return placed;
  }

  /// Refused with `too_late` once it is on its way or ready at the counter.
  Future<Order> cancel(String orderId, {required String key}) async {
    try {
      return await ask(() => _api.cancelOrder(orderId: orderId, idempotencyKey: key));
    } finally {
      _ref
        ..invalidate(orderProvider(orderId))
        ..invalidate(ordersProvider)
        ..invalidate(refillsProvider);
    }
  }

  /// Tries again after a payment failed. It stays one order and one charge.
  Future<Order> pay(String orderId, PaymentMethod method, {required String key}) async {
    try {
      return await ask(
        () => _api.payOrder(
          orderId: orderId,
          body: PayOrderRequest(method: method),
          idempotencyKey: key,
        ),
      );
    } finally {
      // Also after a "no" or a lost answer: then the order is not what the screen still shows.
      _ref
        ..invalidate(orderProvider(orderId))
        ..invalidate(ordersProvider)
        ..invalidate(activityProvider);
    }
  }
}
