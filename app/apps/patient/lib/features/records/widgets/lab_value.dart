import 'dart:math' as math;

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';

/// One value of a lab report as the lab printed it, with the lab's own range and word.
extension LabValueWords on BuildContext {
  /// The lab's range: "up to 150". Null when the paper has none.
  String? labRange(LabValue v) {
    String write(double n) => say.number(n, decimals: 2);
    return switch ((v.rangeLow?.toDouble(), v.rangeHigh?.toDouble())) {
      (final low?, final high?) => words.targetBetween(write(low), write(high)),
      (null, final high?) => words.targetUpTo(write(high)),
      (final low?, null) => words.targetFrom(write(low)),
      _ => null,
    };
  }

  /// The range in signs, as labs print it: "≤ 150".
  String? _labSigns(LabValue v) {
    String write(double n) => say.number(n, decimals: 2);
    return switch ((v.rangeLow?.toDouble(), v.rangeHigh?.toDouble())) {
      (final low?, final high?) => '${write(low)}–${write(high)}',
      (null, final high?) => '≤ ${write(high)}',
      (final low?, null) => '≥ ${write(low)}',
      _ => null,
    };
  }

  /// What there is to look at: "Borderline", "Not checked". Null when nothing is.
  String? labRemark(LabValue v) {
    if (v.entry == LabValueEntry.notChecked) return words.recordsNotChecked;
    final own = entryWords(this, v.entry), flag = quietFlags.contains(v.flag) ? null : flagWord(v.flag);
    return flag == null && own == null ? null : [?flag, ?own].join(', ');
  }

  RingPart labTone(LabValue v) => switch (flagTone(v.flag)) {
    _ when v.entry == LabValueEntry.notChecked => RingPart.watch,
    Tone.bad => RingPart.late,
    Tone.warn => RingPart.watch,
    Tone.muted => RingPart.todo,
    _ => RingPart.done,
  };

  String sayLab(LabValue v) => [
    v.name,
    '${v.value ?? words.recordsBlank} ${v.value == null ? '' : v.unit ?? ''}'.trim(),
    ?labRemark(v),
    if (labRange(v) case final range?) words.recordsLabRange(range),
  ].join(', ');

  RingItem labRing(LabValue v) {
    final value = v.value ?? words.recordsBlank, long = value.length > 7;
    return RingItem(
      v.name,
      number: long ? null : value,
      unit: long || v.value == null ? null : v.unit,
      obj: long ? Obj.lab : null,
      fill: labGauge(v),
      tone: labTone(v),
      under: long ? value : _labSigns(v),
      sub: labRemark(v),
      say: sayLab(v),
    );
  }
}

/// The place of the value on a scale with the lab's range marked. The paper gives no ends, so there is as much room on each side as it
/// takes to see the value. Null for words, and without a range.
RingGauge? labGauge(LabValue v) {
  final at = num.tryParse(v.value ?? '')?.toDouble(), lo = v.rangeLow?.toDouble(), hi = v.rangeHigh?.toDouble();
  if (at == null || lo == null && hi == null) return null;
  final span = lo != null && hi != null ? hi - lo : (hi ?? lo!);
  final min = lo == null || hi == null ? 0.0 : math.max(0, math.min(lo - span / 2, at - span / 4)).toDouble();
  return RingGauge(at, min: min, max: math.max((hi ?? lo!) + span / 2, at + span / 4), lo: lo, hi: hi);
}

/// Who wrote the value, when it was not the lab.
String? entryWords(BuildContext context, LabValueEntry? entry) => switch (entry) {
  LabValueEntry.correctedByYou => context.words.recordsCorrected,
  LabValueEntry.leftBlank => context.words.recordsLeftBlank,
  LabValueEntry.notChecked => context.words.recordsNotChecked,
  LabValueEntry.asReported || null => null,
};
