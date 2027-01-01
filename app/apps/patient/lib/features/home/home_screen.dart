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
import '../../shared/open_steps.dart';
import '../../shared/research_fit.dart';
import '../../shared/visit_words.dart';
import 'home_controller.dart';
import 'widgets/dose_now.dart';
import 'widgets/first_day.dart';
import 'widgets/home_body.dart';
import 'widgets/read_row.dart';

/// How am I, and what should I do now? The own body stands in the middle with the readings beside it. Under it the dose that is due, then the
/// next visit and the read of the day. On the first day it is one thing: open the prescription of today, or add a medicine. After that one
/// next step at a time. It is about the person who is signed in: only an SOS of somebody they look after comes in front.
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
    final rings = [
      for (final m in readings) context.measureRing(m, onPressed: () => context.open('measure', {'id': m.measure.id})),
    ];
    final ways = step == null && (any || rings.isNotEmpty) ? _ways(context, ref) : const <RingItem>[];
    final beside = HomeBody.hasRoom(context), below = beside ? [...rings.skip(2)] : [...rings, ...ways];
    return [
      HomeBody(left: beside ? [...rings.take(2)] : const [], right: beside ? ways : const []),
      const Gap(),
      AsyncView(
        day,
        part: true,
        rows: 1,
        onRetry: () => ref.invalidate(medicinesProvider),
        builder: (_, day) => day.plan.isEmpty && !any ? const FirstMedicine() : DoseNow(day),
      ),
      if (rows.isNotEmpty) ...[const Gap.slab(), EmdSlab(children: rows)],
      if (below.isNotEmpty) ...[const Gap.group(), EmdRings(below)],
      if (step != null) ...[const Gap.group(), NextStepRow(step)],
    ];
  }

  /// To all readings, and to what is left to do as long as there is something.
  List<RingItem> _ways(BuildContext context, WidgetRef ref) {
    final w = context.words, todo = ref.watch(openStepsProvider).length;
    return [
      RingItem(w.homeHealth, obj: Obj.heartmonitor, onPressed: () => context.open('track')),
      if (todo > 0)
        RingItem(w.homeTodo, number: '$todo', say: w.homeSayTodo(todo), onPressed: () => context.open('todo')),
    ];
  }
}
