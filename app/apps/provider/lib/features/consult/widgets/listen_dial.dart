import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../consult_controller.dart';
import '../listening.dart';
import '../recorder.dart';

/// "2:14"
String clockOf(int seconds) => '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';

/// How long the visit was listened to, once round for each minute. The disc pauses it and goes on.
class ListenDial extends ConsumerWidget {
  const ListenDial(this.visit, this.ear, {super.key, required this.onPressed});
  final ClinicVisit visit;
  final Listening ear;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, seconds = visit.recordedSeconds + ear.unsentSeconds + ear.running;
    final can = ref.watch(recorderProvider) != null && visit.mayRecordAt(ref.watch(nowProvider));
    final state = ear.on
        ? w.consultListening
        : (ear.sending ? w.consultWriting : (seconds > 0 ? w.consultPaused : w.consultNotRecording));
    final act = ear.on ? w.consultPause : w.consultStart, free = can && !ear.sending;
    return Center(
      child: EmdDial.share(
        seconds % 60 / 60,
        size: 230,
        label: [state, clockOf(seconds), if (free) act].join(', '),
        onPressed: free ? onPressed : null,
        children: [DiscNumber(clockOf(seconds)), DiscSmall(state), if (free) DiscAction(act)],
      ),
    );
  }
}
