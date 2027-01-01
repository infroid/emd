import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../area_controller.dart';
import '../people_controller.dart';
import '../visits_controller.dart';

/// One patient of a nurse on their own: how to reach them, and what was done before.
class HomePatientView extends ConsumerWidget {
  const HomePatientView(this.person, {super.key});
  final HomePatient person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = person, phone = ref.read(phoneToolsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: PatientFace.large(p.name)),
        const Gap(),
        if (p.allergy?.isNotEmpty ?? false) ...[
          EmdStateLine(w.allergyTo(p.allergy!), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
          const Gap(),
        ],
        if (p.next != null) ...[
          Words(
            w.visitsNextAt(context.say.date(p.next!.$1), context.say.clock(p.next!.$2)),
            strong: true,
            center: true,
          ),
          const Gap(),
        ],
        EmdKeys([
          KeyItem(w.visitsCall, icon: EmdIcons.telephone, onPressed: () => phone.call(p.phone)),
          KeyItem(w.visitsDirections, icon: EmdIcons.arrowUpRight, onPressed: () => phone.showOnMap(p.address)),
        ]),
        EmdSection(w.visitsBefore),
        if (p.past.isEmpty)
          Words.small(w.visitsNoneBefore)
        else
          EmdSlab(
            children: [
              for (final v in p.past)
                EmdRow(
                  w.visitsTask(v.work.name),
                  obj: v.work.obj,
                  sub: [?v.note, if (v.picture) w.visitsPictureTaken].join(' '),
                  when: context.say.date(v.day),
                ),
            ],
          ),
      ],
    );
  }
}

/// A day and a time for the next visit. One of today stands in the day at once.
class PlanVisit extends ConsumerStatefulWidget {
  const PlanVisit(this.person, {super.key});
  final HomePatient person;

  @override
  ConsumerState<PlanVisit> createState() => _PlanVisitState();
}

class _PlanVisitState extends ConsumerState<PlanVisit> with Busy {
  Future<void> _plan() async {
    final w = context.words, p = widget.person, now = context.say.now, today = now.indiaDay;
    final day = await context.askDay(w.visitsPlan, start: today, first: today, last: today.add(60));
    if (day == null || !mounted) return;
    final at = await context.askTime(
      w.visitsPlan,
      start: day == today ? (now.minuteOfDay ~/ 15 + 4) * 15 : 10 * 60,
      step: 15,
    );
    if (at == null || !mounted) return;
    final fee = ref.read(homeAreaProvider).fee, homes = homeDayProvider(HomeCarer.nurse);
    final planned = await attempt(() async {
      await ref.read(homePeopleProvider.notifier).plan(p.id, day, at);
      if (day != today) return;
      await ref.read(homes.future);
      await ref.read(homes.notifier).add(p.visitAt(at, fee: fee));
    });
    if (planned && mounted) context.toast(w.visitsNextAt(context.say.date(day), context.say.clock(at)));
  }

  @override
  Widget build(BuildContext context) =>
      EmdButton(context.words.visitsPlan, icon: EmdIcons.calendarPlus, onPressed: busy ? null : _plan);
}
