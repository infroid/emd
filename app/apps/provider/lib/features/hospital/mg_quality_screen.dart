import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/incidents.dart';
import 'widgets/incident_sheet.dart';

/// What went wrong, and what changes because of it. It never says who reported it, so that people go on reporting. Infections, and patients
/// who came back, are not counted yet: what counts as one is for a clinician to say.
class MgQualityScreen extends ConsumerWidget {
  const MgQualityScreen({super.key});

  static Obj obj(IncidentKind k) => switch (k) {
    IncidentKind.fall => Obj.bed,
    IncidentKind.medicine => Obj.tablet,
    IncidentKind.needle => Obj.injection,
    IncidentKind.device => Obj.wrench,
    IncidentKind.other => Obj.flag,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.hospitalQuality,
      value: ref.watch(incidentsProvider),
      retry: () => ref.invalidate(incidentsProvider),
      acts: [Act(w.hospitalLicences, EmdIcons.fileMedical, () => context.open('mgLicences'))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNothingWrong, obj: Obj.smile)]),
          ];
        }
        int count(IncidentKind k) => all.where((i) => i.kind == k).length;
        List<Widget> rows(Iterable<Incident> some) => [
          for (final i in some)
            EmdRow(
              w.incidentKind(i.kind.name),
              obj: obj(i.kind),
              sub: '${i.where}, ${context.say.date(i.at.indiaDay)}',
              value: i.hurt == Hurt.badly ? w.incidentHurt(i.hurt.name) : null,
              valueTone: Tone.bad,
              opens: true,
              onPressed: () => context.sheet<void>((_) => IncidentSheet(i)),
            ),
        ];
        final open = all.where((i) => i.open), closed = all.where((i) => !i.open);
        return [
          Pane([
            EmdFacts([
              for (final k in const [IncidentKind.fall, IncidentKind.medicine, IncidentKind.needle])
                ('${count(k)}', w.hospitalCount(k.name)),
            ]),
            Words.small(w.hospitalThisMonth, center: true),
            EmdSection(w.hospitalNeedsAnswer),
            if (open.isEmpty) EmdEmpty(w.hospitalAllAnswered, obj: Obj.tick) else EmdSlab(children: rows(open)),
          ]),
          if (closed.isNotEmpty)
            Pane([EmdSection(w.hospitalChanged, first: context.wide), EmdSlab(children: rows(closed))]),
        ];
      },
    );
  }
}
