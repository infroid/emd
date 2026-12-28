import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/visit_words.dart';
import '../plan_controller.dart';
import 'plan_words.dart';

/// One measure with its switch.
class PlanRow extends ConsumerWidget {
  const PlanRow(this.measure, {super.key});
  final Measure measure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(planItemProvider(measure.id)), name = context.nameOf(measure);
    return EmdRow(
      name,
      obj: measureObj(measure),
      sub: item == null ? null : context.rhythmOf(item, ref.watch(planReminderProvider(measure.id))),
      end: EmdSwitch(
        on: item?.on ?? false,
        label: name,
        onChanged: (on) => _track(context, ref.read(planKeeper), measure, on: on, doctor: item?.askedBy),
      ),
    );
  }
}

/// Measures as keys that stay down while they are tracked, with when under each.
class PlanKeys extends ConsumerWidget {
  const PlanKeys(this.items, {super.key});
  final List<TrackItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdKeys.big([
    for (final (t, m) in items.map((t) => (t, measureOf(t.measure))))
      KeyItem(
        context.nameOf(m),
        obj: measureObj(m),
        on: t.on,
        sub: context.rhythmOf(t, ref.watch(planReminderProvider(t.measure))),
        onPressed: () => _track(context, ref.read(planKeeper), m, on: !t.on),
      ),
  ]);
}

/// Switches it, and says what the switch alone does not do: tell the doctor, or ring.
void _track(BuildContext context, PlanKeeper keeper, Measure m, {required bool on, String? doctor}) {
  final w = context.words, name = context.nameOf(m);
  keeper.track(m, on: on);
  if (!on && doctor != null) {
    context.toast(w.trackTellDoctor(shortName(doctor)), kind: ToastKind.news);
  } else if (on && keeper.canRemind(m)) {
    context.toast(
      w.trackAdded(name),
      action: w.trackRemind,
      onAction: () async {
        if (!context.mounted) return;
        final minute = await context.askTime(name, start: 8 * 60);
        if (minute == null) return;
        keeper.remind(m, minute);
        if (context.mounted) context.toast(w.trackRemindAt(context.say.clock(minute)));
      },
    );
  }
}
