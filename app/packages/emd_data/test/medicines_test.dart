import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _new = MedicineInput(
  name: 'Paracetamol',
  form: MedicineForm.tablet,
  strength: '500 mg',
  schedule: MedicineSchedule(kind: MedicineScheduleKind.asNeeded),
);

void main() {
  late Harness h;
  late MedicinesRepository repo;
  setUp(() {
    h = Harness();
    repo = h.read(medicinesRepository);
  });

  test('a new medicine joins the ones taken now, once per key', () async {
    final first = await repo.add(_new, key: 'k1'), again = await repo.add(_new, key: 'k1');
    expect(again.id, first.id);
    final now = [
      for (final m in await h.load(medicinesProvider))
        if (m.status == MedicineStatus.active) m,
    ];
    expect(now, hasLength(10));
    expect(now.last.name, 'Paracetamol');
  });

  test('a form with holes comes back with the fields', () async {
    const bad = MedicineInput(
      name: ' ',
      form: MedicineForm.tablet,
      strength: '500',
      schedule: MedicineSchedule(kind: MedicineScheduleKind.asNeeded),
    );
    await expectLater(
      repo.add(bad, key: 'k'),
      refused('invalid_fields', {'name': 'required', 'strength': 'number_and_unit_needed'}),
    );
  });

  test('a finished medicine keeps its place in the past and loses its cheaper version', () async {
    await repo.setStatus('med2', MedicineStatus.finished);
    expect((await h.load(genericOffersProvider)).map((o) => o.medicineId), isNot(contains('med2')));
    await repo.delete('med2');
    await expectLater(repo.setStatus('med2', MedicineStatus.active), refused('medicine_not_found'));
  });

  test('nobody switches to a version without a record that it is the same', () async {
    await expectLater(repo.chooseGeneric('gen2', use: true), refused('no_approval_record'));
    await expectLater(repo.chooseGeneric('gen5', use: true), refused('product_differs'));
  });

  test('the diet partner gets what was shown, or nothing', () async {
    final seen = await h.load(dietSharePreviewProvider);
    expect(seen.allergies, ['Peanuts'], reason: 'the one to penicillin says nothing about food');
    expect([for (final m in seen.medicines) m.name], ['Metformin', 'Insulin glargine']);
    final sent = await repo.shareForDiet(seen, key: 'k');
    expect(sent.allergies, seen.allergies);
    expect(sent.endsAt.difference(sent.sharedAt), const Duration(minutes: 15));
    await repo.setStatus('med1', MedicineStatus.finished);
    await expectLater(repo.shareForDiet(seen, key: 'k2'), refused('details_changed'));
  });
}
