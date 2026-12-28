import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'owner_controller.dart';

/// How is the day going, and what needs a yes? Numbers only, no patient has a name here.
class OwDayScreen extends ConsumerWidget {
  const OwDayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, solo = RoleScope.of(context) == StaffRole.doctor;
    final asks = ref.watch(asksProvider).value ?? const [];
    return CarePage(
      solo ? w.ownerClinic : w.today,
      root: true,
      sub: solo ? 'Nair Family Clinic' : 'Asha Clinic',
      value: ref.watch(ownerDayProvider),
      retry: () => ref.invalidate(ownerDayProvider),
      acts: [if (solo) Act(w.ownerSettings, EmdIcons.gear, () => context.open('owClinic'))],
      panes: (context, day) => [
        Pane([
          EmdBig(context.say.money(day.taken * 100), over: w.ownerTaken, center: true),
          const Gap(),
          EmdFacts([
            ('${day.seen}', w.ownerSeen),
            ('${day.waiting}', w.ownerWaiting),
            ('${day.missed}', w.ownerMissed),
          ]),
          const Gap.slab(),
          if (asks.isNotEmpty) ...[
            EmdSlab(
              children: [
                EmdRow(
                  w.ownerNeedYou(asks.length),
                  obj: Obj.bell,
                  sub: asks.map((a) => w.ownerAsk(a.kind.name)).join(', '),
                  subTone: Tone.act,
                  onPressed: () => solo ? context.open('owApprove') : context.start('owApprove'),
                ),
              ],
            ),
            const Gap.slab(),
          ],
          if (day.due > 0)
            EmdSlab(
              children: [
                EmdRow(w.ownerDue, obj: Obj.receipt, value: context.say.money(day.due * 100), valueTone: Tone.warn),
              ],
            ),
        ]),
        Pane([
          EmdSection(w.ownerWeek, first: context.wide),
          EmdSlab.pad(
            children: [
              EmdBars(day.week, label: w.ownerWeekSay(day.week.map((v) => '${v.round()}').join(', '))),
              const Gap.s(),
              Words.small(w.ownerThousands, center: true),
            ],
          ),
          if (day.doctors.length > 1 && !solo) ...[
            EmdSection(w.ownerWait),
            EmdSlab(
              children: [
                for (final (name, seen, wait) in day.doctors)
                  EmdRow(
                    name,
                    lead: EmdAvatar(initialsOf(name), pic: pictureOf(name)),
                    sub: w.ownerSeenBy(seen),
                    value: '$wait',
                    unit: w.ownerMin,
                    valueTone: wait > 30 ? Tone.warn : Tone.plain,
                  ),
              ],
            ),
          ],
        ]),
      ],
    );
  }
}
