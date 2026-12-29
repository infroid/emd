import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import '../../shared/medicine_words.dart';
import '../../shared/older.dart';
import '../../shared/things.dart';
import '../../shared/visit_words.dart';
import 'home_controller.dart';
import 'when.dart';

/// What happened lately, day by day: what the server knows, and the readings that only this phone has.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, events = ref.watch(activityProvider);
    return EmdPage(
      head: EmdHead(w.homeActivity, leading: const BackKey()),
      foot: EmdFoot(
        children: [EmdButton.secondary(w.homeWhoSaw, icon: EmdIcons.eye, onPressed: () => context.open('accessLog'))],
      ),
      children: [
        AsyncView(events, onRetry: () => ref.invalidate(activityProvider), builder: (_, page) => _Events(page)),
      ],
    );
  }
}

/// A line of the list, wherever it comes from.
typedef _Line = ({DateTime at, Obj obj, String title, VoidCallback? open});

class _Events extends ConsumerWidget {
  const _Events(this.page);
  final Paged<ActivityEvent> page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words,
        lines = [
          ...page.items.map((e) => _event(context, ref, e)),
          for (final day in ref.watch(loggedLatelyProvider)) _readings(context, day),
        ]..sort((a, b) => b.at.compareTo(a.at));
    if (lines.isEmpty) return EmdEmpty(w.homeNoActivity, obj: Obj.clock);
    final today = context.say.now.indiaDay, days = <String, List<_Line>>{};
    for (final line in lines) {
      final ago = today.since(line.at.indiaDay);
      days.putIfAbsent(ago == 0 ? w.today : (ago == 1 ? w.yesterday : w.homeEarlier), () => []).add(line);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, MapEntry(key: day, value: lines)) in days.entries.indexed) ...[
          EmdSection(day, first: i == 0),
          EmdSlab(children: [for (final line in lines) _row(context, line, dated: day == w.homeEarlier)]),
        ],
        if (page.next != null) Older(() => ref.read(activityProvider.notifier).more()),
      ],
    );
  }

  Widget _row(BuildContext context, _Line line, {required bool dated}) => EmdRow(
    line.title,
    obj: line.obj,
    when: dated ? context.dayShort(line.at.indiaDay) : context.say.time(line.at),
    onPressed: line.open,
  );

  _Line _event(BuildContext context, WidgetRef ref, ActivityEvent e) {
    final w = context.words, name = e.about?.name ?? '', visit = e.startsAt;
    final (obj, title) = switch (e.kind) {
      ActivityKind.recordAdded => (Obj.lab, w.homeEventAdded(name)),
      ActivityKind.recordFetched => (Obj.records, w.homeEventFetched(name)),
      ActivityKind.recordsShared => (Obj.share, w.homeEventShared(shortName(e.who ?? ''))),
      ActivityKind.refillRequested => (_pictureOf(ref, e.medicine), w.homeEventRefill(e.medicine ?? '')),
      ActivityKind.visitConfirmed => (
        Obj.calendar,
        visit == null ? w.homeEventVisit : w.homeEventVisitOn(context.say.date(visit.indiaDay)),
      ),
      ActivityKind.emergencyTest => (Obj.bell, w.homeEventTest),
      ActivityKind.recordsSynced => (Obj.records, w.homeEventSynced),
    };
    final about = e.about;
    return (at: e.at, obj: obj, title: title, open: about == null ? null : () => context.openThing(about));
  }

  /// The medicine as it looks in the hand, when it is in the person's list.
  Obj _pictureOf(WidgetRef ref, String? medicine) =>
      ref.watch(medicinesProvider).value?.where((m) => m.name == medicine).firstOrNull?.obj ?? Obj.pillbottle;

  /// One line for a day, however much was measured.
  _Line _readings(BuildContext context, List<Reading> day) {
    final m = measureOf(day.first.measure), one = day.length == 1;
    return (
      at: day.first.at,
      obj: one ? measureObj(m) : Obj.heartmonitor,
      title: one
          ? '${context.nameOf(m)} ${context.valueOf(m, day.first)}'
          : context.words.homeEventReadings(day.length),
      open: () => one ? context.open('measure', {'id': m.id}) : context.open('track'),
    );
  }
}
