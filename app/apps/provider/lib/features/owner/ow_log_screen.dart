import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'log_controller.dart';

/// Who did what, and when. Nobody can change a line, not even the owner.
class OwLogScreen extends ConsumerStatefulWidget {
  const OwLogScreen({super.key});

  @override
  ConsumerState<OwLogScreen> createState() => _OwLogScreenState();
}

class _OwLogScreenState extends ConsumerState<OwLogScreen> {
  LogKind? _kind;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.ownerLog,
      value: ref.watch(logProvider),
      retry: () => ref.invalidate(logProvider),
      panes: (context, all) {
        final shown = [
          for (final l in all)
            if (_kind == null || l.kind == _kind) l,
        ];
        return [
          Pane([
            EmdSeg<LogKind?>(
              label: w.ownerShow,
              options: [(null, w.ownerAll), for (final k in LogKind.values) (k, w.ownerLogKind(k.name))],
              chosen: _kind,
              onChanged: (k) => setState(() => _kind = k),
            ),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.nothingHere, obj: Obj.records)
            else
              EmdTable<LogLine>(
                rows: shown,
                columns: [
                  EmdCol(w.ownerWhen, (l) => EmdCell(context.say.clock(l.at))),
                  EmdCol(w.ownerWho, (l) => EmdCell(l.who, strong: true), flex: 3),
                  EmdCol(w.ownerWhat, (l) => EmdCell(l.what, tone: l.watch ? Tone.warn : Tone.plain), flex: 5),
                ],
                row: (l) => EmdRow(
                  l.who,
                  lead: EmdAvatar(initialsOf(l.who), pic: pictureOf(l.who)),
                  sub: l.what,
                  subTone: l.watch ? Tone.warn : Tone.muted,
                  when: context.say.clock(l.at),
                ),
              ),
            const Gap(),
            Words.small(w.ownerLogSafe, center: true),
          ]),
        ];
      },
    );
  }
}
