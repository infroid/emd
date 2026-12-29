import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';

/// What goes with each form of medicine. A clinician has to confirm every table in this file.

/// The forms most people have at home. With "More" they fill three rows.
const commonForms = [
  MedicineForm.tablet,
  MedicineForm.capsule,
  MedicineForm.syrup,
  MedicineForm.eyeDrops,
  MedicineForm.inhaler,
  MedicineForm.injection,
  MedicineForm.cream,
  MedicineForm.patch,
];

/// All 18, by where they go. The keys are those of the word `medicinesFormGroup`.
const formGroups = {
  'swallowed': [
    MedicineForm.tablet,
    MedicineForm.capsule,
    MedicineForm.syrup,
    MedicineForm.suspension,
    MedicineForm.lozenge,
  ],
  'openings': [
    MedicineForm.sublingual,
    MedicineForm.nasalSpray,
    MedicineForm.eyeDrops,
    MedicineForm.earDrops,
    MedicineForm.suppository,
  ],
  'skin': [MedicineForm.cream, MedicineForm.ointment, MedicineForm.gel, MedicineForm.patch],
  'breathed': [MedicineForm.inhaler, MedicineForm.nebulizer],
  'needle': [MedicineForm.injection, MedicineForm.ivDrip],
};

/// The ways a form can be taken, the usual one first. With only one, nobody is asked.
List<MedicineRoute> routesOf(MedicineForm form) => switch (form) {
  MedicineForm.tablet => const [MedicineRoute.oral, MedicineRoute.sublingual, MedicineRoute.vaginal],
  MedicineForm.capsule => const [MedicineRoute.oral, MedicineRoute.inhaled, MedicineRoute.vaginal],
  MedicineForm.syrup || MedicineForm.suspension || MedicineForm.lozenge => const [MedicineRoute.oral],
  MedicineForm.sublingual => const [MedicineRoute.sublingual],
  MedicineForm.nasalSpray => const [MedicineRoute.nasal],
  MedicineForm.eyeDrops => const [MedicineRoute.ophthalmic],
  MedicineForm.earDrops => const [MedicineRoute.otic],
  MedicineForm.suppository => const [MedicineRoute.rectal, MedicineRoute.vaginal],
  MedicineForm.cream => const [MedicineRoute.topical, MedicineRoute.vaginal, MedicineRoute.rectal],
  MedicineForm.ointment => const [MedicineRoute.topical, MedicineRoute.ophthalmic, MedicineRoute.rectal],
  MedicineForm.gel => const [MedicineRoute.topical, MedicineRoute.vaginal],
  MedicineForm.patch => const [MedicineRoute.transdermal],
  MedicineForm.inhaler || MedicineForm.nebulizer => const [MedicineRoute.inhaled],
  MedicineForm.injection => const [MedicineRoute.subcutaneous, MedicineRoute.intramuscular, MedicineRoute.intravenous],
  MedicineForm.ivDrip => const [MedicineRoute.intravenous],
};

/// The way of a form that has only one.
MedicineRoute? onlyRouteOf(MedicineForm form) => routesOf(form).length == 1 ? routesOf(form).first : null;

/// Which eye or ear has to be said.
bool hasSides(MedicineRoute? route) => route == MedicineRoute.ophthalmic || route == MedicineRoute.otic;

/// What one dose can be measured in. Only what is drawn up or poured in has a choice.
List<MedicineUnit> unitsOf(MedicineForm form) => switch (form) {
  MedicineForm.injection => const [MedicineUnit.unit, MedicineUnit.ml, MedicineUnit.dose],
  MedicineForm.nebulizer || MedicineForm.ivDrip => const [MedicineUnit.ml, MedicineUnit.dose],
  _ => [unitOfForm(form)],
};

/// How a strength is written on such a pack. Only an example, never filled in.
String strengthExample(MedicineForm? form) => switch (form) {
  MedicineForm.capsule => '20 mg',
  MedicineForm.syrup => '5 mg/5 mL',
  MedicineForm.suspension => '250 mg/5 mL',
  MedicineForm.lozenge => '2 mg',
  MedicineForm.sublingual => '0.4 mg',
  MedicineForm.nasalSpray => '50 mcg/spray',
  MedicineForm.eyeDrops => '0.005%',
  MedicineForm.earDrops || MedicineForm.ointment => '2%',
  MedicineForm.suppository => '10 mg',
  MedicineForm.cream || MedicineForm.gel => '1%',
  MedicineForm.patch => '5%',
  MedicineForm.inhaler => '100 mcg/puff',
  MedicineForm.nebulizer => '2.5 mg/3 mL',
  MedicineForm.injection => '20 units',
  MedicineForm.ivDrip => '100 mg',
  MedicineForm.tablet || null => '500 mg',
};
