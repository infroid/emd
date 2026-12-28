import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'opening_controller.dart';

/// Patients who go from one branch to another: is a bed kept, and how long is left? No name stands here.
class ChMoveScreen extends ConsumerStatefulWidget {
  const ChMoveScreen({super.key});

  @override
  ConsumerState<ChMoveScreen> createState() => _ChMoveScreenState();
}

class _ChMoveScreenState extends ConsumerState<ChMoveScreen> with Busy {
  static const _stages = ['asked', 'bed', 'way', 'there'];
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String stage(Move m) => w.chainMoveStage(_stages[m.at.clamp(0, 3)]);
    return CarePage(
      w.chainMoves,
      value: ref.watch(movesProvider),
      retry: () => ref.invalidate(movesProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.chainNoMoves, obj: Obj.ambulance)]),
          ];
        }
        final now = all.where((m) => m.no == _picked).firstOrNull ?? all.first;
        return [
          Pane(
            [
              Center(child: EmdObject(now.obj, size: 92)),
              const Gap(),
              Words.title(w.chainWay(now.from, now.to), center: true),
              Words.small('${now.no}, ${w.chainMoveNeeds(now.needs)}', center: true),
              const Gap(),
              Center(
                child: EmdStages(at: now.at, of: _stages.length, label: stage(now)),
              ),
              const Gap.s(),
              Words(stage(now), center: true, strong: true),
              if (now.left > 0) ...[
                const Gap(),
                EmdBig(context.say.span(Duration(minutes: now.left)), over: w.chainTimeLeft, center: true),
              ],
            ],
            flex: 3,
            foot: [
              if (now.at == 0)
                EmdButton(
                  w.chainKeepBed(now.to),
                  wide: true,
                  onPressed: busy ? null : () => attempt(() => ref.read(movesProvider.notifier).next(now.no)),
                ),
            ],
          ),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.chainAlso, first: context.wide),
              EmdSlab(
                children: [
                  for (final m in all)
                    if (m != now)
                      EmdRow(
                        w.chainWay(m.from, m.to),
                        obj: m.obj,
                        sub: stage(m),
                        onPressed: () => setState(() => _picked = m.no),
                      ),
                ],
              ),
            ],
          ], flex: 2),
        ];
      },
    );
  }
}
