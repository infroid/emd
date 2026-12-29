import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/patient_words.dart';
import 'widgets/shared_measures.dart';

/// What a doctor needs in one minute: the page that the patient tracked and shares. Every look at it is written into the patient's log.
class DxPatientTrackScreen extends ConsumerWidget {
  const DxPatientTrackScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, loaded = ref.watch(sharedPatientPageProvider(id)), page = loaded.value;
    return EmdPage(
      head: EmdHead(
        page?.name ?? w.consultShared,
        sub: page == null ? null : context.ageAndSex(page.age, page.sex),
        leading: const BackKey(),
      ),
      foot: page?.visitId == null
          ? null
          : EmdFoot(
              note: w.consultSharedUntil(context.say.date(page!.sharedUntil.indiaDay)),
              children: [EmdButton(w.consultStartVisit, onPressed: () => _start(context, page.visitId!))],
            ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(sharedPatientPageProvider(id)),
          refused: (code) => code == 'page_not_shared'
              ? EmdEmpty(w.consultNotShared, obj: Obj.lock, words: w.consultNotSharedNote)
              : null,
          builder: (context, page) => _Shared(page),
        ),
      ],
    );
  }

  /// The visit may be open below this page.
  void _start(BuildContext context, String visitId) {
    if (!context.backTo('dxConsult')) context.open('dxConsult', {'id': visitId});
  }
}

class _Shared extends StatelessWidget {
  const _Shared(this.page);
  final SharedPatientPage page;

  @override
  Widget build(BuildContext context) {
    final w = context.words, allergic = page.allergies.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdNote(
          allergic == AllergyStatus.notAsked ? w.consultAskFirst : null,
          title: context.allergyLine(page.allergies),
          tone: switch (allergic) {
            AllergyStatus.known => Tone.bad,
            AllergyStatus.notAsked => Tone.warn,
            AllergyStatus.noneKnown => Tone.muted,
          },
        ),
        // measured at home: nobody at the clinic has checked it
        EmdSection(
          w.consultSinceUnchecked(context.say.date(page.period.from)),
          action: w.consultAll,
          say: w.consultAllMeasures,
          onAction: () => openMeasures(context, page),
        ),
        SharedMeasures(page),
        if (page.notes.isNotEmpty) ...[
          EmdSection(w.consultTalkAbout),
          EmdSlab(children: [for (final n in page.notes) SharedNoteRow(n)]),
        ],
      ],
    );
  }
}
