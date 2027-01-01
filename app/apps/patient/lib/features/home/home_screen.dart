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
import '../../shared/next_visit.dart';
import '../../shared/open_steps.dart';
import '../../shared/research_fit.dart';
import '../../shared/visit_words.dart';
import 'home_controller.dart';
import 'widgets/dose_now.dart';
import 'widgets/first_day.dart';
import 'widgets/home_body.dart';
import 'widgets/read_row.dart';

/// How am I, and what should I do now? The own body stands large in the middle, with one key beside each side of the head: "Your health",
/// which lights up as soon as one value needs a look, and "To do". Under it the dose that is due, then the next visit and the read of the
/// day. Single readings are not on Home. On the first day it is one thing: open the prescription of today, or add a medicine. After that one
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            EmdKey(EmdIcons.search, label: w.homeSearch, onPressed: () => context.open('search')),
            EmdKey(
              EmdIcons.bell,
              label: unread == 0 ? w.homeNotifications : w.homeNewNotifications(unread),
              news: unread > 0,
              onPressed: () => context.open('notifications'),
            ),
          ],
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
    final any = ref.watch(currentMedicinesProvider)?.isNotEmpty ?? false;
    final read = ref.watch(newReadProvider(context.say.locale)).value;
    final rows = [
      if (given != null) PrescriptionRow(given),
      if (visit != null) VisitRow(visit),
      if (read != null) ReadRow(read) else if (ref.watch(offersReadsProvider)) const ReadOffer(),
    ];
    final shows = step == null && (any || ref.watch(anyReadingProvider));
    final health = shows ? _health(context, ref) : null, todo = shows ? _todo(context, ref) : null;
    final beside = HomeBody.hasRoom(context), red = health?.alert == Tone.bad;
    final below = beside || health == null ? null : EmdRings([health, ?todo], columns: 2, size: 72);
    return [
      HomeBody(left: beside ? health : null, right: beside ? todo : null),
      const Gap.s(),
      // what cannot wait never stands below the first view
      if (below != null && red) ...[below, const Gap.group()],
      AsyncView(
        day,
        part: true,
        rows: 1,
        onRetry: () => ref.invalidate(medicinesProvider),
        builder: (_, day) => day.plan.isEmpty && !any ? const FirstMedicine() : DoseNow(day),
      ),
      if (below != null && !red) ...[const Gap.slab(), below],
      if (rows.isNotEmpty) ...[const Gap(), EmdSlab(children: rows)],
      if (step != null) ...[const Gap.group(), NextStepRow(step)],
    ];
  }

  /// To all readings. It lights up when one needs a look, and says how many. What cannot wait is named.
  RingItem _health(BuildContext context, WidgetRef ref) {
    final w = context.words, look = ref.watch(needLookProvider), danger = look.firstOrNull?.danger;
    final sub = look.isEmpty
        ? null
        : danger == null
        ? w.homeLooks(look.length)
        : w.homeDanger(context.nameOf(look.first.measure), danger.side.name);
    return RingItem(
      w.homeHealth,
      obj: Obj.heartmonitor,
      alert: look.isEmpty ? null : (danger == null ? Tone.warn : Tone.bad),
      sub: sub,
      say: [w.homeHealth, ?sub].join(', '),
      onPressed: () => context.open('track'),
    );
  }

  /// To what is left to do, as long as there is something.
  RingItem? _todo(BuildContext context, WidgetRef ref) {
    final w = context.words, n = ref.watch(openStepsProvider).length;
    return n == 0
        ? null
        : RingItem(w.homeTodo, number: '$n', say: w.homeSayTodo(n), onPressed: () => context.open('todo'));
  }
}
