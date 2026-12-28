import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'console_controller.dart';
import 'widgets/clinic_view.dart';

class EmClinicScreen extends ConsumerWidget {
  const EmClinicScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.consoleClinic,
    value: ref.watch(clinicsProvider),
    retry: () => ref.invalidate(clinicsProvider),
    panes: (context, _) => [
      Pane([ClinicView(id)]),
    ],
  );
}
