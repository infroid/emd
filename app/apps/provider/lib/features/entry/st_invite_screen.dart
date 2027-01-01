import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/invites.dart';
import '../../shared/role.dart';

/// Somebody was asked to join a place of work. It says at once what the seat can do and what it never can.
class StInviteScreen extends ConsumerWidget {
  const StInviteScreen({super.key, required this.code});
  final String code;

  /// The sample invite of each app.
  static StaffRole _role(StaffApp app) => switch (app) {
    StaffApp.owner => StaffRole.hospital,
    StaffApp.reception => StaffRole.desk,
    StaffApp.doctor => StaffRole.clinicDoctor,
    StaffApp.nurse => StaffRole.nurse,
  };
  static Obj _too(StaffRole role) => switch (role) {
    StaffRole.hospital => Obj.bed,
    StaffRole.desk || StaffRole.billing => Obj.cash,
    StaffRole.nurse || StaffRole.clinicNurse => Obj.pillbottle,
    StaffRole.store || StaffRole.pharmacy => Obj.box,
    _ => Obj.report,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, app = RoleScope.buildOf(context), invite = ref.watch(invitesProvider).open(code);
    final head = EmdHead(w.entryInvite, leading: const BackKey());
    if (invite == null && !(usesMock && code == Invites.sample)) {
      return EmdPage(
        head: head,
        children: [EmdEmpty(w.entryInviteUnknown, obj: Obj.key)],
      );
    }
    final role = invite?.seat ?? _role(app ?? StaffApp.reception), home = StaffApp.of(role);
    if (app != null && app != home && home != null) {
      return EmdPage(
        head: head,
        children: [EmdEmpty(w.entryInviteOther(w.appName(home.name)), obj: home.obj)],
      );
    }
    return EmdPage(
      head: head,
      foot: EmdFoot(
        children: [
          EmdButton(
            w.entryAccept,
            onPressed: () {
              if (invite != null) ref.read(invitesProvider.notifier).use(invite.code);
              ref.read(roleProvider.notifier).go(role);
            },
          ),
          EmdButton.quiet(
            w.entryNotMe,
            onPressed: () {
              context.toast(w.entryTold, kind: ToastKind.news);
              context.back<void>();
            },
          ),
        ],
      ),
      children: [
        EmdMoment(invite?.place ?? seatOf(role).place, obj: role.obj, words: w.entryInvitedAs(context.roleName(role))),
        const Gap.group(),
        EmdSigns([
          SignItem(w.entryMay(role.name), obj: Obj.people),
          SignItem(w.entryMayToo(role.name), obj: _too(role)),
          SignItem(w.entryNever(role.name), obj: Obj.lock),
        ]),
        const Gap.slab(),
        Words.small(w.entryLogged, center: true),
      ],
    );
  }
}
