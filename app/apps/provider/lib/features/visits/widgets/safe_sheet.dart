import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// For somebody who is alone in a home and does not feel safe. Two buttons, no question first. Whom it reaches is for a lawyer to confirm.
class SafeSheet extends ConsumerWidget {
  const SafeSheet({super.key, required this.onOwn});

  /// Without a team it goes to the contact the person chose for themselves.
  final bool onOwn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.visitsLeaveFirst,
      foot: [
        EmdButton.danger(
          w.visitsCall112,
          icon: EmdIcons.telephone,
          onPressed: () => ref.read(phoneToolsProvider).call('112'),
        ),
        EmdButton.secondary(
          onOwn ? w.visitsTellContact : w.visitsTellTeam,
          onPressed: () => context
            ..closeSheet<void>()
            ..toast(onOwn ? w.visitsContactTold : w.visitsTeamTold),
        ),
      ],
      children: [
        const Center(child: EmdObject(Obj.sos, size: 92)),
        const Gap(),
        Words.small(w.visitsTellWhat, center: true),
      ],
    );
  }
}
