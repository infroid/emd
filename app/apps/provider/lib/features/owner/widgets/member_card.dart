import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/role.dart';
import '../owner_controller.dart';

/// One person who works here: the seat, how they sign in, their devices, and the way out on the last day.
class MemberCard extends ConsumerStatefulWidget {
  const MemberCard(this.member, {super.key, this.onGone});
  final StaffMember member;
  final VoidCallback? onGone;

  @override
  ConsumerState<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends ConsumerState<MemberCard> with Busy {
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
    if (!sure || !await attempt(() => ref.read(staffProvider.notifier).remove(m.id)) || !mounted) return;
    context.toast(w.ownerRemoved(m.name));
    widget.onGone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.member;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(m.name),
          pic: pictureOf(m.name),
          name: m.name,
          sub: context.roleName(m.role),
          small: true,
        ),
        const Gap(),
        if (m.invited)
          EmdNote(
            w.ownerInvitedWhat,
            tone: Tone.warn,
            action: w.ownerInviteAgain,
            onAction: () => context.toast(w.ownerIsInvited(m.name)),
          )
        else
          EmdSlab(
            children: [
              EmdRow(
                m.passkey ? w.ownerPasskey : w.ownerNoPasskey,
                icon: EmdIcons.fingerprint,
                sub: m.passkey ? w.ownerPasskeyWhat : w.ownerNoPasskeyWhat,
                subTone: m.passkey ? Tone.muted : Tone.warn,
              ),
              if (m.role == StaffRole.doctor)
                EmdRow(w.ownerRegistered, icon: EmdIcons.patchCheck, sub: w.ownerRegisteredWhat),
              EmdRow(
                w.ownerDevice,
                icon: EmdIcons.phone,
                sub: w.ownerDeviceSeen,
                end: EmdButton.quiet(
                  w.ownerSignOutThere,
                  small: true,
                  onPressed: () => context.toast(w.ownerSignedOutThere),
                ),
              ),
              if (m.ends != null) EmdRow(w.ownerEnds, icon: EmdIcons.calendar, value: m.ends),
            ],
          ),
        const Gap(),
        EmdButtons([
          EmdButton.quiet(w.ownerRights, onPressed: () => context.open('owRole')),
          EmdButton.quiet(w.ownerRemove, red: true, onPressed: busy ? null : _remove),
        ]),
      ],
    );
  }
}
