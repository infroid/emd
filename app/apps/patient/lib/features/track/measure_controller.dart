import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The last 14 values of a measure in numbers.
class Fortnight {
  Fortnight(this.now) : readings = now.recent();
  final MeasureNow now;

  /// Oldest first.
  final List<Reading> readings;

  Iterable<num> get _values => readings.map((r) => r.value);
  num get least => _values.reduce((a, b) => a < b ? a : b);
  num get most => _values.reduce((a, b) => a > b ? a : b);
  double get mean => now.mean();
  double get secondMean => readings.fold<num>(0, (sum, r) => sum + (r.low ?? 0)) / readings.length;
  int get goalMet => _values.where((v) => v >= (now.target?.goal ?? double.infinity)).length;

  /// How many lie inside the band.
  int get inside => readings
      .where(
        (r) =>
            MeasureNow(measure: now.measure, readings: [r], now: now.now, target: now.target).against == Against.inside,
      )
      .length;
  List<double> get series => [for (final v in _values) v.toDouble()];
}

/// Weight in kg by height in metres, squared. Null when the Medical ID has no height or could not be loaded.
final bmiProvider = Provider.autoDispose<double?>((ref) {
  final height = ref.watch(medicalIdProvider).value?.heightCm;
  final weight = ref.watch(measureProvider('weight')).last?.value;
  return height == null || height <= 0 || weight == null ? null : weight / (height * height / 10000);
});

/// The part of the body map a measure belongs to. For a clinician to confirm.
BodyPartId? bodyPartOf(Measure m) => switch (m.id) {
  'hr' || 'ecg' || 'hrv' || 'ldl' => BodyPartId.heart,
  'bp' => BodyPartId.arteries,
  'glucose' || 'glucoseAfter' || 'hba1c' || 'weight' || 'waist' => BodyPartId.metabolism,
  'oxygen' || 'breaths' || 'peakFlow' => BodyPartId.lungs,
  'steps' || 'activeMinutes' || 'protein' => BodyPartId.muscles,
  'temp' || 'fluShot' => BodyPartId.immuneSystem,
  'eyeCheck' => BodyPartId.vision,
  'dentist' => BodyPartId.mouth,
  'footCheck' => BodyPartId.nerves,
  'vitaminD' => BodyPartId.skeleton,
  'tsh' => BodyPartId.hormones,
  'creatinine' => BodyPartId.kidneys,
  'haemoglobin' => BodyPartId.circulation,
  'appetite' || 'water' => BodyPartId.digestion,
  'sleep' || 'sleepDeep' || 'sleepSaid' || 'mood' || 'energy' || 'stress' || 'headache' || 'dizzy' => BodyPartId.brain,
  _ => null,
};

/// The person can aim for a total of the day, a length of sleep or a weight. A band, such as one for sugar, is set by a doctor.
bool canAimFor(Measure m) => m.shape == Shape.dayTotal || m.id == 'sleep' || m.id == 'weight';
