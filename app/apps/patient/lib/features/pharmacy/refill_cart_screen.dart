import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'pharmacy_controller.dart';
import 'widgets/cart_view.dart';
import 'widgets/generics_sheet.dart';

/// What do I need? The medicine that was asked for is ticked, or without one what runs low.
class RefillCartScreen extends ConsumerStatefulWidget {
  const RefillCartScreen({super.key, this.add, required this.generic, this.pharmacy});

  /// Medicines to tick, by their ids with commas between. Null: the ones that run low.
  final String? add;

  /// Asks at once about the cheaper version of [add].
  final bool generic;

  /// The pharmacy that was chosen before.
  final String? pharmacy;

  @override
  ConsumerState<RefillCartScreen> createState() => _RefillCartScreenState();
}

class _RefillCartScreenState extends ConsumerState<RefillCartScreen> {
  late final _cart = cartProvider(widget.add ?? '');

  @override
  void initState() {
    super.initState();
    if (widget.generic) WidgetsBinding.instance.addPostFrameCallback((_) => _askGeneric());
  }

  Future<void> _askGeneric() async {
    try {
      final offers = await ref.read(genericOffersProvider.future);
      final offer = offers.where((o) => o.medicineId == widget.add && !o.inUse).firstOrNull;
      if (offer != null && mounted) await switchTo(context, offer);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
  }

  void _next(Cart cart) {
    if (cart.missing.isNotEmpty && ref.read(papersProvider).isEmpty) {
      return context.toast(context.words.pharmacyPaperFirst, kind: ToastKind.failed);
    }
    context.open('pharmacyPick', {
      'items': cart.chosen.map((l) => l.medicineId).join(','),
      'pharmacy': ?widget.pharmacy,
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, cart = ref.watch(_cart), now = cart.value;
    // kept while the page is open, or the question about the cheaper version never comes
    if (widget.generic) ref.watch(genericOffersProvider);
    return EmdPage(
      head: EmdHead(w.pharmacyRefills, leading: const BackKey()),
      foot: now == null || now.lines.isEmpty
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  now.chosen.isEmpty ? w.pharmacyPickFirst : w.pharmacyChooseShop(context.say.money(now.totalPaise)),
                  onPressed: now.chosen.isEmpty ? null : () => _next(now),
                ),
              ],
            ),
      children: [
        EmdSteps(at: 1, of: 3, label: w.pharmacyStep(1)),
        AsyncView(
          cart,
          onRetry: () => ref
            ..invalidate(refillsProvider)
            ..invalidate(ordersProvider),
          builder: (_, cart) => CartView(cart, add: widget.add ?? ''),
        ),
      ],
    );
  }
}
