import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'round_controller.dart';
import 'widgets/collect_card.dart';

class LbCollectScreen extends ConsumerWidget {
  const LbCollectScreen({super.key, required this.id});

  /// A bed, or `h1` for a home.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.labCollect,
    value: ref.watch(roundProvider),
    retry: () => ref.invalidate(roundProvider),
    panes: (context, _) => [
      Pane([CollectCard(id)]),
    ],
  );
}
