import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'records_controller.dart';
import 'widgets/record_view.dart';
import 'widgets/start_visit.dart';

class DxPatientScreen extends ConsumerWidget {
  const DxPatientScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.patientsRecord,
    value: ref.watch(recordsProvider),
    retry: () => ref.invalidate(recordsProvider),
    panes: (context, all) {
      final p = all.where((p) => p.id == id).firstOrNull;
      return [
        if (p == null)
          Pane([EmdEmpty(context.words.patientsNoMatch, obj: Obj.records)])
        else
          Pane([RecordView(p)], foot: [StartVisit(p)]),
      ];
    },
  );
}
