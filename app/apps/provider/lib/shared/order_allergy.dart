import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'allergy_sheet.dart';
import 'patient_words.dart';
import 'ward.dart';

/// What the patient of a bed cannot have, before the name is typed. A medicine that belongs to it needs a reason, and cannot be taken by phone.
class OrderAllergy extends ConsumerWidget {
  const OrderAllergy(this.bed, this.hit, {super.key, required this.byPhone, required this.onWhy});
  final WardBed bed;

  /// The allergy that forbids what is typed.
  final String? hit;
  final bool byPhone;
  final ValueChanged<String> onWhy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, a = allergiesOf(bed.allergy), unknown = a.names.where((n) => !allergyIsOnList(n));
    final notAsked = a.status == AllergyStatus.notAsked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdStateLine(
          hit != null ? w.orderAllergyHit(hit!) : context.allergyLine(a),
          icon: a.status == AllergyStatus.noneKnown ? EmdIcons.check2 : EmdIcons.exclamationTriangle,
          tone: switch (a.status) {
            AllergyStatus.noneKnown => Tone.muted,
            AllergyStatus.notAsked => Tone.warn,
            AllergyStatus.known => Tone.bad,
          },
          action: notAsked ? w.orderAskAllergy : null,
          onAction: notAsked ? () => _ask(context, ref) : null,
        ),
        if (unknown.isNotEmpty) Words.small(w.orderNotOnList(unknown.join(', ')), tone: Tone.warn),
        if (hit != null && byPhone) Words.small(w.orderNotByPhone, tone: Tone.bad),
        if (hit != null && !byPhone) ...[
          const Gap.s(),
          EmdField(
            w.orderWhyAnyway,
            hint: w.orderWhyAnywayHint,
            capitals: TextCapitalization.sentences,
            onChanged: onWhy,
          ),
        ],
        const Gap(),
      ],
    );
  }

  void _ask(BuildContext context, WidgetRef ref) => context.sheet<void>(
    (_) => AllergySheet(
      bed.name,
      allergiesOf(bed.allergy),
      save: (now) => ref.read(wardProvider.notifier).allergies(bed.no, now),
    ),
  );
}
