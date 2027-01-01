import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the apps say of a medicine before somebody signs it: is the name known, does an allergy forbid it, is it too much in a day.
/// The names and the limits are from Indian sources (`docs/findings/dose-limits.md`), for a clinician to confirm.
void main() {
  PrescribedMedicine tablet(String name, String strength, {num amount = 1, int times = 1}) => PrescribedMedicine(
    name: name,
    strength: strength,
    amount: amount,
    unit: PrescribedUnit.tablet,
    times: PrescribedTime.values.take(times).toList(),
    ongoing: true,
  );

  group('a name', () {
    test('of the national list, or of a brand that is known, is known', () {
      for (final name in [
        'Metformin',
        'amoxicillin 500',
        'Amoxicillin + Clavulanic acid',
        'Dolo 650',
        'Diclofenac sodium SR',
        'Augmentin 625',
        'Salbutamol nebules',
        'Normal saline',
        'Budesonide inhaler',
        'Piperacillin tazobactam',
        'Dextrose 5%',
        '5% dextrose',
        'NS',
        'DNS',
        'RL',
        'KCl',
        'Rosuvastatin 10 mg',
        'Sitagliptin + Metformin',
        'Packed red cells',
      ]) {
        expect(medicineIsKnown(name), isTrue, reason: name);
      }
    });

    test('that nobody has listed is not known, also when a part of it is', () {
      for (final name in ['Mox', 'Mox 500', 'Cotrim DS', 'Crocin Cold', 'Metformin + Zyx', 'banana', '', '500']) {
        expect(medicineIsKnown(name), isFalse, reason: name);
      }
    });

    test('is known by what is inside, when the doctor says it', () {
      expect(medicineIsKnown('Mox 500 (amoxicillin)'), isTrue);
      expect(medicineIsKnown('Mox 500 (moxin)'), isFalse);
      expect(allergyHits('penicillin', 'Mox 500 (amoxicillin)'), isTrue);
      expect(sameMedicine('Glycon (metformin)', 'Glycomet'), isTrue);
      expect(sameMedicine('NS', 'Normal saline'), isTrue);
    });
  });

  group('a day of it', () {
    DayDose? of(List<PrescribedMedicine> lines, {int? age = 40, double? kg}) =>
        dayDose(lines.first.name, [for (final m in lines) (m.name, mgPerDay(m))], age: age, kg: kg);

    test('is held against the highest dose for an adult', () {
      final much = of([tablet('Paracetamol', '6500 mg', amount: 4, times: 4)])!;
      expect((much.perDay, much.most, much.over), (104000, 4000, true));
      expect(of([tablet('Paracetamol', '1 g', times: 4)])!.over, isFalse);
      expect(of([tablet('Metformin', '1000 mg', times: 2)])!.over, isFalse);
      expect(of([tablet('Amlodipine', '20 mg')])!.over, isTrue);
    });

    test('goes by the weight for a child, and is not checked without one', () {
      final child = tablet('Paracetamol', '1000 mg', amount: 2, times: 2);
      final much = of([child], age: 8, kg: 24.5)!;
      expect((much.most, much.perKg, much.over), (1470, 60, true));
      expect(of([tablet('Paracetamol', '250 mg', times: 4)], age: 8, kg: 24.5)!.over, isFalse);
      expect(of([child], age: 8), isNull);
      expect(
        of([tablet('Metformin', '500 mg')], age: 8, kg: 24.5),
        isNull,
        reason: 'no limit for a child in the sources',
      );
      expect(
        of([tablet('Paracetamol', '500 mg', times: 4)], age: 16, kg: 90)!.most,
        4000,
        reason: 'never more than an adult',
      );
    });

    test('counts all lines with the same ingredient', () {
      final much = of([tablet('Dolo', '650 mg', times: 3), tablet('Paracetamol', '1000 mg', times: 3)])!;
      expect((much.perDay, much.over), (4950, true));
    });

    test('is not checked when something is not certain', () {
      expect(of([tablet('Mox', '500 mg')]), isNull);
      expect(of([tablet('Budesonide', '200 mcg')]), isNull, reason: 'no limit in the sources');
      expect(of([tablet('Combiflam', '400 mg', times: 3)]), isNull, reason: 'two medicines in one');
      expect(of([tablet('Paracetamol', '500 mg', times: 3)], age: null), isNull);
      const asNeeded = PrescribedMedicine(
        name: 'Paracetamol',
        strength: '650 mg',
        instructions: 'For fever',
        ongoing: true,
      );
      expect(of([asNeeded]), isNull);
    });

    test('of a syrup goes by what is in a spoon', () {
      const syrup = PrescribedMedicine(
        name: 'Paracetamol',
        strength: '250 mg/5 ml',
        amount: 10,
        unit: PrescribedUnit.ml,
        times: [PrescribedTime.morning, PrescribedTime.night],
        days: 3,
        ongoing: false,
      );
      expect(of([syrup], age: 8, kg: 24.5)!.perDay, 1000);
    });
  });
}
