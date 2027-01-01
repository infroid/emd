import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../area_controller.dart';
import '../people_controller.dart';
import '../visits_controller.dart';
import 'visit_words.dart';

/// The one button of a visit: on my way, I am here, and the end. The doctor writes the visit in between.
class VisitFoot extends ConsumerStatefulWidget {
  const VisitFoot(this.visit, {super.key});
  final HomeVisit visit;

  @override
  ConsumerState<VisitFoot> createState() => _VisitFootState();
}

class _VisitFootState extends ConsumerState<VisitFoot> with Busy {
  HomeVisit get _visit => widget.visit;
  HomeDay get _day => ref.read(homeDayProvider(context.carer).notifier);

  Future<void> _goOn() async {
    final sees = context.words.visitsTheySee, leaves = _visit.step == HomeStep.planned;
    if (await attempt(() => _day.goOn(_visit.id)) && leaves && mounted) context.toast(sees);
  }

  Future<void> _finish() async {
    final w = context.words, carer = context.carer, today = context.say.now.indiaDay;
    String? way;
    if (context.onOwn && _visit.fee > 0) {
      way = await context.askOne(w.visitsFee(context.say.rupees(_visit.fee)), const [
        'upi',
        'cash',
        'later',
      ], say: w.visitsWay);
      if (way == null || !mounted) return;
    }
    final paid = way, notes = {for (final t in _visit.tasks) t.work: context.taskNote(t)};
    final saved = await attempt(() async {
      await _day.finish(_visit.id);
      if (paid != null) {
        await ref.read(homeMoneyProvider(carer).notifier).fee(_visit.name, _visit.fee, later: paid == 'later');
      }
      if (carer == HomeCarer.nurse) await ref.read(homePeopleProvider.notifier).wrote(_visit, today, notes: notes);
    });
    if (!saved || !mounted) return;
    context
      ..toast(w.visitsFinished)
      ..back<void>();
  }

  Future<void> _miss() async {
    final w = context.words;
    final why = await context.askOne(w.visitsWhyNone, const ['away', 'refused', 'address'], say: w.visitsMiss);
    if (why == null || !mounted || !await attempt(() => _day.miss(_visit.id, why)) || !mounted) return;
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, there = _visit.step == HomeStep.there, writes = context.carer == HomeCarer.doctor;
    final signed = writes && there && ref.watch(clinicVisitProvider(_visit.id)).value?.signedAt != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (!there)
          EmdButton(
            w.visitsStep(_visit.step.name),
            icon: _visit.step == HomeStep.planned ? EmdIcons.scooter : null,
            onPressed: busy ? null : _goOn,
          )
        else if (signed)
          EmdButton(w.visitsFinish, onPressed: busy ? null : _finish)
        else if (writes) ...[
          EmdButton(w.visitsStart, onPressed: () => context.open('dxConsult', {'id': _visit.id})),
          EmdButton.secondary(w.visitsFinish, onPressed: busy ? null : _finish),
        ] else
          EmdButton(
            _visit.left == 0 ? w.visitsFinish : w.visitsLeft(_visit.left),
            onPressed: busy || _visit.left > 0 ? null : _finish,
          ),
        if (_visit.step != HomeStep.planned && !_visit.untold)
          EmdButton.quiet(w.visitsNotPossible, onPressed: busy ? null : _miss),
      ],
    );
  }
}
