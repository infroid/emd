import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/operation_sheet.dart';
import '../../shared/role.dart';
import '../../shared/theatre.dart';

/// The operations of this surgeon today: which is next, and which has no note yet.
class DxOperationsScreen extends ConsumerWidget {
  const DxOperationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = seatOf(RoleScope.of(context)).person;
    void add() => context.sheet<void>((_) => OperationSheet(by: me));
    return CarePage(
      w.patientsOperations,
      value: ref.watch(theatreProvider),
      retry: () => ref.invalidate(theatreProvider),
      acts: [Act(w.operationNew, EmdIcons.plus, add)],
      panes: (context, all) {
        final mine = [
          for (final o in all)
            if (o.by == me) o,
        ]..sort((a, b) => a.at.compareTo(b.at));
        if (mine.isEmpty) {
          return [
            Pane([EmdEmpty(w.patientsNoOperations, obj: Obj.surgeon, action: w.operationNew, onAction: add)]),
          ];
        }
        return [
          Pane([
            const Center(child: EmdObject(Obj.surgeon, size: 96)),
            const Gap(),
            EmdSlab(
              children: [
                for (final o in mine)
                  EmdRow(
                    o.what,
                    lead: EmdAvatar(o.bed),
                    sub: '${o.name}\n${w.patientsOperationState(_state(o))}',
                    subTone: switch (_state(o)) {
                      'consent' || 'note' => Tone.warn,
                      'now' => Tone.act,
                      _ => Tone.muted,
                    },
                    when: context.say.clock(o.at),
                    onPressed: () => context.open('dxOperation', {'id': o.bed}),
                  ),
              ],
            ),
          ]),
        ];
      },
    );
  }

  /// What the surgeon still has to do.
  String _state(Operation o) => o.isOver
      ? (o.note == null ? 'note' : 'done')
      : o.stage == TheatreStage.theatre
      ? 'now'
      : (o.agreed ? 'ready' : 'consent');
}
