import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'emergency_line.dart';
import 'warning_words.dart';

/// Help first, above whatever a search finds for words that sound like danger. Nothing at all for any other words.
class WarningCall extends ConsumerWidget {
  const WarningCall(this.typed, {super.key});
  final String typed;

  /// Tele-MANAS, the free line of the Health Ministry for the mind, day and night.
  static const teleManas = '14416';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, warning = warningIn(typed), mind = warning == Warning.mind;
    if (warning == null) return const SizedBox();
    void call(String number) => ref.read(phoneToolsProvider).call(number);
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.slab, bottom: EmdSpace.slab),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdNote(
            mind ? w.warningMindDo : w.warningDo,
            title: mind ? w.warningMind : w.warningTitle,
            tone: Tone.bad,
            alert: true,
          ),
          const Gap(),
          EmdButtons([
            EmdButton.danger(
              mind ? w.warningCallMind : w.callNow,
              icon: EmdIcons.telephone,
              onPressed: () => call(mind ? teleManas : EmergencyLine.number),
            ),
            if (mind)
              EmdButton.secondary(w.callNow, onPressed: () => call(EmergencyLine.number))
            else
              EmdButton.secondary(w.emergencyRequest, onPressed: () => context.open('sos')),
          ]),
        ],
      ),
    );
  }
}
