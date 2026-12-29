import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../visits_controller.dart';
import 'order_sheets.dart';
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

  Future<void> _open(HomeTask t) async {
    final v = _visit;
    if (t.blocked) {
      final leave = await context.sheet<bool>((_) => NoOrderSheet(t.work));
      if (leave ?? false) await _end(t, whyNot: 'order');
      return;
    }
    switch (t.work) {
      case HomeWork.vitals:
        final off = await context.openFor<bool>('nuVitals', {'id': v.id, 'name': v.name});
        if (off == null || !mounted) return;
        await _end(t);
        if (off && mounted) await context.sheet<void>((_) => const OffRangeSheet());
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
                : t.blocked
                ? w.visitsNoOrder
                : t.note == null
                ? t.order?.what
                : [t.note, if (t.picture) w.visitsPictureTaken].join(' '),
            subTone: t.blocked || t.whyNot != null ? Tone.warn : Tone.muted,
            end: t.done ? const EmdTick(on: true) : null,
            onPressed: there && t.open && !busy ? () => _open(t) : null,
          ),
      ],
    );
  }
}

/// A value outside the usual range: the doctor hears of it before the nurse leaves. For a clinician to confirm.
class OffRangeSheet extends ConsumerWidget {
  const OffRangeSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, phone = ref.read(phoneToolsProvider);
    return EmdSheet(
      title: w.visitsOffRange,
      foot: [
        EmdButton(w.visitsCallDoctor, icon: EmdIcons.telephone, onPressed: () => phone.call('+91 90000 00001')),
        EmdButton.secondary(w.visitsCall112, red: true, onPressed: () => phone.call('112')),
      ],
      children: [
        const Center(child: EmdObject(Obj.heartmonitor, size: 92)),
        const Gap(),
        Words.small(w.visitsOffWhat, center: true),
      ],
    );
  }
}
