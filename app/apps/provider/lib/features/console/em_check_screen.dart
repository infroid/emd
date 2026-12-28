import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'console_controller.dart';
import 'widgets/check_doctor.dart';

class EmCheckScreen extends ConsumerWidget {
  const EmCheckScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.consoleCheck,
    value: ref.watch(checksProvider),
    retry: () => ref.invalidate(checksProvider),
    panes: (context, _) => [
      Pane([CheckDoctor(id)], foot: [CheckActs(id)]),
    ],
  );
}
