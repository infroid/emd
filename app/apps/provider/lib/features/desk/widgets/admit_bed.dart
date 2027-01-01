import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/admissions.dart';
import '../../../shared/money_book.dart';
import '../../../shared/prices.dart';
import '../../../shared/rupees.dart';
import '../../../shared/ward.dart';
import 'admission.dart';

/// Step one: which bed. Only free ones of the ward that the doctor asked for, those with oxygen first when it is needed.
class AdmitBed extends ConsumerWidget {
  const AdmitBed(
    this.form, {
    super.key,
    required this.ask,
    required this.beds,
    required this.tried,
    required this.onChanged,
  });
  final Admission form;

  /// Null: an emergency, and nobody has written down who it is.
  final BedAsk? ask;
  final List<WardBed> beds;
  final bool tried;
  final VoidCallback onChanged;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, a = form, ward = a.ward ?? ask?.ward, oxygen = ask?.oxygen ?? false;
    bool hasOxygen(WardBed b) => b.news?.contains('Oxygen') ?? false;
    List<WardBed> free(String? ward) => [
      for (final b in beds)
        if (b.ward == ward && b.state == PlaceState.free) b,
    ];
    final here = free(ward);
    if (oxygen) here.sort((x, y) => (hasOxygen(y) ? 1 : 0) - (hasOxygen(x) ? 1 : 0));
    final icu = ward == 'ICU', prices = ref.watch(pricesProvider(Firm.hospital)).value ?? const <Price>[];
    final price = prices.where((p) => p.name == (icu ? 'ICU, a day' : 'General ward, a day')).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ask case final it?) ...[
          EmdRow(w.deskAskedBy(it.by), obj: Obj.doctor, sub: it.why),
          const Gap(),
        ] else ...[
          EmdField(
            w.deskEmergencyName,
            start: a.name,
            hint: w.deskEmergencyNameHint,
            capitals: TextCapitalization.words,
            error: tried && a.name.trim().isEmpty ? w.personNameNeeded : null,
            onChanged: (t) => _set(() => a.name = t),
          ),
          const Gap(),
          EmdField(
            w.deskEmergencyAge,
            start: a.age,
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            error: tried && a.years == null ? w.personAgeNeeded : null,
            onChanged: (t) => _set(() => a.age = t),
          ),
          const Gap(),
          EmdField(
            w.admitWhy,
            start: a.why,
            capitals: TextCapitalization.sentences,
            error: tried && a.why.trim().isEmpty ? w.deskEmergencyWhy : null,
            onChanged: (t) => _set(() => a.why = t),
          ),
          const Gap.slab(),
        ],
        EmdPills<String>(
          label: w.admitWard,
          options: [for (final k in wardKinds) (k, '$k, ${free(k).length}')],
          chosen: {?ward},
          onChanged: (k) => _set(
            () => a
              ..ward = k
              ..bed = null,
          ),
        ),
        const Gap(),
        if (ward == null)
          const SizedBox()
        else if (here.isEmpty)
          EmdNote(w.deskWardFull(ward), tone: Tone.warn)
        else
          EmdSlab(
            choice: true,
            label: w.deskBed,
            children: [
              for (final b in here.take(4))
                EmdRow(
                  w.deskBedNo(b.no),
                  sub: (b.news ?? '').isEmpty ? ward : b.news,
                  subTone: oxygen && hasOxygen(b) ? Tone.act : Tone.muted,
                  value: price == null ? null : context.say.rupees(price.on(context.say.now.indiaDay)),
                  valueSub: price == null ? null : w.deskADay,
                  picked: b.no == a.bed,
                  onPressed: () => _set(
                    () => a
                      ..ward = ward
                      ..bed = b.no,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
