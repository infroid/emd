import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Opens the dialler with 112. It needs no connection, and it is never switched off.
class Call112 extends ConsumerWidget {
  const Call112({super.key}) : filled = true;
  const Call112.quiet({super.key}) : filled = false;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.words.emergencyCall112;
    void call() => ref.read(phoneToolsProvider).call('112');
    return filled
        ? EmdButton.danger(words, icon: EmdIcons.telephone, onPressed: call)
        : EmdButton.secondary(words, icon: EmdIcons.telephone, red: true, onPressed: call);
  }
}

/// The two numbers to call from the SOS page: 112 for everything, and the ambulance. With large letters one stands under the other.
class CallKeys extends ConsumerWidget {
  const CallKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, call = ref.read(phoneToolsProvider).call;
    // 108 is not the ambulance in every state. For a lawyer to confirm.
    final keys = [
      EmdButton.secondary(
        w.emergencyDial112,
        icon: EmdIcons.telephone,
        red: true,
        label: w.emergencyCall112,
        onPressed: () => call('112'),
      ),
      EmdButton.secondary(
        w.emergencyCallAmbulance,
        icon: EmdIcons.telephone,
        label: w.emergencySayAmbulance,
        onPressed: () => call('108'),
      ),
    ];
    return MediaQuery.textScalerOf(context).scale(1) < 1.4
        ? EmdButtons(keys)
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: EmdSpace.s, children: keys);
  }
}
