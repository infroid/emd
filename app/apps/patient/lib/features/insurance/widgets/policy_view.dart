import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../insurance_controller.dart';
import 'insurance_words.dart';

/// One policy: the cover on a dial, claims, medicines, and where it pays without cash.
class PolicyView extends ConsumerWidget {
  const PolicyView(this.policy, {super.key});
  final InsurancePolicy policy;

  /// How many hospitals stand on the page. The rest is behind "All 12".
  static const _few = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = policy, hospitals = p.cashlessHospitals;
    final today = ref.watch(nowProvider).indiaDay, day = context.say.date(p.renewsOn, year: true);
    final left = context.sumBeside(p.leftPaise, cover: p.coverPaise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.share(
            p.coverPaise == 0 ? 0 : p.leftPaise / p.coverPaise,
            size: 220,
            label: w.insuranceSayLeft(context.say.money(p.leftPaise), context.say.money(p.coverPaise)),
            children: [
              DiscNumber(left.$1),
              if (left.$2 case final unit?) DiscTitle(unit),
              DiscSmall(w.insuranceLeft(context.shortSum(p.coverPaise))),
            ],
          ),
        ),
        const Gap(),
        if (p.holdsOn(today))
          Words(w.insuranceUsed(context.shortSum(p.usedPaise, up: true), day), tone: Tone.muted, center: true)
        else
          EmdNote(w.insuranceEndedDo, title: w.insuranceEnded(day), tone: Tone.warn),
        const Gap.group(),
        EmdSlab(
          children: [
            _claims(context, ref.watch(claimsProvider).value, today.year),
            EmdRow(w.insuranceMedicines, sub: _tiers(w), obj: Obj.pillbottle),
          ],
        ),
        if (hospitals.isNotEmpty) ...[
          EmdSection(
            w.insuranceCashless,
            action: hospitals.length > _few ? w.insuranceAll(hospitals.length) : null,
            onAction: () => context.sheet<void>((_) => _HospitalSheet(hospitals)),
          ),
          EmdSigns([for (final h in hospitals.take(_few)) SignItem(h.name, obj: Obj.hospital)]),
        ],
      ],
    );
  }

  Widget _claims(BuildContext context, List<Claim>? claims, int year) {
    final w = context.words, waiting = claims?.where((c) => c.needsYou).length ?? 0;
    return EmdRow(
      w.insuranceClaims,
      sub: claims == null
          ? null
          : (waiting > 0 ? w.insuranceNeedYou(waiting) : w.insuranceThisYear(claims.startedIn(year).length)),
      subTone: waiting > 0 ? Tone.warn : Tone.muted,
      obj: Obj.receipt,
      onPressed: () => context.open('claims'),
    );
  }

  String _tiers(AppWords w) {
    final tiers = [...policy.medicineTiers]..sort();
    if (tiers.isEmpty) return w.insuranceNoTiers;
    final whole = tiers.length > 1 && tiers.last - tiers.first == tiers.length - 1;
    return whole ? w.insuranceTiers(tiers.first, tiers.last) : w.insuranceTierList(tiers.join(', '));
  }
}

class _HospitalSheet extends StatelessWidget {
  const _HospitalSheet(this.hospitals);
  final List<CashlessHospital> hospitals;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.insuranceCashless,
    foot: [EmdButton.secondary(context.words.close, onPressed: context.closeSheet<void>)],
    children: [for (final h in hospitals) EmdRow(h.name, obj: Obj.hospital)],
  );
}
