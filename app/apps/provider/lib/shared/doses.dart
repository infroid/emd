import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'orders.dart';
import 'sample_desk.dart';

/// How a dose of the round ended. Held and refused need a reason.
enum DoseEnd { open, given, held, refused }

/// One dose that is due at a bed.
@immutable
class DueDose {
  const DueDose(
    this.bed,
    this.name,
    this.strength,
    this.how,
    this.at, {
    this.obj = Obj.tablet,
    this.end = DoseEnd.open,
    this.why = '',
    this.by,
  });
  final String bed, name, strength, how;

  /// Minutes since midnight.
  final int at;
  final Obj obj;
  final DoseEnd end;

  /// Why it was not given, or what a dose "when needed" was for.
  final String why;
  final String? by;

  DueDose ended(DoseEnd end, {String why = '', String? by, int? at}) =>
      DueDose(bed, name, strength, how, at ?? this.at, obj: obj, end: end, why: why, by: by);
}

final dosesProvider = AsyncNotifierProvider<DosesKeeper, List<DueDose>>(DosesKeeper.new);

/// The medicines of the 1 PM round and what was given before it. Samples, for a clinician to confirm.
class DosesKeeper extends SampleDesk<List<DueDose>> {
  static const _one = 13 * 60, _nurse = 'Reshma Pawar';

  @override
  List<DueDose> filled() => const [
    DueDose('306', 'Ondansetron', '4 mg', 'Into the drip', _one, obj: Obj.injection, end: DoseEnd.given, by: _nurse),
    DueDose('306', 'Pantoprazole', '40 mg', 'By mouth', _one, end: DoseEnd.held, why: 'Vomits', by: _nurse),
    DueDose(
      '307',
      'Ceftriaxone',
      '1 g',
      'Into the drip',
      8 * 60,
      obj: Obj.injection,
      end: DoseEnd.given,
      by: 'Rita Dsouza',
    ),
    DueDose('307', 'Amlodipine', '5 mg', 'By mouth', 8 * 60, end: DoseEnd.held, why: 'BP was low', by: 'Rita Dsouza'),
    DueDose('307', 'Azithromycin', '500 mg', '1 tablet, by mouth', _one),
    DueDose('307', 'Salbutamol', '2.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
    DueDose('308', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given, by: _nurse),
    DueDose('309', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given, by: _nurse),
    DueDose('311', 'Prednisolone', '20 mg', '1 tablet, after food', _one),
    DueDose('311', 'Budesonide', '0.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
  ];
  @override
  List<DueDose> empty() => const [];

  Future<void> end(DueDose dose, DoseEnd end, {String why = '', required String by}) => change(
    (all) => all.withOne(
      (d) => d.bed == dose.bed && d.name == dose.name && d.at == dose.at,
      (d) => d.ended(end, why: why, by: by),
    ),
  );

  /// A dose outside of the round, because somebody needed it.
  Future<void> addGiven(DueDose dose) => change((all) => [...all, dose]);
}

/// The doses of the round at 1 PM that a doctor still wants. What was held or stopped since then is not offered to the nurse any more.
final roundProvider = Provider<AsyncValue<List<DueDose>>>((ref) {
  final off = [
    for (final o in ref.watch(wardOrdersProvider).value ?? const <WardOrder>[])
      if (o.state == OrderState.held || o.state == OrderState.stopped) o,
  ];
  return ref
      .watch(dosesProvider)
      .whenData(
        (all) => [
          for (final d in all)
            if (d.at == 13 * 60 &&
                !(d.end == DoseEnd.open && off.any((o) => o.bed == d.bed && sameMedicine(o.what, d.name))))
              d,
        ],
      );
});
