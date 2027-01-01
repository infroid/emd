import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/comer.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/people.dart';
import '../../../shared/records.dart';

/// Starts the visit of somebody who is in the queue of today. Anybody else gets the next free time first.
class StartVisit extends ConsumerStatefulWidget {
  const StartVisit(this.p, {super.key});
  final PatientRecord p;

  @override
  ConsumerState<StartVisit> createState() => _StartVisitState();
}

class _StartVisitState extends ConsumerState<StartVisit> with Busy {
  final _key = newKey();

  Future<void> _queue() async {
    late QueuedVisit added;
    if (!await attempt(() async => added = await ref.queueUp(widget.p, key: _key)) || !mounted) return;
    context.toast(context.words.patientsInQueue(context.say.time(added.startsAt)));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = ref.watch(clinicDayProvider).value;
    final visit = day?.queue.where((v) => personOf(v.patientId) == widget.p.id).firstOrNull;
    if (visit != null) {
      return EmdButton(w.patientsStart, onPressed: () => context.open('dxConsult', {'id': visit.id}));
    }
    return EmdButton.secondary(
      w.patientsQueue(context.firstNameOf(widget.p.name)),
      icon: EmdIcons.personPlus,
      onPressed: busy || day == null ? null : _queue,
    );
  }
}
