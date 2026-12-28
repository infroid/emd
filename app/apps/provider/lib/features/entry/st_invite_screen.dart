import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Somebody was asked to join a place of work. It says at once what the seat can do and what it never can.
class StInviteScreen extends ConsumerWidget {
  const StInviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.entryInvite, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(w.entryAccept, onPressed: () => ref.read(roleProvider.notifier).go(StaffRole.desk)),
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
        EmdMoment('Asha Clinic', obj: StaffRole.desk.obj, words: w.entryInvitedAs(context.roleName(StaffRole.desk))),
        const Gap.group(),
        EmdSigns([
          SignItem(w.entrySeesQueue, obj: Obj.people),
          SignItem(w.entryTakesFees, obj: Obj.cash),
          SignItem(w.entryNoRecords, obj: Obj.lock),
        ]),
        const Gap.slab(),
        Words.small(w.entryLogged, center: true),
      ],
    );
  }
}
