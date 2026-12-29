import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'body_words.dart';

/// Get told when a new record changes the part, or show a doctor what is behind it.
class PartMenu extends ConsumerWidget {
  const PartMenu(this.part, {super.key});
  final BodyPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      EmdKey(EmdIcons.threeDots, label: context.words.recordsMenu, onPressed: () => _open(context, ref));

  void _open(BuildContext context, WidgetRef ref) {
    final w = context.words, p = part, name = context.partName(p);
    showEmdMenu(
      context,
      close: FrameWords.of(context).close,
      items: [
        MenuItem(
          p.tracked ? w.recordsTrackStop : w.recordsTrack,
          icon: EmdIcons.bell,
          onPressed: () => _track(context, ref),
        ),
        if (p.records.isNotEmpty)
          MenuItem(
            w.recordsShareSummary,
            icon: EmdIcons.share,
            onPressed: () => context.open('share', {
              'ids': p.records.map((r) => r.id).join(','),
              'what': w.recordsPartSummary(name),
            }),
          ),
      ],
    );
  }

  Future<void> _track(BuildContext context, WidgetRef ref) async {
    final w = context.words, p = part, name = context.partName(p);
    try {
      final now = await ref.read(recordSharesRepository).track(p.id, on: !p.tracked);
      if (!context.mounted) return;
      context.toast(now.tracked ? w.recordsTracked(name) : w.recordsTrackEnded(name), icon: EmdIcons.bell);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }
}
