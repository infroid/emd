import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/visit_words.dart';
import 'visit_controller.dart';
import 'visit_texts.dart';
import 'widgets/visit_foot.dart';
import 'widgets/visit_keys.dart';
import 'widgets/visit_menu.dart';

/// One visit: when it is and what to do before it, or what came of it.
class ApptDetailScreen extends ConsumerWidget {
  const ApptDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visit = ref.watch(visitProvider(id)), v = visit.value;
    ref.listen(nowProvider, (_, now) {
      if (v?.oldAt(now) ?? false) ref.invalidate(visitProvider(id));
    });
    return EmdPage(
      head: EmdHead('', leading: const BackKey(), trailing: [if (v != null) VisitMenu(v)]),
      foot: v == null ? null : VisitFoot(v),
      children: [
        AsyncView(
          visit,
          rows: 4,
          onRetry: () => ref.invalidate(visitProvider(id)),
          refused: (code) => code == 'not_found' ? EmdEmpty(context.words.visitsNotFound, obj: Obj.calendar) : null,
          builder: (_, visit) => _Visit(visit),
        ),
      ],
    );
  }
}

class _Visit extends StatelessWidget {
  const _Visit(this.visit);
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, at = visit.startsAt, doctor = visit.doctor, about = context.aboutOf(visit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(doctor.name),
          pic: pictureOf(doctor.name),
          name: doctor.name,
          sub: visit.kind != VisitKind.inPerson
              ? '$about, ${context.howOf(visit.kind)}'
              // before the visit the place has a line of its own
              : (visit.coming ? about : w.visitsAboutAt(about, doctor.hospital)),
        ),
        const Gap(),
        if (at == null)
          Words(w.visitsChatAny, tone: Tone.muted, center: true)
        else
          EmdFacts(
            context.whenFacts(
              at,
              minutes: visit.minutes,
              come: visit.coming && visit.kind == VisitKind.inPerson,
              token: visit.coming ? visit.token : null,
            ),
          ),
        const Gap.group(),
        switch (visit.status) {
          VisitStatus.booked => BeforeVisit(visit),
          VisitStatus.done => AfterVisit(visit),
          VisitStatus.cancelled || VisitStatus.didNotHappen => NoVisit(visit),
        },
      ],
    );
  }
}
