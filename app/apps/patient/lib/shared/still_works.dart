import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'emergency_line.dart';

/// What opens without a connection, under a page that needs one. Only what the phone really has: nothing of a person who is not signed in,
/// or who keeps no copies here.
class StillWorks extends ConsumerWidget {
  const StillWorks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final copies = ref.watch(sessionProvider) != null && ref.watch(phoneSettingsProvider.select((s) => s.keepsCopies));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.worksOffline),
        EmdKeys.big([
          if (copies) ...[
            KeyItem(w.worksOfflineMedicines, obj: Obj.pillbottle, onPressed: () => context.open('rx')),
            KeyItem(w.worksOfflineMedicalId, obj: Obj.idcard, onPressed: () => context.open('medical')),
          ],
          KeyItem(
            w.worksOfflineCall,
            obj: Obj.phone,
            onPressed: () => ref.read(phoneToolsProvider).call(EmergencyLine.number),
          ),
        ]),
      ],
    );
  }
}
