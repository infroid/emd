import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/card_sheet.dart';
import 'widgets/policy_view.dart';

/// What is left of the cover, and what the person needs at a counter: the card and the cashless hospitals.
class InsuranceScreen extends ConsumerStatefulWidget {
  const InsuranceScreen({super.key});

  @override
  ConsumerState<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends ConsumerState<InsuranceScreen> {
  /// For somebody with more than one policy. Null: the first.
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    final w = context.words, policies = ref.watch(insurancePoliciesProvider), all = policies.value ?? const [];
    final policy = all.where((p) => p.id == _chosen).firstOrNull ?? all.firstOrNull;
    return EmdPage(
      head: EmdHead(w.insuranceTitle, sub: policy?.insurer, leading: const BackKey()),
      foot: policy == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(w.insuranceShowCard, onPressed: () => context.sheet<void>((_) => CardSheet(policy))),
              ],
            ),
      children: [
        AsyncView(
          policies,
          onRetry: () => ref.invalidate(insurancePoliciesProvider),
          builder: (_, _) => policy == null
              ? EmdEmpty(
                  w.insuranceNone,
                  obj: Obj.insurance,
                  words: w.insuranceNoneDo,
                  action: w.insuranceAskUs,
                  onAction: () => context.open('supportChat'),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (all.length > 1) ...[_choice(w, all, policy), const Gap()],
                    PolicyView(policy),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _choice(AppWords w, List<InsurancePolicy> all, InsurancePolicy policy) => EmdPills<String>(
    label: w.insurancePolicy,
    options: [for (final p in all) (p.id, p.plan)],
    chosen: {policy.id},
    onChanged: (id) => setState(() => _chosen = id),
  );
}
