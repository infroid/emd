import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'sample_desk.dart';

/// One thing that is measured, with the usual range of a grown-up. Outside of it a ward calls the doctor. Every number here is a sample,
/// for a clinician to confirm.
enum Vital {
  oxygen('%', 94, 100, 50, 100, Obj.lungs),
  pulse('', 60, 100, 20, 260, Obj.heart),
  breaths('', 12, 20, 4, 90, Obj.nose),
  heat('°C', 36, 37.5, 30, 44, Obj.thermometer),
  upper('mmHg', 100, 140, 50, 280, Obj.cuff),
  lower('mmHg', 60, 90, 25, 200, Obj.cuff),
  sugar('mg/dL', 70, 200, 20, 900, Obj.glucose),
  weight('kg', null, null, 1, 300, Obj.scale),
  height('cm', null, null, 30, 230, Obj.scale);

  const Vital(this.unit, this.lo, this.hi, this.least, this.most, this.obj);
  final String unit;

  /// Null: no number is out of range by itself, as with a weight.
  final double? lo, hi;

  /// Below or above it is a slip of the finger.
  final double least, most;
  final Obj obj;

  bool slip(double value) => value < least || value > most;
  bool off(double value) => (lo != null && value < lo!) || (hi != null && value > hi!);

  /// So far out that a doctor is told at once, in a clinic too.
  bool alarm(double value) => switch (this) {
    Vital.oxygen => value < 92,
    Vital.pulse => value < 45 || value > 130,
    Vital.breaths => value < 10 || value > 28,
    Vital.heat => value < 35 || value >= 39.5,
    Vital.upper => value < 90 || value >= 180,
    Vital.lower => value >= 120,
    Vital.sugar => value < 60 || value > 300,
    Vital.weight || Vital.height => false,
  };

  int get decimals => this == Vital.heat || this == Vital.weight ? 1 : 0;
}

/// The ranges above are those of a grown-up. For a child nothing is coloured and nothing is called normal.
bool grownUp(int? age) => age == null || age >= 18;

/// What was measured of one person, and when.
@immutable
class Measured {
  const Measured(this.values, {this.at, this.by});
  final Map<Vital, double> values;

  /// Null: some time before today.
  final DateTime? at;
  final String? by;

  /// "138/86". Null without both numbers.
  String? get pressure => values[Vital.upper] == null || values[Vital.lower] == null
      ? null
      : '${values[Vital.upper]!.round()}/${values[Vital.lower]!.round()}';

  /// Weight over height, for a grown-up.
  double? get bmi {
    final weight = values[Vital.weight], height = values[Vital.height];
    return weight == null || height == null ? null : weight / (height * height / 10000);
  }
}

/// The last values of somebody, by bed, by token or by visit.
final vitalsProvider = AsyncNotifierProvider<VitalsKeeper, Map<String, Measured>>(VitalsKeeper.new);

class VitalsKeeper extends SampleDesk<Map<String, Measured>> {
  static const usual = Measured({
    Vital.oxygen: 97,
    Vital.pulse: 78,
    Vital.breaths: 16,
    Vital.heat: 36.8,
    Vital.upper: 122,
    Vital.lower: 78,
  });

  @override
  Map<String, Measured> filled() {
    final today = ref.read(clockProvider).now();
    return {
      for (final bed in const ['306', '308', '309', '310', '311']) bed: usual,
      '307': Measured(
        const {
          Vital.oxygen: 91,
          Vital.pulse: 112,
          Vital.breaths: 24,
          Vital.heat: 38.4,
          Vital.upper: 104,
          Vital.lower: 62,
        },
        at: today.subtract(const Duration(minutes: 24)),
        by: 'Reshma Pawar',
      ),
      'v-sunita': Measured(
        const {Vital.upper: 138, Vital.lower: 86, Vital.pulse: 78, Vital.weight: 68, Vital.sugar: 164},
        at: today.subtract(const Duration(minutes: 12)),
        by: 'Ramesh Gawde',
      ),
      'v-kavya': Measured(
        const {Vital.weight: 24.5, Vital.height: 126, Vital.heat: 37.9},
        at: today.subtract(const Duration(minutes: 9)),
        by: 'Ramesh Gawde',
      ),
      // the last time they were here
      'A12': const Measured({Vital.upper: 126, Vital.lower: 82, Vital.pulse: 80}),
      'A14': const Measured({Vital.upper: 146, Vital.lower: 88, Vital.sugar: 158, Vital.weight: 61}),
      'C9': const Measured({Vital.weight: 9.1, Vital.height: 74}),
    };
  }

