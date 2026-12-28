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
      end: EmdSwitch(on: item?.on ?? false, label: name, onChanged: (on) => _switch(context, ref, item, on)),
    );
  }

  void _switch(BuildContext context, WidgetRef ref, TrackItem? item, bool on) {
    ref.read(planKeeper).track(measure, on: on);
    final doctor = item?.askedBy;
    // nobody tells the doctor
    if (!on && doctor != null) context.toast(context.words.trackTellDoctor(shortName(doctor)));
  }
}

/// Measures as keys that stay down while they are tracked. [timed] writes when under each.
class PlanKeys extends ConsumerWidget {
  const PlanKeys(this.items, {super.key, this.timed = false});
  final List<TrackItem> items;
  final bool timed;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdKeys.big([
    for (final t in items)
      KeyItem(
        context.nameOf(measureOf(t.measure)),
        obj: measureObj(measureOf(t.measure)),
        on: t.on,
        sub: timed && t.on ? context.rhythmOf(t, ref.watch(planReminderProvider(t.measure))) : null,
        onPressed: () => ref.read(planKeeper).track(measureOf(t.measure), on: !t.on),
      ),
  ]);
}
