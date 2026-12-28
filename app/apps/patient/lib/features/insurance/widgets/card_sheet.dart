import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The card, to hold up at a counter.
class CardSheet extends ConsumerWidget {
  const CardSheet(this.policy, {super.key});
  final InsurancePolicy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = policy;
    return EmdSheet(
      title: p.plan,
      sub: p.insurer,
      foot: [
        if (p.card case final card?)
          EmdButton.secondary(
            w.insuranceDownload,
            icon: EmdIcons.download,
            onPressed: () => ref.read(phoneToolsProvider).handOver(card.url),
          )
        else
          EmdButton.secondary(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        EmdSlab.pad(
          tone: SlabTone.violet,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: EmdSpace.s,
                    children: [
                      Words.head(p.memberName),
                      Semantics(
                        label: '${w.insuranceMember} ${p.memberNumber}',
                        excludeSemantics: true,
                        child: Words.code(p.memberNumber),
                      ),
                      if (p.groupNumber case final group?) Words.small(w.insuranceGroup(group)),
                    ],
                  ),
                ),
                const EmdObject(Obj.insurance, size: 64),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
