import 'dart:math' as math;

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';

/// One value of a lab report as the lab printed it, with the lab's own range and word.
class LabLine extends StatelessWidget {
  const LabLine(this.value, {super.key});
  final LabValue value;

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = value, number = num.tryParse(v.value ?? '')?.toDouble();
    final unchecked = v.entry == LabValueEntry.notChecked, quiet = quietFlags.contains(v.flag), range = v.rangeText;
    final entry = unchecked ? null : entryWords(context, v.entry);
    return EmdLab(
      name: v.name,
      value: v.value ?? w.recordsBlank,
      unit: v.value == null ? null : v.unit,
      flag: unchecked ? w.recordsNotChecked : (quiet ? null : context.flagWord(v.flag)),
      tone: quiet ? Tone.muted : flagTone(v.flag),
      range: number == null || (v.rangeLow == null && v.rangeHigh == null) ? null : _range(context, number),
      note: [if (range != null) w.recordsLabRange(range), ?entry].join(', ').orNull,
    );
  }

  /// The paper has a range but no ends for the drawing, so there is as much room on each side as it takes to see the mark.
  EmdRange _range(BuildContext context, double at) {
    final w = context.words, lo = value.rangeLow?.toDouble(), hi = value.rangeHigh?.toDouble();
    final span = lo != null && hi != null ? hi - lo : (hi ?? lo!);
    final min = lo == null || hi == null ? 0.0 : math.max(0, math.min(lo - span / 2, at - span / 4)).toDouble();
    final max = math.max((hi ?? lo!) + span / 2, at + span / 4);
    String write(double v) => context.say.number(v, decimals: 2);
    return EmdRange(
      value: at,
      min: min,
      max: max,
      lo: lo,
      hi: hi,
      marks: write,
      label: lo != null && hi != null
          ? w.recordsSayRange(write(lo), write(hi))
          : (hi != null ? w.recordsSayUpTo(write(hi)) : w.recordsSayFrom(write(lo!))),
    );
  }
}

/// Who wrote the value, when it was not the lab.
String? entryWords(BuildContext context, LabValueEntry? entry) => switch (entry) {
  LabValueEntry.correctedByYou => context.words.recordsCorrected,
  LabValueEntry.leftBlank => context.words.recordsLeftBlank,
  LabValueEntry.notChecked => context.words.recordsNotChecked,
  LabValueEntry.asReported || null => null,
};

extension on String {
  String? get orNull => isEmpty ? null : this;
}
