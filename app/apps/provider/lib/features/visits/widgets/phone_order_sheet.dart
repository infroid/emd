import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/allergy_sheet.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/ward.dart';
import '../visits_controller.dart';

/// What a doctor says on the phone at a home: what, how, who, and that it was read back. Nothing goes in before the allergies were asked, and
/// nothing that belongs to one of them. Answers the order. For a lawyer and a clinician to confirm.
class PhoneOrderSheet extends ConsumerStatefulWidget {
  const PhoneOrderSheet(this.visit, this.work, {super.key});
  final String visit;
  final HomeWork work;

  @override
  ConsumerState<PhoneOrderSheet> createState() => _PhoneOrderSheetState();
}

class _PhoneOrderSheetState extends ConsumerState<PhoneOrderSheet> {
  String _what = '', _how = '', _who = '';
  bool _readBack = false;

  /// A blood sample puts nothing into the body.
  bool get _goesIn => widget.work != HomeWork.sample;

  void _askAllergies(HomeVisit v) => context.sheet<void>(
    (_) => AllergySheet(
      v.name,
      allergiesOf(v.allergy),
      save: (now) => ref.read(homeDayProvider(context.carer).notifier).allergy(v.id, now.names.join(', ')),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final v = ref.watch(homeDayProvider(context.carer)).requireValue.firstWhere((v) => v.id == widget.visit);
    final a = allergiesOf(v.allergy), hit = a.names.where((n) => allergyHits(n, _what)).firstOrNull;
    final asked = [_what, _who, if (_goesIn) _how].every((t) => t.trim().isNotEmpty);
    final safe = !_goesIn || (a.status != AllergyStatus.notAsked && hit == null);
    Widget field(String name, ValueChanged<String> set, {String? hint}) => Padding(
      padding: const EdgeInsets.only(bottom: EmdSpace.gap),
      child: EmdField(
        name,
        hint: hint,
        capitals: TextCapitalization.sentences,
        onChanged: (t) => setState(() => set(t)),
      ),
    );
    return EmdSheet(
      title: w.orderPhoneTitle,
      sub: v.name,
      foot: [
        EmdButton(
          w.orderWriteDown,
          onPressed: asked && safe && _readBack
              ? () => context.closeSheet(HomeOrder(_what.trim(), _how.trim(), _who.trim(), byPhone: true))
              : null,
        ),
      ],
      children: [
        if (_goesIn) ...[
          EmdStateLine(
            hit == null ? context.allergyLine(a) : w.orderAllergyHit(hit),
            icon: a.status == AllergyStatus.noneKnown ? EmdIcons.check2 : EmdIcons.exclamationTriangle,
            tone: switch (a.status) {
              AllergyStatus.noneKnown => Tone.muted,
              AllergyStatus.notAsked => Tone.warn,
              AllergyStatus.known => Tone.bad,
            },
            action: a.status == AllergyStatus.notAsked ? w.orderAskAllergy : null,
            onAction: a.status == AllergyStatus.notAsked ? () => _askAllergies(v) : null,
          ),
          if (hit != null) Words.small(w.orderNotByPhone, tone: Tone.bad),
          const Gap(),
        ],
        field(w.orderWhat, (t) => _what = t),
        if (_goesIn) field(w.visitsHow, (t) => _how = t, hint: w.visitsHowHint(widget.work.name)),
        field(w.visitsWhoOrdered, (t) => _who = t),
        EmdCheck(w.orderReadBack, on: _readBack, onChanged: (on) => setState(() => _readBack = on)),
      ],
    );
  }
}
