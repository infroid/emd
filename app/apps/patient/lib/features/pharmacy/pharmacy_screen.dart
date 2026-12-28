import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'pharmacy_controller.dart';
import 'widgets/near_sheet.dart';
import 'widgets/shelf_view.dart';

/// What runs out first? The button orders everything that is due.
class PharmacyScreen extends ConsumerWidget {
  const PharmacyScreen({super.key});

  Future<void> _near(BuildContext context) async {
    final id = await context.sheet<String>((_) => const NearSheet());
    if (id != null && context.mounted) context.open('refillCart', {'pharmacy': id});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, shelf = ref.watch(shelfProvider), known = shelf.value, due = known?.toOrder ?? 0;
    return EmdPage(
      head: EmdHead(
        w.pharmacyTitle,
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.clockHistory, label: w.pharmacyOrders, onPressed: () => context.open('orders'))],
      ),
      foot: known == null || known.medicines.isEmpty
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  due == 0 ? w.pharmacyChoose : w.pharmacyOrderDue(due),
                  onPressed: () => context.open('refillCart'),
                ),
              ],
            ),
      children: [
        AsyncView(
          shelf,
          onRetry: () => ref
            ..invalidate(medicinesProvider)
            ..invalidate(ordersProvider),
          builder: (_, shelf) => ShelfView(shelf),
        ),
        const Gap.slab(),
        EmdKeys(columns: 3, [
          KeyItem(w.pharmacyUpload, obj: Obj.camera, say: w.pharmacySayUpload, onPressed: () => context.open('upload')),
          KeyItem(
            w.pharmacySearch,
            obj: Obj.pillbottle,
            say: w.pharmacySaySearch,
            onPressed: () => context.open('search', {'scope': 'medicine'}),
          ),
          KeyItem(w.pharmacyNear, obj: Obj.shop, say: w.pharmacySayNear, onPressed: () => _near(context)),
        ]),
        if (known?.live case final live?) ...[const Gap.slab(), LiveOrder(live)],
        const Gap(),
        EmdMore(w.pharmacyChecked, children: [Words(w.pharmacyCheckedWhy)]),
      ],
    );
  }
}
