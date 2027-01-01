import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'reports.dart';

extension DangerWords on BuildContext {
  /// "Potassium 6.2, not answered yet".
  String notAnswered(NewReport r) => words.reportNotAnswered(r.danger!.name, say.number(r.danger!.value, decimals: 1));
}

extension OpenDangers on List<NewReport> {
  /// The dangerous report of this patient that no doctor has answered.
  NewReport? dangerOf(String? person) => where((r) => r.person == person && r.urgent && r.open).firstOrNull;
}

/// A dangerous value of one patient, until a doctor has written what was done. It stands on every page about this patient where something
/// is decided. Without one there is nothing here. What it should stop, beside being seen, is for a clinician to confirm.
class DangerLine extends ConsumerWidget {
  const DangerLine(this.person, {super.key});

  /// The id of the patient. Null: nobody knows yet who it is.
  final String? person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = (ref.watch(reportsProvider).value ?? const <NewReport>[]).dangerOf(person);
    if (r == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: EmdSpace.gap),
      child: EmdNote(
        null,
        title: context.notAnswered(r),
        tone: Tone.bad,
        action: context.words.reportAnswer,
        onAction: () => context.open('dxDanger', {'id': r.id}),
      ),
    );
  }
}
