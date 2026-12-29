import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/claims.dart';
import 'widgets/claim_view.dart';

class BlClaimScreen extends ConsumerWidget {
  const BlClaimScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.billingClaim,
    value: ref.watch(claimsProvider),
    retry: () => ref.invalidate(claimsProvider),
    panes: (context, _) => [
      Pane([ClaimView(id)], foot: [ClaimAct(id)]),
    ],
  );
}
