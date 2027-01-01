import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/store_items.dart';
import 'widgets/item_view.dart';

class SkItemScreen extends ConsumerWidget {
  const SkItemScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.storeThing,
    value: ref.watch(itemsProvider),
    retry: () => ref.invalidate(itemsProvider),
    panes: (context, _) => [
      Pane([ItemView(id)]),
    ],
  );
}
