import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/switch_sheet.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';

/// Who prescribed it, a cheaper version, and the rest of what is known.
class MedicineFacts extends ConsumerWidget {
  const MedicineFacts(this.medicine, {super.key});
  final Medicine medicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = medicine, active = m.status == MedicineStatus.active;
    final offer = active
        ? ref.watch(genericOffersProvider).value?.where((o) => o.medicineId == m.id).firstOrNull
        : null;
    final rows = [
      if (m.prescriber case final by?) _prescriber(context, by, active: active),
      if (offer != null)
        EmdRow(
          offer.inUse
              ? w.medicinesGenericInUse(offer.kind.name)
              : w.medicinesSaveShare(offer.kind.name, savingOf(offer)),
          lead: const EmdAvatar('', pic: Obj.cash),
          onPressed: () => _switch(context, offer),
        ),
    ];
    final lines = _lines(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) EmdSlab(children: rows),
        if (lines.isNotEmpty) ...[
          EmdSection(w.medicinesDetails, first: rows.isEmpty),
          EmdSlab.pad(children: [EmdFactLines(lines)]),
        ],
      ],
    );
  }

  Future<void> _switch(BuildContext context, GenericOffer offer) async {
    if (!await askSwitch(context, offer) || !context.mounted) return;
    if (offer.inUse) return context.toast(context.words.medicinesSwitchedBack);
    context.open('refillCart', {'add': medicine.id});
  }

  EmdRow _prescriber(BuildContext context, MedicinePrescriber by, {required bool active}) {
    final w = context.words, refills = active ? medicine.refillsLeft : null, none = refills == 0;
    return EmdRow(
      by.name,
      sub: refills == null ? w.medicinesPrescribed : w.medicinesRefills(refills),
      subTone: none ? Tone.warn : Tone.muted,
      lead: EmdAvatar(initialsOf(by.name), pic: pictureOf(by.name)),
      onPressed: none && by.doctorId != null ? () => context.open('docProfile', {'id': by.doctorId!}) : null,
    );
  }

  List<FactLine> _lines(BuildContext context) {
    final w = context.words, m = medicine, first = m.startsOn, length = m.courseDays;
    return [
      if (m.ingredient case final ingredient?) FactLine(w.medicinesIngredient, ingredient),
      if (m.food case final food?) FactLine(w.medicinesFood, context.foodOf(food)),
      if (first != null && length != null)
        FactLine(w.medicinesLength, w.medicinesLengthFrom(context.lengthOf(length), context.say.date(first)))
      else if (length != null)
        FactLine(w.medicinesLength, context.lengthOf(length))
      else if (first != null)
        FactLine(w.medicinesLength, w.medicinesFrom(context.say.date(first))),
      if (m.notes case final notes?) FactLine(w.medicinesNotes, notes),
    ];
  }
}
