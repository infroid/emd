import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/log_measure.dart';
import '../../../shared/measure_words.dart';
import 'source_words.dart';

/// The last values with their times, the newest first. A wrong one that was typed or measured by hand can be corrected or taken back.
class ReadingsSheet extends ConsumerWidget {
  const ReadingsSheet(this.measure, {super.key});
  final Measure measure;

  static const _count = 30;

  /// What a watch or the phone counted would come back, and what came with a record belongs to that record.
  static bool canRemove(Reading r) =>
      r.recordId == null && !const {Source.watch, Source.phone, Source.lab}.contains(r.source);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, last = ref.watch(measureProvider(measure.id)).recent(_count).reversed.toList();
    return EmdSheet(
      title: w.trackReadings(measure.shape.name),
      sub: last.any(canRemove) ? w.trackWrong : null,
      children: [
        if (last.isEmpty)
          EmdEmpty(context.neverOf(measure), obj: measureObj(measure))
        else
          EmdSlab(children: [for (final r in last) _row(context, ref, r)]),
      ],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, Reading r) {
    final event = measure.shape == Shape.event, value = context.fullOf(measure, r);
    return EmdRow(
      value,
      sub: [if (!event) _when(context, r), context.sourceOf(r.source)].join(', '),
      end: canRemove(r) ? Ic(event ? EmdIcons.trash : EmdIcons.pencil) : null,
      acts: canRemove(r),
      say: canRemove(r) ? null : '$value, ${_when(context, r)}',
      onPressed: canRemove(r) ? () => _change(context, ref, r) : null,
    );
  }

  String _when(BuildContext context, Reading r) =>
      measure.fromLab || measure.onceADay ? context.say.day(r.at) : context.say.dayTime(r.at);

  /// A day that is wrong can only go.
  Future<void> _change(BuildContext context, WidgetRef ref, Reading r) async {
    if (measure.shape != Shape.event) return changeReading(context, measure, r);
    final w = context.words, readings = ref.read(readingsProvider.notifier);
    final sure = await context.sure(
      w.trackRemoveAsk(context.fullOf(measure, r)),
      sub: _when(context, r),
      action: w.logRemove,
    );
    if (!sure || !context.mounted) return;
    context.toast(w.logRemoved(context.nameOf(measure)), action: w.logUndo, onAction: readings.remove(r));
  }
}
