import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

extension PrescribedParts on PrescribedMedicine {
  /// "Metformin 500 mg".
  String get fullName => [name, ?strength].join(' ');

  /// What it looks like, when the unit names the form. "5 drops" can be for an eye or an ear, so that stays a bottle.
  Obj get obj => switch (unit) {
    PrescribedUnit.tablet => Obj.tablet,
    PrescribedUnit.capsule => Obj.capsule,
    PrescribedUnit.lozenge => Obj.lozenge,
    PrescribedUnit.suppository => Obj.suppository,
    PrescribedUnit.patch => Obj.patch,
    PrescribedUnit.puff => Obj.inhaler,
    PrescribedUnit.ml => Obj.syrup,
    _ => Obj.pillbottle,
  };

  List<DayPart> get parts => [for (final t in times ?? const <PrescribedTime>[]) DayPart.values.byName(t.name)];
}

/// How a line of a prescription is written everywhere in the app. How it is taken, in everyday words, is for a clinician to confirm.
extension PrescriptionWords on BuildContext {
  /// "1 tablet". Null when the amount was not said: it is never filled in.
  String? amountOf(PrescribedMedicine m) => m.amount == null
      ? null
      : [
          say.number(m.amount!, decimals: 2),
          if (m.unit != null) words.prescribedUnit(m.unit!.name, m.amount!),
        ].join(' ');

  /// "Morning and night". Empty when it has no fixed times.
  String timesOf(PrescribedMedicine m) {
    final all = [
      for (final (i, p) in m.parts.indexed) i == 0 ? words.dayPart(p.name) : words.dayPart(p.name).toLowerCase(),
    ];
    if (all.length < 2) return all.join();
    return words.twoWith(all.sublist(0, all.length - 1).join(', '), all.last);
  }

  String? foodOf(PrescribedMedicine m) => m.food == null ? null : words.prescribedFood(m.food!.name);

  /// "30 days". Null when it was not said.
  String? lengthOf(PrescribedMedicine m) => m.days != null ? words.forDays(m.days!) : (m.ongoing ? words.goesOn : null);

  /// What the pictures of the day do not say: "1 tablet, after food".
  String restOf(PrescribedMedicine m) => _joined([amountOf(m), foodOf(m), m.instructions]);

  /// The whole dose in words: "1 tablet, morning and night, after food".
  String doseOf(PrescribedMedicine m) => _joined([amountOf(m), timesOf(m), foodOf(m), m.instructions]);

  /// The amount under each time of the day, "?" when it was not said.
  Map<DayPart, String> dayOf(PrescribedMedicine m) => {
    for (final p in m.parts) p: m.amount == null ? '?' : say.number(m.amount!, decimals: 2),
  };

  Map<DayPart, String> get dayPartNames => {for (final p in DayPart.values) p: words.dayPart(p.name)};

  static String _joined(List<String?> parts) => [
    for (final (i, p) in parts.nonNulls.where((p) => p.isNotEmpty).indexed)
      i == 0 ? p : p[0].toLowerCase() + p.substring(1),
  ].join(', ');
}

/// The times of the day that count, as pictures, and after them the rest of the dose. The whole day, with its amounts, is in the sheet.
class DoseLine extends StatelessWidget {
  const DoseLine(this.medicine, {super.key, this.after});
  final PrescribedMedicine medicine;
  final String? after;

  @override
  Widget build(BuildContext context) {
    final parts = DayPart.values.where(medicine.parts.contains).toList(), rest = after ?? '';
    final pictures = Semantics(
      image: true,
      label: context.timesOf(medicine),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: EmdSpace.s,
        children: [for (final p in parts) EmdObject(p.obj, size: 28)],
      ),
    );
    if (parts.isEmpty) return Words.small(rest);
    if (rest.isEmpty) return pictures;
    // three or four pictures leave no room beside them
    return parts.length > 2
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [pictures, Words.small(rest)])
        : Row(
            spacing: EmdSpace.s,
            children: [
              pictures,
              Expanded(child: Words.small(rest)),
            ],
          );
  }
}
