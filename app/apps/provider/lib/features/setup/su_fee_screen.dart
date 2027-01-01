import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/money_book.dart';
import '../../shared/prices.dart';
import '../../shared/role.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// What a visit costs and where the money goes: straight to the clinic, EMD never holds it. The fee is the first line of the price list, so
/// the desk, the bills and the web page say the same.
class SuFeeScreen extends ConsumerStatefulWidget {
  const SuFeeScreen({super.key});

  @override
  ConsumerState<SuFeeScreen> createState() => _SuFeeScreenState();
}

class _SuFeeScreenState extends ConsumerState<SuFeeScreen> {
  /// Typed here. Null: as it stands in the price list.
  int? _fee;

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm, prices = ref.watch(pricesProvider(firm)).value;
    final keep = ref.read(pricesProvider(firm).notifier), fee = _fee;
    return StepPage(
      SetupStep.fee,
      title: w.setupStep('fee'),
      ready: (_) => prices != null && fee != 0,
      save: (saved, d) => saved.copyWith(freeDays: d.freeDays, upi: d.upi),
      also: fee == null ? null : () => keep.set(FirstVisit.name, fee),
      children: (context, now, set) => [
        const Center(child: EmdObject(Obj.cash, size: 92)),
        const Gap(),
        if (prices != null) ...[
          EmdField(
            w.setupFirstVisit,
            start: '${prices.firstVisit(context.say.now.indiaDay)}',
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (t) => setState(() => _fee = int.tryParse(t) ?? 0),
          ),
          const Gap(),
        ],
        EmdSlab(
          children: [
            EmdRow(
              w.setupAgainFree,
              sub: now.freeDays == 0 ? w.setupNever : w.setupWithinDays(now.freeDays),
              end: EmdStepper(
                value: now.freeDays,
                max: 30,
                less: w.setupLessDays,
                more: w.setupMoreDays,
                onChanged: (n) => set(now.copyWith(freeDays: n.toInt())),
              ),
            ),
          ],
        ),
        const Gap.slab(),
        EmdField(
          w.setupUpi,
          start: now.upi,
          hint: 'clinic@bank',
          help: w.setupUpiHelp,
          onChanged: (t) => set(now.copyWith(upi: t)),
        ),
        const Gap(),
        EmdSigns([SignItem(w.setupToYou, obj: Obj.bank), SignItem(w.setupCashToo, obj: Obj.cash)]),
      ],
    );
  }
}
