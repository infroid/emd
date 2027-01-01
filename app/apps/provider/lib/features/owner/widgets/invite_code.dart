import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/role.dart';

/// The key to a new seat, to read out or to send: EMD writes to nobody by itself.
class InviteCode extends ConsumerWidget {
  const InviteCode(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, place = seatOf(RoleScope.of(context)).place;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdBig(code, over: w.ownerInviteCode, center: true),
        const Gap(),
        EmdButton(
          w.ownerShareInvite,
          icon: EmdIcons.share,
          onPressed: () => ref.read(phoneToolsProvider).handOver(w.ownerInviteText(place, code)),
        ),
      ],
    );
  }
}
