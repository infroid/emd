import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'group_controller.dart';
import 'widgets/branch_view.dart';

class ChBranchScreen extends ConsumerWidget {
  const ChBranchScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.chainBranch,
    value: ref.watch(groupProvider),
    retry: () => ref.invalidate(groupProvider),
    panes: (context, _) => [
      Pane([BranchView(id)], foot: [BranchAsk(id)]),
    ],
  );
}
