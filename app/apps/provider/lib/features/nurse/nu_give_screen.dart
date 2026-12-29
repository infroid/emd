import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/doses.dart';
import 'widgets/dose_card.dart';

class NuGiveScreen extends ConsumerWidget {
  const NuGiveScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.nurseBed(id),
    value: ref.watch(dosesProvider),
    retry: () => ref.invalidate(dosesProvider),
    panes: (context, _) => [
      Pane([DoseCard(id)]),
    ],
  );
}
