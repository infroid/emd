import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stock_controller.dart';
import 'widgets/item_view.dart';

class PmItemScreen extends ConsumerWidget {
  const PmItemScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.pharmacyMedicine,
    value: ref.watch(stockProvider),
    retry: () => ref.invalidate(stockProvider),
    panes: (context, _) => [
      Pane([ItemView(id)]),
    ],
  );
}
