import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'sample_desk.dart';
import 'vital_limits.dart';

export 'vital_limits.dart';

/// What was measured of one person, and when.
@immutable
class Measured {
  const Measured(this.values, {this.at, this.by, this.before = const {}});
  final Map<Vital, double> values;

  /// When the last ones were measured. Null: some time before today.
  final DateTime? at;
  final String? by;

  /// The values that are older than [at], and when each was measured.
  final Map<Vital, DateTime?> before;

  DateTime? timeOf(Vital v) => before.containsKey(v) ? before[v] : at;

  /// Only what was measured at [at].
  Map<Vital, double> get fresh => {
    for (final MapEntry(:key, :value) in values.entries)
      if (!before.containsKey(key)) key: value,
  };

  /// Without what is from some time before today. For a paper or a dose, where an old weight must not pass for a new one.
  Measured get ofToday => Measured(
    {
      for (final MapEntry(:key, :value) in values.entries)
        if (timeOf(key) != null) key: value,
    },
    at: at,
    by: by,
    before: {for (final MapEntry(:key, :value) in before.entries) key: ?value},
  );

  /// New values beside the old ones. An old one keeps its own time.
  Measured and(Map<Vital, double> now, {required DateTime at, String? by}) => Measured(
    {...values, ...now},
    at: at,
    by: by,
    before: {
      for (final v in values.keys)
        if (!now.containsKey(v)) v: timeOf(v),
    },
  );

  /// "138/86". Both numbers belong to one moment: without the lower one of that time it is "138". Null without the upper one.
  String? get pressure {
    final upper = values[Vital.upper], lower = values[Vital.lower];
    if (upper == null) return null;
    final pair = lower != null && timeOf(Vital.lower) == timeOf(Vital.upper);
    return pair ? '${upper.round()}/${lower.round()}' : '${upper.round()}';
  }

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
    (all) => {...all, id: (all[id] ?? const Measured({})).and(values, at: ref.read(clockProvider).now(), by: by)},
  );
}

extension VitalWords on BuildContext {
  String vitalName(Vital v) => words.vitalName(v.name);

  /// "91%", "38.4 °C".
  String vitalShown(Vital v, double value) {
    final n = say.number(value, decimals: v.decimals);
    return v == Vital.oxygen ? '$n%' : '$n ${v.unit}'.trim();
  }

  /// The values that [which] picks, each with when it was measured: "BP 196/112", "Oxygen 91%".
  List<(String, DateTime?)> vitalsSaid(Measured m, bool Function(Vital v, double value) which) {
    String name(Vital v) {
      final pair = m.timeOf(Vital.lower) == m.timeOf(Vital.upper) && m.values.containsKey(Vital.upper);
      if (v == Vital.upper || (v == Vital.lower && pair)) return '${words.vitalPressure} ${m.pressure}';
      return '${vitalName(v)} ${vitalShown(v, m.values[v]!)}';
    }

    return {
      for (final MapEntry(:key, :value) in m.values.entries)
        if (which(key, value)) (name(key), m.timeOf(key)),
    }.toList();
  }

  /// What is too high or too low for that age. An older value says from when it is.
  List<String> offSaid(Measured m, int? age) => [
    for (final (what, at) in vitalsSaid(m, (v, value) => v.red(value, age)))
      at == null || at == m.at ? what : '$what, ${say.time(at)}',
  ];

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
    this.age,
  });
  final List<Vital> vitals;
  final Measured? last;
  final Map<Vital, double> typed;

  /// Null: the field was emptied.
  final void Function(Vital vital, double? value) onTyped;
  final bool grownUp;

  /// Of a child: then a value turns red at the limits for that age.
  final int? age;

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
          : !grownUp && age != null && v.alarm(now, age)
          ? w.vitalOverAge
          : null,
      onChanged: (t) => onTyped(v, double.tryParse(t.replaceAll(',', '.'))),
    );
  }
}

/// A vital on the range of the ward.
class VitalLine extends StatelessWidget {
  const VitalLine(this.vital, this.value, {super.key, this.time});
  final Vital vital;
  final double value;

  /// When, for a value that is older than the others beside it.
  final String? time;

  @override
  Widget build(BuildContext context) {
    final tone = vital.off(value) ? Tone.bad : Tone.plain;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words.small([context.vitalName(vital), ?time].join(', ')),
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
