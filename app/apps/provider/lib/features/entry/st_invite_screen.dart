import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Somebody was asked to join a place of work. It says at once what the seat can do and what it never can.
class StInviteScreen extends ConsumerWidget {
  const StInviteScreen({super.key});

  /// The sample invite of each app.
  static StaffRole _role(StaffApp app) => switch (app) {
    StaffApp.owner => StaffRole.hospital,
    StaffApp.reception => StaffRole.desk,
    StaffApp.doctor => StaffRole.clinicDoctor,
    StaffApp.nurse => StaffRole.nurse,
  };
  static Obj _too(StaffApp app) => switch (app) {
    StaffApp.owner => Obj.bed,
    StaffApp.reception => Obj.cash,
    StaffApp.doctor => Obj.report,
    StaffApp.nurse => Obj.pillbottle,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, app = RoleScope.appOf(context) ?? StaffApp.reception, role = _role(app);
    return EmdPage(
      head: EmdHead(w.entryInvite, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(w.entryAccept, onPressed: () => ref.read(roleProvider.notifier).go(role)),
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
        EmdMoment(seatOf(role).place, obj: role.obj, words: w.entryInvitedAs(context.roleName(role))),
        const Gap.group(),
        EmdSigns([
          SignItem(w.entryMay(role.name), obj: Obj.people),
          SignItem(w.entryMayToo(role.name), obj: _too(app)),
          SignItem(w.entryNever(role.name), obj: Obj.lock),
        ]),
        const Gap.slab(),
        Words.small(w.entryLogged, center: true),
      ],
    );
  }
}
