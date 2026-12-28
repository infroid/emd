import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stay_controller.dart';
import 'widgets/stay_view.dart';

/// One patient of the round, on a phone.
class DxStayScreen extends ConsumerWidget {
  const DxStayScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(staysProvider).value?.where((s) => s.bed == id).firstOrNull;
    return CarePage(
      context.words.patientsBed(id),
      sub: s == null ? null : '${s.name}, ${s.age}, ${context.words.sex(s.sex)}',
      value: ref.watch(staysProvider),
      retry: () => ref.invalidate(staysProvider),
      panes: (context, all) => [
        if (s == null)
          Pane([EmdEmpty(context.words.patientsNoBeds, obj: Obj.bed)])
        else
          Pane([StayView(id)], foot: [StayActs(id)]),
      ],
    );
  }
}
