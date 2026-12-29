import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/house.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'owner_controller.dart';
import 'widgets/doctor_sheet.dart';
import 'widgets/part_rows.dart';

/// How is the day going, and what needs a yes? Every number opens what it is made of.
class OwDayScreen extends ConsumerWidget {
  const OwDayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, role = RoleScope.of(context), firm = role.firm, solo = firm == Firm.own;
    final need = ref.watch(needsOwnerProvider(firm));
    return CarePage(
      solo ? w.ownerClinic : w.today,
      root: true,
      sub: seatOf(role).place,
      value: ref.watch(ownerDayProvider(firm)),
      retry: () => ref.invalidate(moneyProvider(firm)),
      acts: [if (solo) Act(w.ownerSettings, EmdIcons.gear, () => context.open('owClinic'))],
      panes: (context, day) => [
        Pane([
          EmdBig(context.say.rupees(day.taken), over: w.ownerTaken, center: true),
          const Gap(),
          EmdFacts([
            ('${day.seen}', w.ownerSeen),
            ('${day.waiting}', w.ownerWaiting),
            ('${day.missed}', w.ownerMissed),
          ]),
          const Gap.slab(),
          EmdSlab(
            children: [
              if (need > 0)
                EmdRow(
                  w.ownerNeedYou(need),
                  obj: Obj.bell,
                  onPressed: () => solo ? context.open('owApprove') : context.goTo('owApprove'),
                ),
              if (firm == Firm.hospital) const _Beds(),
              EmdRow(
                firm == Firm.hospital ? w.ownerWhereFrom : w.ownerEachPayment,
                obj: Obj.cash,
                onPressed: () => context.open('owTaken'),
              ),
              if (day.due > 0)
                EmdRow(
                  w.ownerDue,
                  obj: Obj.receipt,
                  value: context.say.rupees(day.due),
                  valueTone: Tone.warn,
                  onPressed: () => context.open('owDue'),
                ),
              if (day.claims > 0) EmdRow(w.ownerClaims, obj: Obj.insurance, value: context.say.rupees(day.claims)),
            ],
          ),
        ]),
        Pane([
          EmdSection(w.ownerWeek, first: context.wide, action: w.month, onAction: () => context.open('owMonth')),
          EmdSlab.pad(
            children: [
              EmdBars(day.week, label: w.ownerWeekSay(day.week.map((v) => '${v.round()}').join(', '))),
              const Gap.s(),
              Words.small(w.ownerThousands, center: true),
            ],
          ),
          if (firm == Firm.hospital) ...[
            EmdSection(w.ownerParts),
            PartRows(day.parts),
          ] else if (day.doctors.length > 1) ...[
            EmdSection(w.ownerWait),
            EmdSlab(
              children: [
                for (final d in day.doctors)
                  EmdRow(
                    d.name,
                    lead: EmdAvatar(initialsOf(d.name), pic: pictureOf(d.name)),
                    sub: w.ownerSeenBy(d.seen),
                    value: '${d.wait}',
                    unit: w.ownerMin,
                    valueTone: d.wait > 30 ? Tone.warn : Tone.plain,
                    onPressed: () => context.sheet<void>((_) => DoctorSheet(d, firm)),
                  ),
              ],
            ),
          ],
        ]),
      ],
    );
  }
}

/// How full the house is. One line, the page behind it has the wards.
class _Beds extends ConsumerWidget {
  const _Beds();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, h = ref.watch(houseProvider).value;
    return EmdRow(
      w.ownerBeds,
      obj: Obj.bed,
      sub: h == null || h.beds == 0 ? null : w.ownerBedsFree(h.free),
      value: h == null || h.beds == 0 ? null : '${(h.taken / h.beds * 100).round()}%',
      onPressed: () => context.open('mgHome'),
    );
  }
}
