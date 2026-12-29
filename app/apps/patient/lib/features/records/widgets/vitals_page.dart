import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/record_words.dart';
import '../records_controller.dart';

/// The wellness records: what the person measured, each with its last value and its line.
class VitalsPage extends ConsumerWidget {
  const VitalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, vitals = ref.watch(vitalsProvider);
    return EmdPage(
      head: EmdHead(context.categoryName(RecordCategoryId.vitals), leading: const BackKey()),
      foot: vitals.isEmpty
          ? null
          : EmdFoot(
              children: [
                EmdButton.secondary(w.recordsLog, icon: EmdIcons.plusLg, onPressed: () => context.open('track')),
              ],
            ),
      children: [
        if (vitals.isEmpty)
          EmdEmpty(
            w.recordsNoReadings,
            obj: Obj.heartmonitor,
            words: w.recordsNoReadingsWords,
            action: w.recordsLog,
            onAction: () => context.open('track'),
          )
        else
          EmdSlab(children: [for (final m in vitals) _row(context, m)]),
      ],
    );
  }

  Widget _row(BuildContext context, MeasureNow m) {
    final value = '${context.valueOf(m.measure, m.last!)} ${m.measure.unit}'.trim(), off = m.off;
    return EmdRow(
      context.nameOf(m.measure),
      obj: measureObj(m.measure),
      sub: [value, if (off) context.remarkOn(m)].join(', '),
      subTone: off ? Tone.warn : Tone.muted,
      end: EmdSpark(
        [for (final r in m.readings.reversed.take(12).toList().reversed) r.value.toDouble()],
        lo: m.target?.low?.toDouble(),
        hi: m.target?.high?.toDouble(),
      ),
      say: context.sayMeasure(m),
      onPressed: () => context.open('measure', {'id': m.measure.id}),
    );
  }
}
