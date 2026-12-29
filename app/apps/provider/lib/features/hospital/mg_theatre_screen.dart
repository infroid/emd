import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import '../../shared/theatre.dart';

/// The rooms side by side, each with its day on one line. The nurse moves the operations; this page only watches.
class MgTheatreScreen extends ConsumerWidget {
  const MgTheatreScreen({super.key});

  /// Between 9 AM and 6 PM, in half hours.
  static const _from = 9 * 60, _parts = 18, _length = 90, _now = 13 * 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, noNames = RoleScope.of(context).seesNumbersOnly;
    return CarePage(
      w.hospitalTheatre,
      value: ref.watch(theatreProvider),
      retry: () => ref.invalidate(theatreProvider),
      acts: [Act(w.print, EmdIcons.printer, () => context.toast(w.printing))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoTheatre, obj: Obj.surgeon)]),
          ];
        }
        final rooms = {for (final o in all) o.room}.toList()..sort();
        return [
          for (final (n, r) in rooms.indexed)
            Pane([
              EmdSection(w.hospitalRoom(r), first: n == 0 || context.wide),
              _bar(context, [
                for (final o in all)
                  if (o.room == r) o,
              ]),
              const Gap(),
              EmdSlab(
                children: [
                  for (final o in [...all.where((o) => o.room == r)]..sort((a, b) => a.at.compareTo(b.at)))
                    EmdRow(
                      noNames ? w.hospitalStage(o.stage.name) : o.name,
                      lead: EmdAvatar(o.bed),
                      sub: noNames ? null : w.hospitalStage(o.stage.name),
                      subTone: o.stage == TheatreStage.theatre ? Tone.act : Tone.muted,
                      value: context.say.clock(o.at),
                    ),
                ],
              ),
            ]),
        ];
      },
    );
  }

  Widget _bar(BuildContext context, List<Operation> ops) {
    bool taken(int at) => ops.any((o) => at >= o.at && at < o.at + _length);
    return EmdDayBar([
      for (var i = 0; i < _parts; i++)
        !taken(_from + i * 30)
            ? BarPart.open
            : _from + i * 30 < _now
            ? (ops.any((o) => o.stage == TheatreStage.theatre && o.at <= _from + i * 30) ? BarPart.now : BarPart.done)
            : BarPart.waiting,
    ], label: context.words.hospitalOps(ops.length));
  }
}
