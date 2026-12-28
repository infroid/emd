import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import 'access_controller.dart';
import 'widgets/access_sheet.dart';
import 'widgets/privacy_words.dart';

/// Who opened my records, and was that right?
class AccessLogScreen extends ConsumerWidget {
  const AccessLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.privacyWhoSaw, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton.secondary(w.privacyLogManage, onPressed: () => context.open('abhaConsent', {'tab': 'active'})),
        ],
      ),
      children: [
        AsyncView(
          ref.watch(recordAccessesProvider),
          onRetry: () => ref.invalidate(recordAccessesProvider),
          rows: 6,
          builder: (context, log) => log.items.isEmpty
              ? EmdEmpty(w.privacyLogNone, obj: Obj.seen)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, d) in byDay(log.items).indexed) ...[
                      EmdSection(context.say.onDay(d.day), first: i == 0),
                      EmdSlab(children: [for (final v in d.viewers) _Viewer(v)]),
                    ],
                    const Gap(),
                    if (log.next != null) Older(ref.read(recordAccessesProvider.notifier).more),
                    Words.small(w.privacyLogUnknown, center: true),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Viewer extends StatelessWidget {
  const _Viewer(this.opened);
  final Opened opened;

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = opened.first.viewerName, kinds = opened.kinds;
    final saw = context.sawIn(opened);
    return EmdRow(
      opened.yourself ? w.privacyLogYou : name,
      lead: EmdAvatar(initialsOf(name), pic: pictureOf(name), icon: viewerIcon(opened.first)),
      sub: opened.reported ? w.privacyLogReported(saw) : saw,
      subTone: opened.emergency ? Tone.warn : Tone.muted,
      end: kinds.length == 1 ? EmdObject(kindObj(kinds.single), size: 32) : null,
      arrow: true,
      onPressed: () => showAccess(context, opened),
    );
  }
}
