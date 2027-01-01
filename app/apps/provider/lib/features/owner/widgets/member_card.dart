import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/log.dart';
import '../../../shared/money_book.dart';
import '../../../shared/role.dart';
import '../owner_controller.dart';
import '../staff_controller.dart';
import 'hours_sheet.dart';
import 'invite_code.dart';
import 'leave_rows.dart';

/// One person who works here: here or not, the week, hours, days off, the job, how they sign in, and the way out on the last day.
class MemberCard extends ConsumerStatefulWidget {
  const MemberCard(this.member, this.firm, {super.key, this.onGone});
  final StaffMember member;
  final Firm firm;
  final VoidCallback? onGone;

  @override
  ConsumerState<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends ConsumerState<MemberCard> with Busy {
  StaffKeeper get _staff => ref.read(staffProvider(widget.firm).notifier);

  Future<void> _remove() async {
    final w = context.words, m = widget.member;
    final sure = await context.sure(
      w.ownerRemoveSure(m.name),
      signs: [
        SignItem(w.ownerSignedOutNow, obj: Obj.lock),
        SignItem(w.ownerWorkStays, obj: Obj.records),
      ],
      action: w.ownerRemove,
    );
    if (!sure || !await attempt(() => _staff.remove(m.id), log: (LogKind.access, w.logRemoved(m.name)))) return;
    if (!mounted) return;
    context.toast(w.ownerRemoved(m.name));
    widget.onGone?.call();
  }

  /// A new job changes what they may do at once. A doctor or a nurse needs the register first, so they come in by invite.
  Future<void> _job() async {
    final w = context.words, m = widget.member;
    final to = await context.askOne<StaffRole>(
      w.ownerJob,
      [
        for (final r in jobsAt(widget.firm))
          if (!r.isDoctor && r != StaffRole.nurse && r != StaffRole.clinicNurse) r,
      ],
      say: context.roleName,
      chosen: m.role,
    );
    if (to == null || to == m.role || !mounted) return;
    final ok = await attempt(
      () => _staff.set(m.id, (m) => m.copyWith(role: to)),
      log: (LogKind.access, w.logJob(m.name, context.roleName(to))),
    );
    if (ok && mounted) context.toast(w.saved);
  }

  Future<void> _hold({required bool on}) async {
    final m = widget.member, w = context.words;
    final ok = await attempt(
      () => _staff.hold(m.name, on: on),
      log: (LogKind.access, on ? w.logHeld(m.name) : w.logLetIn(m.name)),
    );
    if (!ok || !mounted) return;
    context.toast(on ? w.ownerHeldNow(m.name) : w.ownerBackIn(m.name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.member, say = context.say;
    final mayMove = !m.role.isDoctor && m.role != StaffRole.nurse && m.role != StaffRole.clinicNurse;
    final leaves = [
      for (final l in ref.watch(openLeavesProvider))
        if (l.person == m.name) l,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(m.name),
          pic: pictureOf(m.name),
          name: m.name,
          sub: m.on ? w.ownerHereSince(say.clock(m.since!)) : context.roleName(m.role),
          small: true,
        ),
        const Gap(),
        if (m.held) ...[
          EmdNote(null, title: w.ownerHeld, tone: Tone.warn, action: w.ownerLetIn, onAction: () => _hold(on: false)),
          const Gap(),
        ],
        if (m.invited) ...[
          EmdNote(w.ownerInvitedWhat, tone: Tone.warn),
          const Gap(),
          if (m.code case final code?) InviteCode(code),
        ] else ...[
          EmdBeads(
            m.week,
            words: [for (var i = 0; i < 7; i++) say.weekLetter(i)],
            label: w.ownerWeekHere(m.week.where((d) => (d ?? 0) > 0).length, m.week.where((d) => d == 0).length),
          ),
          const Gap.slab(),
          if (leaves.isNotEmpty) ...[LeaveRows(leaves), const Gap()],
          EmdSlab(
            children: [
              EmdRow(
                w.ownerPhone,
                obj: Obj.phone,
                sub: m.phone,
                acts: true,
                onPressed: () => context.toast(w.ownerCalls(m.name), kind: ToastKind.news),
              ),
              EmdRow(
                w.ownerHours,
                obj: Obj.clock,
                sub: w.ownerFromTo(say.clock(m.hours.from), say.clock(m.hours.to)),
                onPressed: () => context.sheet<void>((_) => HoursSheet(m, widget.firm)),
              ),
              EmdRow(w.ownerJob, obj: m.role.obj, sub: context.roleName(m.role), onPressed: mayMove ? _job : null),
              EmdRow(
                m.passkey ? w.ownerPasskey : w.ownerNoPasskey,
                obj: Obj.fingerprint,
                sub: m.passkey ? null : w.ownerNoPasskeyWhat,
                subTone: Tone.warn,
              ),
              if (m.role.isDoctor) EmdRow(w.ownerRegistered, obj: Obj.idcard, sub: w.ownerRegisteredWhat),
              if (m.ends != null) EmdRow(w.ownerEnds, obj: Obj.calendar, value: say.date(m.ends!)),
              EmdRow(w.ownerRights, obj: Obj.rulebook, onPressed: () => context.open('owRole')),
            ],
          ),
        ],
        // whoever owns the place could never come back in
        if (m.name != seatOf(RoleScope.of(context)).person) ...[
          const Gap(),
          EmdButtons([
            if (!m.held && !m.invited)
              EmdButton.quiet(w.ownerStopSignIn, onPressed: busy ? null : () => _hold(on: true)),
            EmdButton.quiet(w.ownerRemove, red: true, onPressed: busy ? null : _remove),
          ]),
        ],
      ],
    );
  }
}

extension on Say {
  /// "M", "T": the letters over a week of beads. The 1st of June 2026 is a Monday.
  String weekLetter(int i) => date(Day(2026, 6, 1 + i), weekday: true).characters.first;
}
