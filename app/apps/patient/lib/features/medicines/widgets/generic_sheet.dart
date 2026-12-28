import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicines_controller.dart';

/// A cheaper version of a medicine. It can only be chosen when a record proves the two are the same: what differs, or is not known, stops
/// it here and says so.
class GenericSheet extends ConsumerStatefulWidget {
  const GenericSheet(this.medicine, {super.key, required this.offerId});
  final Medicine medicine;
  final String offerId;

  @override
  ConsumerState<GenericSheet> createState() => _GenericSheetState();
}

class _GenericSheetState extends ConsumerState<GenericSheet> {
  bool _busy = false;

  Future<void> _choose(GenericOffer offer, {required bool use}) async {
    final w = context.words, id = widget.medicine.id;
    setState(() => _busy = true);
    try {
      await ref.read(medicinesRepository).chooseGeneric(offer.id, use: use);
      if (!mounted) return;
      if (use) {
        context.closeSheet<void>();
        context.open('refillCart', {'add': id, 'generic': 'true'});
      } else {
        context.toast(w.medicinesSwitchedBack);
        context.closeSheet<void>();
      }
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(
        e,
        refused: (code) =>
            const {'no_approval_record', 'product_differs'}.contains(code) ? w.medicinesNeedsPrescriber : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.medicine, person = ref.watch(personProvider).value?.name.split(' ').first;
    final offer = ref.watch(genericOffersProvider).value?.where((o) => o.id == widget.offerId).firstOrNull;
    if (offer == null) return EmdSheet(title: w.medicinesSwitch);
    final may = maySwitch(offer);
    return EmdSheet(
      title: person == null ? w.medicinesSwitch : w.medicinesSwitchFor(person),
      foot: [
        if (offer.inUse)
          EmdButton.secondary(w.medicinesSwitchBack, onPressed: _busy ? null : () => _choose(offer, use: false))
        else
          EmdButton(w.medicinesSwitchTo, onPressed: may && !_busy ? () => _choose(offer, use: true) : null),
        EmdButton.quiet(w.cancel, onPressed: context.closeSheet<void>),
      ],
      children: [
        EmdWay(
          from: WayEnd(m.name, pic: m.obj),
          to: WayEnd(offer.name, pic: medicineObj(offer.form ?? m.form)),
          at: may ? .5 : 0,
          label: w.medicinesSayFromTo(m.name, offer.name),
        ),
        if (!may) ...[const Gap(), EmdNote(_why(offer), title: w.medicinesNeedsPrescriber, tone: Tone.warn)],
        const Gap(),
        EmdFactLines([
          if (offer.maker case final maker?) FactLine(w.medicinesMaker, maker),
          FactLine(
            w.medicinesPackPrice,
            w.medicinesPriceNow(context.say.money(offer.pricePaise), context.say.money(offer.prescribedPricePaise)),
          ),
        ]),
        if (may) ...[
          const Gap(),
          EmdNote(w.medicinesSame(_named(offer, (m) => m == GenericMatch.same)), icon: EmdIcons.checkCircle),
        ],
        const Gap(),
        _Compare(m, offer),
      ],
    );
  }

  /// The fields a match holds for, by name: "strength, form".
  String _named(GenericOffer offer, bool Function(GenericMatch m) holds) => [
    for (final MapEntry(:key, :value) in comparisonOf(offer).entries)
      if (holds(value)) context.words.medicinesFact(key).toLowerCase(),
  ].join(', ');

  String _why(GenericOffer offer) {
    final not = _named(offer, (m) => m != GenericMatch.same), w = context.words;
    return not.isEmpty ? w.medicinesNoRecord : w.medicinesDiffers(not);
  }
}

/// The two next to each other, and the record that says they are the same.
class _Compare extends StatelessWidget {
  const _Compare(this.medicine, this.offer);
  final Medicine medicine;
  final GenericOffer offer;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = medicine, o = offer, record = offer.approval, match = comparisonOf(offer);
    FactLine line(String what, String? now, String? next) => FactLine(
      w.medicinesFact(what),
      now == next ? now ?? w.notRecorded : w.medicinesThen(now ?? w.notRecorded, next ?? w.notRecorded),
      match[what] == GenericMatch.differs || next == null ? Tone.bad : Tone.plain,
    );
    String route(MedicineRoute r) => w.medicineRoute(r.name);
    String device(MedicineDevice? d) => d == null ? w.medicinesNoDevice : context.deviceOf(d);
    return EmdMore(
      w.medicinesCompare,
      children: [
        EmdFactLines([
          line('strength', m.strength, o.strength),
          line('form', context.formOf(m.form), o.form == null ? null : context.formOf(o.form!)),
          line('route', m.route == null ? null : route(m.route!), o.route == null ? null : route(o.route!)),
          line('device', device(m.device), device(o.device)),
          FactLine(
            w.medicinesFact('pack'),
            w.medicinesMatch(o.comparison.pack.name),
            o.comparison.pack == GenericMatch.same ? Tone.plain : Tone.bad,
          ),
        ]),
        const Gap(),
        Words.small(
          record == null
              ? w.medicinesNoApproval
              : w.medicinesApproval(
                  record.authority,
                  record.number,
                  context.say.date(record.effectiveFrom),
                  record.source,
                ),
        ),
      ],
    );
  }
}
