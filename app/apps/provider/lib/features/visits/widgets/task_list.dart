import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/vitals.dart';
import '../visits_controller.dart';
import 'off_range_sheet.dart';
import 'order_sheets.dart';
import 'phone_order_sheet.dart';
import 'visit_words.dart';
import 'wound_sheet.dart';

/// What to do at this home. It opens once the nurse is there. Ordered work without an order stays shut.
class TaskList extends ConsumerStatefulWidget {
  const TaskList(this.visit, {super.key});
  final HomeVisit visit;

  @override
  ConsumerState<TaskList> createState() => _TaskListState();
}

class _TaskListState extends ConsumerState<TaskList> with Busy {
  HomeVisit get _visit => widget.visit;

  Future<void> _end(HomeTask t, {String? whyNot, String? note, bool picture = false}) async {
    final day = ref.read(homeDayProvider(context.carer).notifier);
    await attempt(() => day.end(_visit.id, t.work, whyNot: whyNot, note: note, picture: picture));
  }

  Future<void> _leaveOut(HomeTask t) async {
    final w = context.words;
    final why = await context.askOne(w.visitsWhyNot, homeReasons, say: w.visitsReason);
    if (why != null && mounted) await _end(t, whyNot: why);
  }

  /// What a doctor says on the phone opens the work at once.
  Future<void> _noOrder(HomeTask t) async {
    final next = await context.sheet<NoOrder>((_) => NoOrderSheet(t.work));
    if (next == null || !mounted) return;
    if (next == NoOrder.leaveOut) return _end(t, whyNot: 'order');
    final order = await context.sheet<HomeOrder>((_) => PhoneOrderSheet(_visit.id, t.work));
    if (order == null || !mounted) return;
    final day = ref.read(homeDayProvider(context.carer).notifier);
    if (await attempt(() => day.order(_visit.id, t.work, order)) && mounted) await _open(t.withOrder(order));
  }

  /// A value outside the range stays with the visit until it is written down who was told. The one from before is not lost.
  Future<void> _measure(HomeTask t) async {
    final v = _visit, off = await context.openFor<bool>('nuVitals', {'id': v.id, 'name': v.name, 'age': '${v.age}'});
    if (off == null || !mounted) return;
    final now = ref.read(vitalsProvider).value?[v.id], day = ref.read(homeDayProvider(context.carer).notifier);
    final said = off && now != null ? context.offSaid(now, v.age).join(', ') : null;
    final before = t.off == null ? null : context.words.visitsFirstValue(t.off!);
    final danger = now?.fresh.entries.any((e) => e.key.alarm(e.value, v.age)) ?? false;
    final done = await attempt(() => day.end(v.id, t.work, note: before, off: said, danger: danger));
    if (done && said != null && mounted) await _tell(t.ended(note: before, off: said, danger: danger));
  }

  Future<void> _tell(HomeTask t) async {
    final again = await context.sheet<bool>((_) => OffRangeSheet(_visit.id, t));
    if ((again ?? false) && mounted) await _measure(t);
  }

  Future<void> _open(HomeTask t) async {
    final v = _visit;
    if (t.untold) return _tell(t);
    if (t.blocked) return _noOrder(t);
    switch (t.work) {
      case HomeWork.vitals:
        await _measure(t);
      case HomeWork.injection || HomeWork.drip || HomeWork.sample:
        final given = await context.sheet<bool>((_) => OrderSheet(v, t));
        if (given == null || !mounted) return;
        given ? await _end(t) : await _leaveOut(t);
      case HomeWork.dressing:
        final wound = await context.sheet<Wound>((_) => const WoundSheet());
        if (wound == null || !mounted) return;
        wound.note == null ? await _leaveOut(t) : await _end(t, note: wound.note, picture: wound.picture);
      case HomeWork.check:
        final done = await context.askOne(context.words.visitsTask(t.work.name), const [
          true,
          false,
        ], say: (done) => done ? context.words.done : context.words.visitsLeaveOut);
        if (done == null || !mounted) return;
        done ? await _end(t) : await _leaveOut(t);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, there = _visit.step == HomeStep.there;
    return EmdSlab(
      children: [
        for (final t in _visit.tasks)
          EmdRow(
            w.visitsTask(t.work.name),
            obj: t.work.obj,
            sub: t.whyNot != null
                ? w.visitsReason(t.whyNot!)
                : t.untold
                ? '${t.off}. ${w.visitsTellDoctor}'
                : t.blocked
                ? w.visitsNoOrder
                : [?context.taskNote(t) ?? t.order?.what, if (t.picture) w.visitsPictureTaken].join(' '),
            subTone: t.untold
                ? Tone.bad
                : t.blocked || t.whyNot != null
                ? Tone.warn
                : Tone.muted,
            end: t.done && !t.untold ? const EmdTick(on: true) : null,
            onPressed: there && t.open && !busy ? () => _open(t) : null,
          ),
      ],
    );
  }
}
