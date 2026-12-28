import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/visit_words.dart';
import 'plan_controller.dart';
import 'widgets/plan_row.dart';

/// What do I keep an eye on? By who wanted it. The search finds every measure there is.
class TrackPlanScreen extends ConsumerStatefulWidget {
  const TrackPlanScreen({super.key});

  @override
  ConsumerState<TrackPlanScreen> createState() => _TrackPlanScreenState();
}

class _TrackPlanScreenState extends ConsumerState<TrackPlanScreen> {
  var _search = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.trackPlan, leading: const BackKey()),
      children: [
        EmdSearch(w.trackFind, onChanged: (words) => setState(() => _search = words)),
        if (_search.trim().isEmpty) ..._groups(context, ref.watch(planGroupsProvider)) else ..._found(context),
      ],
    );
  }

  List<Widget> _found(BuildContext context) {
    final found = findMeasures(_search);
    return [
      const Gap.slab(),
      if (found.isEmpty)
        EmdEmpty(context.words.trackNotFound, obj: Obj.heartmonitor)
      else
        EmdSlab(children: [for (final m in found) PlanRow(m, key: ValueKey(m.id))]),
    ];
  }

  /// What a doctor asked for says when, one under the other. The rest is chosen by sight.
  List<Widget> _groups(BuildContext context, PlanGroups groups) {
    final w = context.words;
    return [
      for (final MapEntry(key: doctor, value: items) in groups.byDoctor.entries) ...[
        EmdSection(w.trackAskedFor(shortName(doctor))),
        EmdSlab(children: [for (final t in items) PlanRow(measureOf(t.measure), key: ValueKey(t.measure))]),
      ],
      if (groups.own.isNotEmpty) ...[EmdSection(w.trackOwn), PlanKeys(groups.own, timed: true)],
      if (groups.brief.isNotEmpty) ...[EmdSection(w.trackInBrief), PlanKeys(groups.brief)],
      if (groups.alone.isNotEmpty) ...[
        EmdSection(w.trackAlone, action: w.trackSources, onAction: () => context.open('sources')),
        PlanKeys(groups.alone),
      ],
      const Gap.group(),
      EmdSlab(
        children: [EmdRow(w.trackReminders, obj: Obj.bell, onPressed: () => context.open('reminders'))],
      ),
    ];
  }
}
