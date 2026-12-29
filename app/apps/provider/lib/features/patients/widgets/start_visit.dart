import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/person_fields.dart';
import '../records_controller.dart';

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
    final p = widget.p;
    final who = AddWalkInRequest(
      name: p.name,
      phone: (NewPerson()..phone = p.phone).fullPhone,
      age: p.age,
      sex: PatientSex.fromJson(p.sex),
    );
    final done = await attempt(() async => added = await ref.read(clinicRepository).addWalkIn(who, key: _key));
    if (!done || !mounted) return;
    context.toast(context.words.patientsInQueue(context.say.time(added.startsAt)));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = ref.watch(clinicDayProvider).value;
    final visit = day?.queue.where((v) => v.name == widget.p.name).firstOrNull;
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
