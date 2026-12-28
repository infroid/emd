import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../pharmacy_controller.dart';
import 'order_words.dart';

/// One medicine to order, with a tick. It says out loud what the picture and the dial of the page before showed: how much is left.
class RefillRow extends ConsumerWidget {
  const RefillRow(this.line, {super.key, required this.cart, required this.onPressed});
  final RefillLine line;
  final Cart cart;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, product = line.product, id = line.medicineId!, price = context.say.money(product.mrpPaise);
    final mine = (ref.watch(medicinesProvider).value ?? const []).where((m) => m.id == id).firstOrNull;
    final coming = cart.coming.contains(id), pack = context.packOf(product), name = mine?.name;
    final sub = product.generic && name != null ? w.pharmacyGenericFor(name, pack) : pack;
    final left = mine == null
        ? null
        : context.leftOf(OnShelf(mine, ref.watch(stockProvider)[id] ?? unknownStock, onWay: coming));
    return EmdRow(
      product.name,
      obj: product.obj,
      sub: coming ? w.pharmacyAlreadyComing : sub,
      subTone: coming ? Tone.warn : Tone.muted,
      value: price,
      many: true,
      picked: cart.picked.contains(id),
      say: [
        product.name,
        sub,
        price,
        ?left,
        if (coming) w.pharmacyAlreadyComing,
        if (line.prescription != PrescriptionNeed.notNeeded) w.pharmacySayNeedsRx,
      ].join(', '),
      onPressed: onPressed,
    );
  }
}

/// What is not due yet, to add it all the same.
class AddSheet extends ConsumerWidget {
  const AddSheet(this.add, {super.key});
  final String add;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, cart = ref.watch(cartProvider(add)).value, keeper = ref.read(cartProvider(add).notifier);
    return EmdSheet(
      title: w.pharmacyNotDue,
      foot: [EmdButton(w.pharmacyDone, onPressed: () => context.closeSheet<void>())],
      children: [
        if (cart != null)
          EmdSlab(
            label: w.pharmacyNotDue,
            children: [
              for (final line in cart.rest)
                RefillRow(line, cart: cart, onPressed: () => keeper.toggle(line.medicineId!)),
            ],
          ),
      ],
    );
  }
}
