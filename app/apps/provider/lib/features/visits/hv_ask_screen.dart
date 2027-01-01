import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'area_controller.dart';
import 'asks_controller.dart';
import 'visits_controller.dart';
import 'widgets/visit_words.dart';

/// Who asks for a visit. What, where and when is enough to say yes. The name and the address come after that.
class HvAskScreen extends ConsumerStatefulWidget {
  const HvAskScreen({super.key});

  @override
  ConsumerState<HvAskScreen> createState() => _HvAskScreenState();
}

class _HvAskScreenState extends ConsumerState<HvAskScreen> with Busy {
  String? _shown;

  Future<void> _take(HomeAsk ask) async {
    final asks = ref.read(homeAsksProvider(context.carer).notifier);
    if (!await attempt(() => asks.take(ask)) || !mounted) return;
    context
      ..toast(context.words.visitsTaken(context.say.clock(ask.visit.at)))
      ..open('hvVisit', {'id': ask.id});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, desk = homeAsksProvider(context.carer), taking = ref.watch(homeAreaProvider).taking;
    return CarePage(
      w.visitsAsks,
      root: true,
      value: ref.watch(desk),
      retry: () => ref.invalidate(desk),
      acts: [Act(w.visitsArea, EmdIcons.sliders, () => context.open('hvArea'))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([
              EmdEmpty(
                taking ? w.visitsNoAsks : w.visitsPaused,
                obj: Obj.letter,
                action: w.visitsArea,
                onAction: () => context.open('hvArea'),
              ),
            ]),
          ];
        }
        final shown = all.where((a) => a.id == _shown).firstOrNull ?? all.first;
        return [
          Pane(_card(context, shown)),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.visitsMoreAsks),
              EmdSlab(
                children: [
                  for (final a in all.where((a) => a != shown))
                    EmdRow(
                      w.visitsTask(a.work.name),
                      obj: a.work.obj,
                      sub: '${a.visit.area}, ${context.kilometres(a.visit.km)}',
                      when: context.say.clock(a.visit.at),
                      onPressed: () => setState(() => _shown = a.id),
                    ),
                ],
              ),
            ],
          ]),
        ];
      },
    );
  }

  List<Widget> _card(BuildContext context, HomeAsk a) {
    final w = context.words, v = a.visit;
    return [
      Center(child: EmdObject(a.work.obj, size: 132)),
      const Gap(),
      Words.title(w.visitsTask(a.work.name), center: true),
      Words('${v.why}. ${v.age}, ${w.sex(a.female ? 'female' : 'male')}', tone: Tone.muted, center: true),
      const Gap(),
      EmdSlab(
        children: [
          EmdRow(w.visitsWhen, icon: EmdIcons.clock, value: context.say.clock(v.at)),
          EmdRow(v.area, icon: EmdIcons.geoAlt, value: context.kilometres(v.km)),
          EmdRow(w.visitsYouGet, icon: EmdIcons.cash, value: context.say.rupees(v.fee)),
        ],
      ),
      const Gap(),
      if (a.needsOrder)
        EmdNote(w.visitsNoOrderYet, tone: Tone.warn, icon: EmdIcons.exclamationTriangle)
      else
        Words.small(w.visitsNameAfter, center: true),
      const Gap(),
      EmdButton(w.visitsTake, wide: true, onPressed: busy ? null : () => _take(a)),
      const Gap(),
      EmdButton.quiet(
        w.visitsPass,
        onPressed: busy ? null : () => attempt(() => ref.read(homeAsksProvider(context.carer).notifier).pass(a)),
      ),
    ];
  }
}
