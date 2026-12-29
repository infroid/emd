import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How a medicine is written everywhere in the app. How it is taken, in everyday words, is for a clinician to confirm.
extension MedicineWords on BuildContext {
  /// "2 tablets".
  String amount(MedicineQuantity q) =>
      '${say.number(q.amount, decimals: 2)} ${words.medicineUnit(q.unit.name, q.amount)}';

  /// "By mouth", "In each eye". Null when it was not recorded.
  String? routeOf(Medicine m) {
    final route = m.route;
    if (route == null) return null;
    final sided = route == MedicineRoute.ophthalmic || route == MedicineRoute.otic;
    final side = m.side == MedicineSide.both ? 'each' : m.side?.name ?? '';
    return words.medicineRoute('${route.name}${sided ? side : ''}');
  }

  String formOf(MedicineForm form) => words.medicineForm(form.name);
  String deviceOf(MedicineDevice device) => words.medicineDevice(device.name);

  /// Form and device in one line. The form is only said when neither the amount, the device nor the way it is taken says it: a capsule is
  /// a capsule.
  String? toolOf(Medicine m) {
    final form = formOf(m.form), device = m.device == null ? null : deviceOf(m.device!);
    final dose = m.amountPerDose == null ? null : amount(m.amountPerDose!);
    final said = [?dose, ?device, ?routeOf(m)].join(' ').toLowerCase();
    final parts = [if (!said.contains(form.toLowerCase())) form, ?device];
    return parts.isEmpty ? null : parts.join(', ');
  }
}

/// The picture of a medicine: what it looks like in the hand.
extension MedicinePicture on Medicine {
  Obj get obj => medicineObj(form);
}
