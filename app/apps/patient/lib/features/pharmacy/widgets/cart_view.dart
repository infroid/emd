import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../pharmacy_controller.dart';
import 'generics_sheet.dart';
import 'paper_sheet.dart';
import 'refill_rows.dart';

/// What is ordered, what goes along with it, and the ways to change it.
class CartView extends ConsumerWidget {
  const CartView(this.cart, {super.key, required this.add});
  final Cart cart;

  /// The key of the cart.
  final String add;

  String _names(List<RefillLine> lines) => lines.map((l) => l.product.name).join(', ');

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    await context.sheet<void>((_) => AddSheet(add));
    if (context.mounted) ref.read(cartProvider(add).notifier).list();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    if (cart.lines.isEmpty) {
      return EmdEmpty(
        w.pharmacyNothingToOrder,
        obj: Obj.pillbottle,
        action: w.pharmacyAddMedicine,
        onAction: () => context.open('rxNew'),
      );
    }
    final needing = [...cart.onFile, ...cart.missing];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cart.unknown.isNotEmpty) ...[
          EmdNote(w.pharmacyCannotWhy, title: w.pharmacyCannot(cart.unknown.join(', ')), tone: Tone.warn, alert: true),
          const Gap.slab(),
        ],
        EmdSlab(
          children: [
            for (final line in cart.shown)
              RefillRow(
                line,
                cart: cart,
                onPressed: () => ref.read(cartProvider(add).notifier).toggle(line.medicineId!),
              ),
          ],
        ),
        const Gap.slab(),
        EmdSigns([
          if (needing.isNotEmpty) SignItem(w.pharmacySignRx, obj: Obj.report),
          SignItem(w.pharmacySignPack, obj: Obj.box),
          SignItem(w.pharmacySignCheck, obj: Obj.shield),
        ]),
        const Gap.slab(),
        EmdSlab(
          children: [
            if (cart.missing.isNotEmpty) _paper(context, ref),
            if (cart.rest.isNotEmpty)
              EmdRow(
                w.pharmacyMore,
                icon: EmdIcons.plusLg,
                sub: cart.lowInRest > 0 ? w.pharmacyMoreLow(cart.lowInRest) : null,
                subTone: Tone.warn,
                onPressed: () => _more(context, ref),
              ),
            EmdRow(
              w.pharmacyGenerics,
              icon: EmdIcons.tag,
              onPressed: () => context.sheet<void>((_) => GenericsSheet(medicineIds: cart.listed)),
            ),
          ],
        ),
      ],
    );
  }

  /// The law wants a prescription, and there is none on file for these.
  Widget _paper(BuildContext context, WidgetRef ref) {
    final w = context.words, names = _names(cart.missing), added = ref.watch(papersProvider).isNotEmpty;
    return EmdRow(
      added ? w.pharmacyPaperAdded : w.pharmacyPaper,
      icon: added ? EmdIcons.fileEarmarkText : EmdIcons.fileEarmarkArrowUp,
      sub: w.pharmacyPaperFor(names),
      subTone: added ? Tone.muted : Tone.warn,
      onPressed: () => context.sheet<bool>((_) => PaperSheet(names: names)),
    );
  }
}
