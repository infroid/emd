import 'package:emd_api/emd_api.dart' show Day;

/// Body mass index, one decimal.
double bmi({required double weightKg, required double heightCm}) {
  final m = heightCm / 100;
  return (weightKg / (m * m) * 10).roundToDouble() / 10;
}

/// Full years on [today].
int ageOn(Day today, Day born) {
  final before = today.month < born.month || (today.month == born.month && today.day < born.day);
  return today.year - born.year - (before ? 1 : 0);
}
