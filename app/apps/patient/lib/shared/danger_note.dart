import 'package:emd_core/emd_core.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// What to do now about a value beyond a published limit, and the signs that need 112. It names no illness.
///
/// For a clinician to confirm: every line. Where each comes from: `docs/findings/warning-limits.md`.
class DangerNote extends StatelessWidget {
  const DangerNote(this.measure, this.danger, {super.key});
  final Measure measure;
  final Danger danger;

  /// Which words fit: "sugarLow", "bpHigh", "oxygenUrgent".
  String get _what => switch (measure.id) {
    'breaths' => 'breaths',
    'glucose' || 'glucoseAfter' => 'sugar$_side',
    final id => '$id$_side',
  };
  String get _side => danger.urgent ? 'Urgent' : (danger.side == Side.low ? 'Low' : 'High');

  @override
  Widget build(BuildContext context) => EmdNote(
    danger.urgent ? null : context.words.dangerSigns(_what),
    title: context.words.dangerDo(_what),
    tone: Tone.bad,
    alert: true,
  );
}
