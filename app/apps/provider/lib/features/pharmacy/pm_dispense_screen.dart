import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'counter_controller.dart';
import 'widgets/dispense_view.dart';

class PmDispenseScreen extends ConsumerWidget {
  const PmDispenseScreen({super.key, required this.id});

  /// The token.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.pharmacyGive,
    value: ref.watch(counterProvider),
    retry: () => ref.invalidate(counterProvider),
    panes: (context, _) => [
      Pane([DispenseView(id)], foot: [DispenseActs(id, page: true)]),
    ],
  );
}