  @override
  Map<String, Measured> empty() => const {};

  Future<void> save(String id, Map<Vital, double> values, {String? by}) => change(
    (all) => {
      ...all,
      id: Measured({...?all[id]?.values, ...values}, at: ref.read(clockProvider).now(), by: by),
    },
  );
}

extension VitalWords on BuildContext {
  String vitalName(Vital v) => words.vitalName(v.name);

  /// "91%", "38.4 °C".
  String vitalShown(Vital v, double value) {
    final n = say.number(value, decimals: v.decimals);
    return v == Vital.oxygen ? '$n%' : '$n ${v.unit}'.trim();
  }

  /// What was asked for: "BP, sugar".
  String asked(Iterable<Vital> all) {
    final names = [
      for (final v in all)
        if (v != Vital.lower) v == Vital.upper ? words.vitalPressure : vitalName(v),
    ];
    return [for (final (i, n) in names.indexed) i == 0 || n == words.vitalPressure ? n : n.toLowerCase()].join(', ');
  }
}

/// The fields for some of the vitals, two in a row. In grey stands the last value. One that cannot be is asked about, never corrected.
class VitalFields extends StatelessWidget {
  const VitalFields(
    this.vitals, {
    super.key,
    required this.last,
    required this.typed,
    required this.onTyped,
    this.grownUp = true,
  });
  final List<Vital> vitals;
  final Measured? last;
  final Map<Vital, double> typed;

  /// Null: the field was emptied.
  final void Function(Vital vital, double? value) onTyped;
  final bool grownUp;

  @override
  Widget build(BuildContext context) => Column(
    spacing: EmdSpace.gap,
    children: [
      for (var i = 0; i < vitals.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: EmdSpace.gap,
          children: [for (final v in vitals.skip(i).take(2)) Expanded(child: _field(context, v))],
        ),
    ],
  );

  Widget _field(BuildContext context, Vital v) {
    final w = context.words, now = typed[v], before = last?.values[v];
    return EmdField(
      [context.vitalName(v), if (v.unit.isNotEmpty && v != Vital.lower) v.unit].join(', '),
      hint: before == null ? null : context.say.number(before, decimals: v.decimals),
      keyboard: const TextInputType.numberWithOptions(decimal: true),
      error: now == null
          ? null
          : v.slip(now)
          ? w.vitalSlip
          : grownUp && v.off(now)
          ? w.vitalOff
          : null,
      onChanged: (t) => onTyped(v, double.tryParse(t.replaceAll(',', '.'))),
    );
  }
}

/// A vital on the range of the ward.
class VitalLine extends StatelessWidget {
  const VitalLine(this.vital, this.value, {super.key});
  final Vital vital;
  final double value;

  @override
  Widget build(BuildContext context) {
    final tone = vital.off(value) ? Tone.bad : Tone.plain;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words.small(context.vitalName(vital)),
            end: Words(context.vitalShown(vital, value), strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(
            value,
            lo: vital.lo!,
            hi: vital.hi!,
            tone: tone,
            label: context.words.vitalRange(context.say.number(vital.lo!), context.say.number(vital.hi!, decimals: 1)),
          ),
        ],
      ),
    );
  }
}
