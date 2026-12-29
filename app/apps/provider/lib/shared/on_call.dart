import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'patient_words.dart';
import 'sample_desk.dart';

/// The doctor who comes when nobody else is in the house, from and until when in minutes since midnight.
typedef OnCall = ({String name, int from, int to});

final onCallProvider = AsyncNotifierProvider<OnCallKeeper, OnCall?>(OnCallKeeper.new);

class OnCallKeeper extends SampleDesk<OnCall?> {
  @override
  OnCall? filled() => (name: 'Dr. Vivek Rao', from: 20 * 60, to: 8 * 60);
  @override
  OnCall? empty() => null;
}

/// "On call tonight": who, until when, and a key to call them. Nothing when nobody is named.
class OnCallRow extends ConsumerWidget {
  const OnCallRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(onCallProvider).value, w = context.words;
    if (c == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.gap),
      child: EmdSlab(
        children: [
          EmdRow(
            c.name,
            lead: PatientFace(c.name),
            sub: w.onCallTonight,
            end: EmdKey(
              EmdIcons.telephone,
              label: '${w.callVerb} ${c.name}',
              onPressed: () => context.toast(w.onCallRings(c.name)),
            ),
          ),
        ],
      ),
    );
  }
}
