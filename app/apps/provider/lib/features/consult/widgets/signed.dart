import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';

/// Signed. Nothing on it changes any more. The code gives the visit to a patient who has no app: they scan it at the desk.
class SignedPage extends ConsumerWidget {
  const SignedPage(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, more = ref.watch(clinicDayProvider).value?.queue.isNotEmpty ?? false;
    final code = ref.watch(visitCodeProvider(visit.id)).value, who = context.firstNameOf(visit.name, starts: true);
    return EmdPage(
      head: const SizedBox(),
      foot: EmdFoot(
        children: [
          EmdButton(
            more ? w.consultNextPatient : w.consultBackToToday,
            onPressed: () => context.start(EmdRoutes.of(context).home),
          ),
          EmdButtons([
            EmdButton.secondary(
              w.print,
              icon: EmdIcons.printer,
              onPressed: () => context.open('dxPrint', {'id': visit.id}),
            ),
            EmdButton.secondary(w.open, onPressed: () => context.open('dxSigned', {'id': visit.id})),
          ]),
        ],
      ),
      children: [
        EmdMoment(
          w.consultSigned,
          obj: Obj.prescription,
          hero: code == null ? null : EmdQr(code.url, label: w.consultCode(who)),
          words: code == null ? w.consultCanOpen(who) : w.consultScan(who),
        ),
        if (visit.audioDeletedAt != null) ...[const Gap(), Words.small(w.consultRecordingDeleted, center: true)],
      ],
    );
  }
}
