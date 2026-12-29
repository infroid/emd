import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../insurance_controller.dart';
import 'cashless_form.dart';
import 'pay_back_form.dart';

/// Starts a claim: which policy if there are several, whether the person has paid already, then the form for it.
Future<void> startClaim(BuildContext context, WidgetRef ref, List<InsurancePolicy> policies) async {
  final w = context.words, today = ref.read(clockProvider).now().indiaDay;
  final open = [...policies.where((p) => p.holdsOn(today))];
  if (open.isEmpty) {
    return context.toast(
      policies.isEmpty ? w.insuranceNone : w.insuranceRefused('policy_not_active'),
      kind: ToastKind.failed,
    );
  }
  final policy = open.length == 1
      ? open.single
      : await context.askOne(w.insurancePolicy, open, say: (p) => p.plan, sub: (p) => p.insurer);
  if (policy == null || !context.mounted) return;
  final paid = await context.sheet<bool>((_) => _PaidSheet(cashless: policy.cashlessHospitals.isNotEmpty));
  if (paid == null || !context.mounted) return;
  await context.sheet<void>((_) => paid ? PayBackForm(policy) : CashlessForm(policy));
}

/// True: pay me back.
class _PaidSheet extends StatelessWidget {
  const _PaidSheet({required this.cashless});

  /// The policy has hospitals that are paid directly.
  final bool cashless;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.insurancePaid,
      children: [
        if (cashless)
          EmdRow(
            w.insuranceNotPaid,
            sub: w.insuranceNotPaidSub,
            obj: Obj.hospital,
            onPressed: () => context.closeSheet(false),
          ),
        EmdRow(
          w.insurancePayBack,
          sub: w.insurancePayBackSub,
          obj: Obj.receipt,
          onPressed: () => context.closeSheet(true),
        ),
      ],
    );
  }
}
