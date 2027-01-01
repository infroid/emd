import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'staff_controller.dart';
import 'widgets/invite_sheet.dart';
import 'widgets/member_card.dart';

/// Who works here, and whose seat is still open.
class OwStaffScreen extends ConsumerStatefulWidget {
  const OwStaffScreen({super.key});

  @override
  ConsumerState<OwStaffScreen> createState() => _OwStaffScreenState();
}

class _OwStaffScreenState extends ConsumerState<OwStaffScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerPeople,
      root: true,
      value: ref.watch(staffProvider(firm)),
      retry: () => ref.invalidate(staffProvider(firm)),
      numbers: (all) => context.wide
          ? [('${all.length}', w.ownerPeopleWord), ('${all.where((m) => m.on).length}', w.ownerHereNow)]
          : const [],
      acts: [
        Act(
          w.ownerInvite,
          EmdIcons.personPlus,
          () => context.sheet<void>((_) => InviteSheet(firm)),
          main: context.wide,
        ),
        Act(w.ownerRights, EmdIcons.shieldLock, () => context.open('owRole')),
      ],
      panes: (context, all) {
        final open = all.where((m) => m.id == picked).firstOrNull ?? all.first;
        return [
          Pane([
            EmdTable<StaffMember>(
              rows: all,
              onOpen: (m) => pick(m.id, 'owPerson'),
              isOpen: context.wide ? (m) => m == open : null,
              columns: [
                EmdCol(w.ownerName, (m) => EmdCell(m.name, strong: true), flex: 3, by: (m) => m.name),
                EmdCol(w.ownerJob, (m) => EmdCell(context.roleName(m.role)), by: (m) => context.roleName(m.role)),
                EmdCol(w.ownerNow, (m) => _state(context, m)),
                EmdCol(
                  w.ownerSignIn,
                  (m) => m.passkey
                      ? EmdCell(w.ownerPasskey, tone: Tone.muted)
                      : EmdCell(w.ownerNoPasskey, tone: Tone.warn),
                  from: 640,
                  by: (m) => m.passkey ? 1 : 0,
                ),
              ],
              row: (m) => EmdRow(
                m.name,
                lead: EmdAvatar(initialsOf(m.name), pic: pictureOf(m.name)),
                sub: m.held ? w.ownerHeld : (m.invited ? w.ownerInvited : context.roleName(m.role)),
                subTone: m.held || m.invited ? Tone.warn : Tone.muted,
                end: m.on ? EmdStatus(w.ownerHere, news: true) : null,
                opens: true,
                onPressed: () => pick(m.id, 'owPerson'),
              ),
            ),
          ], flex: 5),
          Pane([MemberCard(open, firm)], flex: 3, phone: false),
        ];
      },
    );
  }

  Widget _state(BuildContext context, StaffMember m) {
    final w = context.words;
    if (m.held) return EmdCell(w.ownerHeld, tone: Tone.warn);
    if (m.invited) return EmdCell(w.ownerInvited, tone: Tone.warn);
    if (!m.on) return EmdCell(w.ownerAway, tone: Tone.muted);
    return EmdCell(m.until == null ? w.ownerHere : w.ownerUntil(context.say.clock(m.until!)));
  }
}
