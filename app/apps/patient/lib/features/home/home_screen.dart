import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/cared_person.dart';
import '../../shared/measure_words.dart';
import '../../shared/medical_id.dart';
import '../../shared/research_fit.dart';
import '../../shared/visit_words.dart';
import 'home_controller.dart';
import 'widgets/dose_dial.dart';
import 'widgets/first_day.dart';
import 'widgets/read_row.dart';

/// What should I do now? The dial is the day's doses and its disc is the button. On the first day it is one thing: open the prescription of
/// today, or add a medicine. After that one next step at a time. It is about the person who is signed in: only an SOS of somebody they look
/// after comes in front.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, minute = ref.watch(nowProvider).minuteOfDay, unread = ref.watch(unreadProvider);
    final given = ref.watch(newPrescriptionProvider), isNew = ref.watch(isNewHereProvider);
    final sos = ref.watch(relativeSosProvider);
    return EmdPage(
      head: EmdBigHead(
        ref.watch(personProvider).value?.name.split(' ').first ?? '',
        over: minute < 720 ? w.homeMorning : (minute < 1020 ? w.homeAfternoon : w.homeEvening),
        trailing: EmdKey(
          EmdIcons.bell,
          label: unread == 0 ? w.homeNotifications : w.homeNewNotifications(unread),
          news: unread > 0,
          onPressed: () => context.open('notifications'),
        ),
      ),
      children: [
        if (sos.isNotEmpty) ...[EmdSlab(children: sos.map(SosRow.new).toList()), const Gap.group()],
        if (given != null && isNew) FirstPrescription(given) else ..._day(context, ref, given),
      ],
    );
  }

  List<Widget> _day(BuildContext context, WidgetRef ref, Visit? given) {
    final day = ref.watch(doseDayProvider), visit = ref.watch(nextVisitProvider), step = ref.watch(nextStepProvider);
    final readings = ref.watch(homeReadingsProvider), any = ref.watch(currentMedicinesProvider)?.isNotEmpty ?? false;
    final read = ref.watch(newReadProvider(context.say.locale)).value;
    final rows = [
      if (given != null) PrescriptionRow(given),
      if (visit != null) VisitRow(visit),
      if (read != null) ReadRow(read) else if (ref.watch(offersReadsProvider)) const ReadOffer(),
    ];
    return [
      AsyncView(
        day,
        onRetry: () => ref.invalidate(medicinesProvider),
        builder: (_, day) => DoseDial(day, any: any),
      ),
      if (rows.isNotEmpty) ...[EmdSlab(children: rows), const Gap.group()],
      if (step != null)
        NextStepRow(step)
      else if (any || readings.isNotEmpty)
        EmdRings([
          for (final m in readings)
            context.measureRing(m, onPressed: () => context.open('measure', {'id': m.measure.id})),
          RingItem(context.words.homeHealth, obj: Obj.heartmonitor, onPressed: () => context.open('track')),
        ]),
    ];
  }
}
