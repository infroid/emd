import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import 'admission.dart';

/// Step two: who is with them, and whether the police have to hear of it.
class AdmitFamily extends StatelessWidget {
  const AdmitFamily(this.form, {super.key, required this.tried, required this.onChanged});
  final Admission form;
  final bool tried;
  final VoidCallback onChanged;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = form, gaps = tried ? a.familyGaps : const <String>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          w.deskRelative,
          start: a.relative,
          capitals: TextCapitalization.words,
          error: gaps.contains('relative') ? w.personNameNeeded : null,
          onChanged: (t) => _set(() => a.relative = t),
        ),
        const Gap(),
        EmdField(
          w.deskRelativePhone,
          start: a.phone,
          hint: '90000 04417',
          keyboard: TextInputType.phone,
          error: gaps.contains('phone') ? w.personPhoneNeeded : null,
          onChanged: (t) => _set(() => a.phone = t),
        ),
        const Gap.slab(),
        EmdCheck(w.deskCardSeen, note: w.deskCardSeenWhat, on: a.card, onChanged: (on) => _set(() => a.card = on)),
        const Gap(),
        EmdCheck(w.deskPolice, note: w.deskPoliceWhat, on: a.police, onChanged: (on) => _set(() => a.police = on)),
        if (a.police) ...[const Gap(), EmdNote(w.deskPoliceNext, tone: Tone.warn, icon: EmdIcons.shieldLock)],
      ],
    );
  }
}

/// Step three: who pays, and the consent. Nobody waits for treatment because of money.
class AdmitPay extends StatelessWidget {
  const AdmitPay(this.form, {super.key, required this.tried, required this.onChanged});
  final Admission form;
  final bool tried;
  final VoidCallback onChanged;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = form;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.deskWhoPays, first: true),
        EmdSeg<Payer>(
          label: w.deskWhoPays,
          options: [for (final p in Payer.values) (p, w.deskPayer(p.name))],
          chosen: a.payer,
          onChanged: (p) => _set(() => a.payer = p),
        ),
        const Gap(),
        switch (a.payer) {
          Payer.family => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdField(
                w.deskAdvance,
                start: a.advance == null ? '' : '${a.advance}',
                hint: '10000',
                help: w.deskAdvanceWhat,
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (t) => _set(() => a.advance = int.tryParse(t)),
              ),
              if ((a.advance ?? 0) > 0) ...[
                const Gap(),
                EmdSeg<PayWay>(
                  label: w.payHow,
                  options: [for (final way in PayWay.counter) (way, w.payWay(way.name))],
                  chosen: a.way,
                  onChanged: (way) => _set(() => a.way = way),
                ),
              ],
            ],
          ),
          Payer.insurer => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdPills<String>(
                label: w.deskWhichInsurer,
                options: const [('Insurer A', 'Insurer A'), ('Insurer B', 'Insurer B'), ('TPA C', 'TPA C')],
                chosen: {?a.insurer},
                onChanged: (i) => _set(() => a.insurer = i),
              ),
              const Gap(),
              EmdField(
                w.deskPolicy,
                start: a.policy,
                capitals: TextCapitalization.characters,
                error: tried && a.payGaps ? w.deskPolicyNeeded : null,
                onChanged: (t) => _set(() => a.policy = t),
              ),
            ],
          ),
          Payer.government => Words.small(w.deskSchemeWhat, center: true),
        },
        const Gap.slab(),
        // For a lawyer to confirm: the wording of the consent to be admitted.
        EmdCheck(w.deskConsent, note: w.deskConsentWhat, on: a.agreed, onChanged: (on) => _set(() => a.agreed = on)),
      ],
    );
  }
}
