import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/patient_words.dart';
import 'patient_language.dart';
import 'widgets/no_visit.dart';
import 'widgets/visit_medicines.dart';
import 'widgets/visit_next.dart';

/// What the patient gets with the signature: what to take, and when to go back.
class PxVisitScreen extends ConsumerWidget {
  const PxVisitScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(myVisitProvider(id)), visit = loaded.value;
    return PatientPage((context, languageKey) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(
          w.linkPagesYourVisit,
          sub: visit == null ? null : '${shortName(visit.doctor.name)}, ${context.say.date(visit.visitedOn)}',
          leading: Navigator.canPop(context) ? const BackKey() : null,
          trailing: [languageKey],
        ),
        foot: visit == null
            ? null
            : EmdFoot(
                children: [
                  EmdButton.secondary(
                    w.linkPagesPrescription,
                    label: w.linkPagesDownload,
                    icon: EmdIcons.download,
                    onPressed: () => ref.read(phoneToolsProvider).openPage(Uri.parse(visit.prescription.url)),
                  ),
                ],
              ),
        children: [
          AsyncView(
            loaded,
            onRetry: () => ref.invalidate(myVisitProvider(id)),
            refused: (code) => noVisit(context, code),
            builder: (context, visit) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [VisitMedicines(visit), VisitNext(visit), VisitKeys(visit), VisitSigned(visit)],
            ),
          ),
        ],
      );
    });
  }
}
