import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'lab_controller.dart';
import 'widgets/check_view.dart';

class LbCheckScreen extends ConsumerWidget {
  const LbCheckScreen({super.key, required this.id});

  /// The number of the tube.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.labTubeNo(id),
    value: ref.watch(tubesProvider),
    retry: () => ref.invalidate(tubesProvider),
    panes: (context, _) => [
      Pane([CheckView(id)], foot: [CheckActs(id)]),
    ],
  );
}
