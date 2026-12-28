import 'package:emd_data/emd_data.dart';

/// What is missing or cannot be read in a [MedicineEntry].
enum MedicineGap { name, strength, amount, unit, times, length }

/// A medicine while the doctor types it.
class MedicineEntry {
  MedicineEntry(PrescribedMedicine? start)
    : name = start?.name ?? '',
      strength = start?.strength ?? '',
      amount = _plain(start?.amount),
      unit = start?.unit,
      times = {...?start?.times},
      food = start?.food,
      days = '${start?.days ?? ''}',
      ongoing = start?.ongoing ?? false,
      instructions = start?.instructions ?? '';

  String name, strength, amount, days, instructions;
  PrescribedUnit? unit;
  final Set<PrescribedTime> times;
  PrescribedFood? food;
  bool ongoing;

  late final amountStart = amount;

  /// "1", "0.5" or "1/2". Null when it cannot be read. A comma cannot: "1,000" could be one or a thousand.
  num? get amountOf {
    final parts = amount.trim().split('/').map((p) => num.tryParse(p.trim())).toList();
    if (parts.contains(null) || parts.length > 2 || parts.last! <= 0) return null;
    final value = parts.length == 2 ? parts.first! / parts.last! : parts.first!;
    if (value <= 0 || value > 1000) return null;
    return value == value.roundToDouble() ? value.round() : value;
  }

  /// With words of the doctor, such as "only when needed", there need not be fixed times or an amount.
  Set<MedicineGap> get gaps {
    final inWords = instructions.trim().isNotEmpty, typed = amount.trim().isNotEmpty;
    return {
      if (name.trim().isEmpty) MedicineGap.name,
      if (strength.trim().isEmpty) MedicineGap.strength,
      if (typed ? amountOf == null : !inWords) MedicineGap.amount,
      if (typed && unit == null) MedicineGap.unit,
      if (times.isEmpty && !inWords) MedicineGap.times,
      if (!ongoing && (int.tryParse(days) ?? 0) < 1) MedicineGap.length,
    };
  }

  PrescribedMedicine get medicine => PrescribedMedicine(
    name: name.trim(),
    strength: strength.trim(),
    amount: amountOf,
    unit: unit,
    times: times.isEmpty ? null : PrescribedTime.values.where(times.contains).toList(),
    food: food,
    days: ongoing ? null : int.tryParse(days),
    ongoing: ongoing,
    instructions: instructions.trim().isEmpty ? null : instructions.trim(),
  );

  static String _plain(num? n) => n == null ? '' : (n == n.roundToDouble() ? '${n.round()}' : '$n');
}
