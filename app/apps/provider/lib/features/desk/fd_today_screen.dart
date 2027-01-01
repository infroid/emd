import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import 'widgets/doctor_column.dart';

/// Who is next, for each doctor? On a computer all queues stand side by side, on a phone one at a time.
class FdTodayScreen extends ConsumerStatefulWidget {
  const FdTodayScreen({super.key});

  @override
  ConsumerState<FdTodayScreen> createState() => _FdTodayScreenState();
}

class _FdTodayScreenState extends ConsumerState<FdTodayScreen> {
  String _line = 'A';

  @override
  Widget build(BuildContext context) {
    final w = context.words, inHospital = RoleScope.of(context) == StaffRole.hospitalDesk;
    return CarePage(
      inHospital ? 'Asha Hospital' : 'Asha Clinic',
      root: true,
      sub: context.say.longDay(context.say.now),
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      numbers: (day) => [
        if (context.wide) ...[
          ('${day.allWaiting}', w.deskWaiting),
          ('${day.allSeen}', w.deskSeen),
          (context.say.money(day.due * 100), w.deskDue),
        ],
      ],
      acts: [
        Act(w.deskFind, EmdIcons.search, () => context.open('fdFind')),
        Act(w.deskAddWalkIn, EmdIcons.personPlus, () => context.open('fdWalkIn'), main: true),
        // a clinic has no beds, a hospital has its visits at home under "More"
        if (inHospital)
          Act(w.deskAdmit, EmdIcons.hospital, () => context.open('fdAdmit'))
        else
          Act(w.deskHomeVisits, EmdIcons.scooter, () => context.open('hvBoard')),
        Act(w.deskScreen, EmdIcons.broadcast, () => context.open('fdTv')),
      ],
      panes: (context, day) {
        if (context.wide) {
          return [
            for (final d in day.doctors) Pane([DoctorColumn(d.id)], foot: [CallNext(d.id)]),
          ];
        }
        final shown = day.doctors.where((d) => d.id == _line).firstOrNull ?? day.doctors.first;
        return [
          Pane(
            [
              if (day.doctors.length > 1) ...[
                EmdSeg(
                  label: w.deskDoctor,
                  options: [for (final d in day.doctors) (d.id, w.deskRoom(d.room))],
                  chosen: shown.id,
                  onChanged: (id) => setState(() => _line = id),
                ),
                const Gap.slab(),
              ],
              DoctorColumn(shown.id),
            ],
            foot: [CallNext(shown.id)],
            stays: true,
          ),
        ];
      },
    );
  }
}
