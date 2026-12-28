import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';

/// Signed and sent. Nothing on it changes any more.
class SignedPage extends ConsumerWidget {
  const SignedPage(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, more = ref.watch(clinicDayProvider).value?.queue.isNotEmpty ?? false;
    return EmdPage(
      head: const SizedBox(),
      foot: EmdFoot(
        children: [
          EmdButton(more ? w.consultNextPatient : w.consultBackToToday, onPressed: () => context.start('dxToday')),
          EmdButton.quiet(
            w.consultSeeItAs(context.firstNameOf(visit.name)),
            onPressed: () => context.open('pxVisit', {'id': visit.id}),
          ),
        ],
      ),
      children: [
        EmdMoment(
          w.consultSigned,
          obj: Obj.report,
          words: [
            w.consultCanOpen(context.firstNameOf(visit.name, starts: true)),
            if (visit.audioDeletedAt != null) w.consultRecordingDeleted,
          ].join(' '),
        ),
      ],
    );
  }
}
