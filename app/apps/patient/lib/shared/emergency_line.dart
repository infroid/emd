import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// "In an emergency, call 112", for a page that somebody in danger may open. A tap opens the dialler with the number.
class EmergencyLine extends ConsumerWidget {
  const EmergencyLine({super.key});
  static const number = '112';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final line = context.words.call112, parts = line.split(number);
    return Pressable(
      onPressed: () => ref.read(phoneToolsProvider).call(number),
      label: line,
      builder: (context, _) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: EmdSpace.target),
        child: Center(
          heightFactor: 1,
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              Words(parts.first),
              const Words(number, tone: Tone.bad, strong: true),
              if (parts.last.isNotEmpty) Words(parts.last),
            ],
          ),
        ),
      ),
    );
  }
}
