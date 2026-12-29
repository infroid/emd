import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The way to real help, on every step of a check-in and after it. When to call is for a clinician to confirm.
class CallForHelp extends ConsumerWidget {
  const CallForHelp({super.key, required this.waits});

  /// The patient could now wait for an answer, so the line says not to.
  final bool waits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdRow(
      w.linkPagesUnwell,
      icon: EmdIcons.exclamationOctagon,
      danger: true,
      sub: waits ? w.linkPagesUnwellNoWait : w.linkPagesUnwellNow,
      end: EmdKey(
        EmdIcons.telephone,
        label: w.linkPagesCall('112'),
        onPressed: () => ref.read(phoneToolsProvider).call('112'),
      ),
    );
  }
}
