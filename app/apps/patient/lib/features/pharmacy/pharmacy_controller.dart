import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension OrderState on Order {
  bool get arrived => status == OrderStatus.delivered || status == OrderStatus.collected;
  bool get live => !arrived && status != OrderStatus.cancelled;
  bool get pickup => handover == Handover.pickup;
}

/// A medicine in use, and how much of it is left at home.
class OnShelf {
  const OnShelf(this.medicine, this.stock, {required this.onWay});
  final Medicine medicine;
  final Stock stock;

  /// Ordered, and not here yet.
  final bool onWay;

  bool get toOrder => stock.low && !onWay;

  /// 1 when its own alert is reached. The smallest one runs out first.
  double get soon => stock.left / (stock.alertAt > 0 ? stock.alertAt : 1);

  /// What is left of a full pack. Null when nobody knows how much that is.
  double? get share => medicine.pack == null ? null : stock.left / medicine.pack!.amount;

  /// Only where one piece is one dose at fixed times. For drops, liquids, inhalers and pens the app says what is left and never works
  /// out how long it lasts. For a clinician to confirm.
  int? get days {
    final dose = medicine.amountPerDose, plan = medicine.schedule, minutes = plan?.intervalMinutes;
    final piece = const {MedicineUnit.tablet, MedicineUnit.capsule, MedicineUnit.patch}.contains(medicine.pack?.unit);
    if (!piece || dose?.amount != 1 || dose?.unit != medicine.pack!.unit) return null;
    final perDay = plan?.times?.length ?? (minutes == null ? 0 : Duration.minutesPerDay / minutes);
    return perDay < 1 ? null : stock.left ~/ perDay;
  }
}

/// The medicines in use, the one that runs out first in front, and the order that is on its way.
class Shelf {
  const Shelf(this.medicines, this.live);
  final List<OnShelf> medicines;
  final Order? live;
  int get toOrder => medicines.where((m) => m.toOrder).length;
}

/// Medicines that somebody is bringing.
Set<String> _coming(Iterable<Order> orders) => {
  for (final o in orders.where((o) => o.live))
    for (final line in o.lines) ?line.medicineId,
};

/// The count of what is left is only on the phone, the orders are only on the server. Both are needed: without the orders the page could
/// ask for something that is already coming.
final shelfProvider = FutureProvider.autoDispose<Shelf>((ref) async {
  final asked = ref.watch(ordersProvider.future), stocks = ref.watch(stockProvider);
  final medicines = await ref.watch(medicinesProvider.future);
  final orders = (await asked).items, coming = _coming(orders);
  final active = [
    for (final m in medicines)
      if (m.status == MedicineStatus.active) OnShelf(m, stocks[m.id] ?? unknownStock, onWay: coming.contains(m.id)),
  ]..sort((a, b) => a.soon.compareTo(b.soon));
  return Shelf(active, orders.where((o) => o.live).firstOrNull);
});

/// What the person is about to order, by the ids of their medicines.
class Cart {
  const Cart({required this.lines, required this.coming, required this.listed, required this.picked});
  final List<RefillLine> lines;
  final Set<String> coming, listed, picked;

  Iterable<RefillLine> _of(Set<String> ids) => lines.where((l) => ids.contains(l.medicineId));
  List<RefillLine> get shown => _of(listed).toList();
  List<RefillLine> get rest => lines.where((l) => !listed.contains(l.medicineId)).toList();
  List<RefillLine> get chosen => _of(picked).toList();

  /// At the highest price allowed. No pharmacy asks more.
  int get totalPaise => chosen.fold(0, (sum, l) => sum + l.product.mrpPaise);

  List<RefillLine> _needing(PrescriptionNeed need) => chosen.where((l) => l.prescription == need).toList();
  List<RefillLine> get onFile => _needing(PrescriptionNeed.onFile);
  List<RefillLine> get missing => _needing(PrescriptionNeed.missing);

  Cart _with({Set<String>? listed, Set<String>? picked}) =>
      Cart(lines: lines, coming: coming, listed: listed ?? this.listed, picked: picked ?? this.picked);
}

/// The cart, opened for the medicines in the key (ids with commas between, or nothing). It stays as it was left while the pages behind it
/// are open.
final cartProvider = AsyncNotifierProvider.autoDispose.family<CartKeeper, Cart, String>(CartKeeper.new);

class CartKeeper extends AsyncNotifier<Cart> {
  CartKeeper(this.add);
  final String add;

  @override
  Future<Cart> build() async {
    final before = state.value, asked = ref.watch(ordersProvider.future), stocks = ref.read(stockProvider);
    final lines = [
      for (final l in await ref.watch(refillsProvider.future))
        if (l.medicineId != null) l,
    ];
    final coming = _coming((await asked).items), added = add.split(',');
    if (before != null) return Cart(lines: lines, coming: coming, listed: before.listed, picked: before.picked);
    bool due(String id) => added.contains(id) || (!coming.contains(id) && (stocks[id] ?? unknownStock).low);
    final all = {for (final l in lines) l.medicineId!}, picked = all.where(due).toSet();
    return Cart(lines: lines, coming: coming, listed: picked.isEmpty ? all : picked, picked: picked);
  }

  void toggle(String id) {
    final cart = state.requireValue, picked = {...cart.picked};
    if (!picked.remove(id)) picked.add(id);
    state = AsyncData(cart._with(picked: picked));
  }

  /// What was picked from the rest joins the list.
  void list() {
    final cart = state.requireValue;
    state = AsyncData(cart._with(listed: {...cart.listed, ...cart.picked}));
  }
}

/// Prescriptions that were added for the next order. No pharmacy sees them before that order names them.
final papersProvider = NotifierProvider<Papers, List<OrderPrescription>>(Papers.new);

class Papers extends Notifier<List<OrderPrescription>> {
  @override
  List<OrderPrescription> build() => const [];

  Future<void> add(PickedFile file) async {
    final sent = await ref.read(pharmacyRepository).uploadPrescription(file.bytes, name: file.name, mime: file.mime);
    state = [...state, sent];
  }
}
