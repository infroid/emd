import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/stays.dart';
import 'ended_stays.dart';
import 'widgets/stay_view.dart';

/// One patient of the round, on a phone.
class DxStayScreen extends ConsumerWidget {
  const DxStayScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = ref.watch(roundProvider).value?.where((s) => s.bed == id).firstOrNull;
    return CarePage(
      w.patientsBed(id),
      sub: s == null ? null : '${s.name}, ${s.age}',
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(roundProvider),
      acts: [
        if (s != null) Act(w.patientsNext, EmdIcons.arrowRight, () => context.open('dxNext', {'id': id})),
      ],
      panes: (context, all) => [
        if (s == null) Pane([EndedRows(bed: id)]) else Pane([StayView(id)], foot: [StayActs(id)]),
      ],
    );
  }
}
