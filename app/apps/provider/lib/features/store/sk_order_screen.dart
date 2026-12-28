import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'orders_controller.dart';
import 'widgets/order_view.dart';

class SkOrderScreen extends ConsumerWidget {
  const SkOrderScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.storeOrder(id),
    value: ref.watch(ordersProvider),
    retry: () => ref.invalidate(ordersProvider),
    panes: (context, _) => [
      Pane([OrderView(id)], foot: [OrderAct(id)]),
    ],
  );
}
