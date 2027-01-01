import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'visits_controller.dart';
import 'widgets/safe_sheet.dart';
import 'widgets/task_list.dart';
import 'widgets/visit_foot.dart';
import 'widgets/visit_words.dart';

/// One home: how far it is, what to know at the door, what to do, and the step that comes next.
class HvVisitScreen extends ConsumerWidget {
  const HvVisitScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, desk = homeDayProvider(context.carer), all = ref.watch(desk);
    final visit = all.value?.where((v) => v.id == id).firstOrNull;
    return CarePage(
      visit?.name ?? w.visitsOne,
      sub: visit == null ? null : '${visit.age}, ${visit.why}',
      value: all,
      retry: () => ref.invalidate(desk),
      panes: (context, _) {
        if (visit == null) {
          return [
            Pane([EmdEmpty(w.visitsGone, obj: Obj.home)]),
          ];
        }
        // at the bed the work comes first: the way there has been
        final atWork = visit.step == HomeStep.there && visit.tasks.isNotEmpty;
        return [
          Pane([if (!atWork) ..._way(context, visit), ..._door(context, ref, visit, atWork: atWork)]),
          Pane(
            [
              if (visit.tasks.isNotEmpty) ...[
                EmdSection(w.visitsToDo),
                TaskList(visit),
                if (visit.step == HomeStep.there) ...[
                  const Gap(),
                  EmdButton.quiet(
                    w.visitsUsed,
                    icon: EmdIcons.boxSeam,
                    onPressed: () => context.open('nuUse', {'id': visit.id, 'name': visit.name}),
                  ),
                ],
              ],
              if (visit.last != null) ...[
                EmdSection(w.visitsLast),
                EmdSlab.pad(children: [Words(visit.last!)]),
              ],
            ],
            foot: [if (!visit.isDone) VisitFoot(visit)],
          ),
        ];
      },
    );
  }

  List<Widget> _way(BuildContext context, HomeVisit v) {
    final w = context.words, me = seatOf(RoleScope.of(context)).person;
    return [
      EmdWay(
        from: WayEnd(w.visitsYou, initials: initialsOf(me), pic: pictureOf(me)),
        to: WayEnd(v.area, initials: initialsOf(v.name), pic: pictureOf(v.name)),
        ride: v.isDone || v.step == HomeStep.there ? null : Obj.scooter,
        at: switch (v.step) {
          HomeStep.planned => 0,
          HomeStep.onWay => .55,
          _ => 1,
        },
        label: w.visitsWaySay(v.name, context.kilometres(v.km), w.visitsState(v.step.name)),
      ),
      Words.title(v.missed == null ? w.visitsState(v.step.name) : w.visitsMiss(v.missed!), center: true),
      Words.small('${context.say.clock(v.at)}, ${context.kilometres(v.km)}', center: true),
      const Gap(),
    ];
  }

  List<Widget> _door(BuildContext context, WidgetRef ref, HomeVisit v, {required bool atWork}) {
    final w = context.words, phone = ref.read(phoneToolsProvider);
    return [
      if (v.allergy?.isNotEmpty ?? false)
        EmdNote(w.allergyTo(v.allergy!), tone: Tone.bad, icon: EmdIcons.exclamationTriangle),
      if (!v.isDone) ...[
        const Gap(),
        if (!atWork) ...[
          EmdSlab(
            children: [
              EmdRow(v.address, icon: EmdIcons.geoAlt, sub: v.helper.isEmpty ? null : w.visitsOpensDoor(v.helper)),
            ],
          ),
          const Gap(),
        ],
        EmdKeys(columns: 3, [
          if (!atWork)
            KeyItem(w.visitsDirections, icon: EmdIcons.arrowUpRight, onPressed: () => phone.showOnMap(v.address)),
          KeyItem(w.visitsCall, icon: EmdIcons.telephone, onPressed: () => phone.call('+91 90000 00000')),
          KeyItem(
            w.visitsUnsafe,
            icon: EmdIcons.shieldFillPlus,
            tone: Tone.bad,
            onPressed: () => context.sheet<void>((_) => SafeSheet(onOwn: context.onOwn)),
          ),
        ]),
      ],
    ];
  }
}
