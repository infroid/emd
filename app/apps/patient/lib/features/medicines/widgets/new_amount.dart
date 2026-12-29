import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_draft.dart';
import '../medicine_forms.dart';
import 'new_form.dart';

/// How much each time, and by which way. Nothing is suggested: the person copies it, or says that they do not know.
class NewAmount extends StatelessWidget {
  const NewAmount(this.form, {super.key});
  final NewForm form;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft, dose = d.perDose, units = {...unitsOf(d.form!), d.unit!};
    final words = dose == null ? w.notRecorded : context.amount(dose);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdDial.parts(
          const [RingPart.todo],
          size: 190,
          label: '${w.doseAmount}: $words',
          children: [EmdObject(medicineObj(d.form!), size: 60), DiscTitle(dose == null ? '?' : words)],
        ),
        const Gap.slab(),
        if (!d.unknown) ...[
          NewSpot(form, Missing.amount, child: _amount(context)),
          if (units.length > 1) ...[
            const Gap(),
            EmdSeg(
              label: w.medicinesUnit,
              options: [for (final u in units) (u, _plural(context, u))],
              chosen: d.unit!,
              onChanged: (u) => form.set((d) => d.unit = u),
            ),
          ],
          ..._way(context),
          const Gap(),
        ],
        EmdCheck(
          w.medicinesDontKnow,
          note: w.medicinesDontKnowNote,
          on: d.unknown,
          onChanged: (on) => form.set((d) => d.unknown = on),
        ),
      ],
    );
  }

  String _plural(BuildContext context, MedicineUnit u) => context.words.medicineUnit(u.name, 2);

  Widget _amount(BuildContext context) {
    final w = context.words, d = form.draft;
    return EmdField(
      w.medicinesAmount(_plural(context, d.unit!)),
      start: d.amount,
      keyboard: const TextInputType.numberWithOptions(decimal: true),
      help: d.side == MedicineSide.both ? w.medicinesForEach(d.route!.name) : w.medicinesAmountHelp,
      error: form.wrong.contains(Missing.amount) ? w.medicinesAmountWrong : null,
      onChanged: (text) => form.set((d) => d.amount = text),
    );
  }

  List<Widget> _way(BuildContext context) {
    final w = context.words, d = form.draft, routes = {...routesOf(d.form!), ?d.route}, sided = hasSides(d.route);
    return [
      if (routes.length > 1) ...[
        EmdSection(w.medicinesHowTaken),
        NewSpot(
          form,
          Missing.route,
          error: w.medicinesHowMissing,
          child: EmdPills(
            label: w.medicinesHowTaken,
            options: [for (final r in routes) (r, w.medicineRoute(r.name))],
            chosen: {?d.route},
            onChanged: (r) => form.set((d) => d.pickRoute(r)),
          ),
        ),
      ],
      if (sided) ...[
        EmdSection(w.medicinesWhichSide(d.route!.name)),
        NewSpot(
          form,
          Missing.side,
          error: w.medicinesSideMissing,
          child: EmdPills(
            label: w.medicinesWhichSide(d.route!.name),
            options: [for (final s in MedicineSide.values) (s, w.medicineRoute('${d.route!.name}${s.name}'))],
            chosen: {?d.side},
            onChanged: (s) => form.set((d) => d.side = s),
          ),
        ),
      ],
    ];
  }
}
