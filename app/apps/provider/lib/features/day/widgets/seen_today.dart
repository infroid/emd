import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/signed_rx.dart';

/// Who was seen today, to open a signed prescription again: to read it, print it or put it right.
class SeenToday extends ConsumerWidget {
  const SeenToday({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, today = context.say.now.indiaDay;
    final seen = [
      for (final rx in ref.watch(signedRxProvider).value ?? const <SignedRx>[])
        if (rx.signedAt.indiaDay == today) rx,
    ]..sort((a, b) => b.signedAt.compareTo(a.signedAt));
    if (seen.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.gap),
      child: EmdSlab(
        children: [
          EmdRow(
            w.seenToday,
            obj: Obj.tick,
            value: '${seen.length}',
            onPressed: () => context.sheet<void>((_) => _SeenSheet(seen)),
          ),
        ],
      ),
    );
  }
}

class _SeenSheet extends StatelessWidget {
  const _SeenSheet(this.seen);
  final List<SignedRx> seen;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.seenToday,
    children: [
      EmdSlab(
        children: [
          for (final rx in seen)
            EmdRow(
              [context.patientName(rx.name), if (rx.age != null) '${rx.age}'].join(', '),
              lead: PatientFace(rx.name),
              sub: rx.what,
              when: context.say.time(rx.signedAt),
              onPressed: () {
                context
                  ..closeSheet<void>()
                  ..open('dxSigned', {'id': rx.id});
              },
            ),
        ],
      ),
    ],
  );
}
