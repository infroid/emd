import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'insurance_controller.dart';
import 'widgets/claim_sheet.dart';
import 'widgets/claims_view.dart';
import 'widgets/start_claim.dart';

/// Where the claims stand. One that waits for the person is the hero, and its document the only filled button.
class ClaimsScreen extends ConsumerWidget {
  const ClaimsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, claims = ref.watch(claimsProvider), all = claims.value?.inOrder ?? const <Claim>[];
    final waiting = all.where((c) => c.asked != null).firstOrNull;
    final sum = all.startedIn(ref.watch(nowProvider).indiaDay.year).paise;
    final policies = ref.watch(insurancePoliciesProvider).value;
    final start = policies == null ? null : () => startClaim(context, ref, policies);
    return EmdPage(
      head: EmdHead(
        w.insuranceClaims,
        sub: sum == 0 ? null : w.insuranceClaimed(context.say.money(sum)),
        leading: const BackKey(),
        trailing: [if (waiting != null) EmdKey(EmdIcons.plusLg, label: w.insuranceStart, onPressed: start)],
      ),
      foot: claims.hasValue
          ? EmdFoot(
              children: [
                if (waiting != null)
                  EmdButton(w.insuranceUpload, onPressed: () => sendDocument(context, waiting))
                else
                  EmdButton(w.insuranceStart, onPressed: start),
              ],
            )
          : null,
      children: [
        AsyncView(
          claims,
          onRetry: () => ref.invalidate(claimsProvider),
          builder: (_, _) => ClaimsView(all, waiting: waiting),
        ),
      ],
    );
  }
}
