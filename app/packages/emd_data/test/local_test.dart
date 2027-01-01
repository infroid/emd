import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  late Harness h;
  late List<Medicine> medicines;
  Medicine med(String id) => medicines.firstWhere((m) => m.id == id);
  setUp(() async {
    h = Harness();
    medicines = await h.load(medicinesProvider);
    h.app.listen(doseDayProvider, (_, _) {});
  });
  DoseDay today() => h.read(doseDayProvider).requireValue;

  test('the sample day has two of seven doses taken, and Omeprazole is next', () {
    expect(today().takenCount, 2);
    expect(today().plan, hasLength(7));
    expect(today().next!.medicine.name, 'Omeprazole');
  });

  test('a logged dose leaves the front page and the count, without a connection', () {
    h.server.switches.offline = true;
    expect(h.read(doseLog).log(med('med2'), h.clock.now(), planned: today().next), 11);
    expect(today().takenCount, 3);
    expect(today().next, isNull);
    expect(h.read(stockProvider)['med2']!.left, 11);
    expect(h.read(doseLog).lately('med2')!.at, h.clock.now());
  });

  test('a dose logged by mistake is taken back once, and the count is what it was', () {
    final log = h.read(doseLog)..log(med('med2'), h.clock.now(), planned: today().next);
    final dose = log.newest!;
    log
      ..takeBack(dose)
      ..takeBack(dose);
    expect(today().next!.medicine.id, 'med2');
    expect(h.read(stockProvider)['med2']!.left, 12);
    h.read(stockProvider.notifier).setLeft('med2', 0);
    log
      ..log(med('med2'), h.clock.now())
      ..takeBack(log.newest!);
    expect(h.read(stockProvider)['med2']!.left, 0, reason: 'nothing was taken from an empty box');
  });

  test('a dose of last night is still told just after midnight, one of this morning not the day after', () {
    final day = h.clock.now().indiaDay;
    h.read(doseLog).log(med('med4'), h.clock.now());
    h.clock.at = day.add(1).at(5);
    expect(h.read(doseLog).lately('med4'), isNull);
    h.read(doseLog).log(med('med4'), day.at(23 * 60 + 50));
    expect(h.read(doseLog).lately('med4'), isNotNull);
  });

  test('after a change of times the doses of today follow, and one that is gone counts as extra', () {
    final day = h.clock.now().indiaDay, before = today().takenCount;
    h.read(takenDosesProvider.notifier).follow('med1', {2: 1}, day);
    expect(today().takenCount, before - 1, reason: 'the morning dose is gone, tonight is not taken yet');
    expect(
      h.read(takenDosesProvider).where((d) => d.medicineId == 'med1' && d.at.indiaDay == day).single.planned,
      isNull,
    );
  });

  test('a count never falls below nothing, and running low is told at the level the person chose', () {
    h.read(doseLog)
      ..log(med('med5'), h.clock.now())
      ..log(med('med5'), h.clock.now());
    expect(h.read(stockProvider)['med5']!.left, 0);
    final stocks = h.read(stockProvider.notifier);
    expect(runsLow(med('med2'), stocks.of('med2')), isFalse);
    stocks.setAlert('med2', 12);
    expect(runsLow(med('med2'), stocks.of('med2')), isTrue);
  });

  test('the doses of a deleted medicine go with it', () {
    h.read(takenDosesProvider.notifier).forget('med1');
    expect(h.read(takenDosesProvider).map((d) => d.medicineId), isNot(contains('med1')));
    expect(today().takenCount, 1);
  });

  test('two weeks of doses are counted from what was logged', () {
    final one = h.read(doseHistoryProvider('med1'))!;
    expect((one.taken, one.planned), (26, 28));
    expect(one.shares.where((s) => s < 1), [.5, .5]);
    expect(h.read(doseHistoryProvider('med5')), isNull);
  });

  test('typed steps count instead of those of the watch, a new glucose value is added', () {
    final readings = h.read(readingsProvider.notifier);
    MeasureNow steps() => h.read(measureProvider('steps'));
    final days = steps().readings.length;
    readings.add(measureOf('steps'), 7000);
    expect((steps().last!.value, steps().readings.length), (7000, days));
    readings.add(measureOf('steps'), 7100);
    expect((steps().last!.value, steps().readings.length), (7100, days));
    final before = h.read(readingsProvider).length;
    readings.add(measureOf('glucose'), 104);
    expect(h.read(readingsProvider), hasLength(before + 1));
    expect(h.read(measureProvider('glucose')).off, isFalse);
  });

  test('a wrong reading and a goal can be taken back', () {
    final readings = h.read(readingsProvider.notifier);
    readings.add(measureOf('steps'), 70000);
    readings.remove(h.read(measureProvider('steps')).last!);
    expect(h.read(measureProvider('steps')).last!.value, 6420, reason: 'the count of the watch is still there');
    h.read(targetsProvider.notifier).remove('steps');
    expect(h.read(measureProvider('steps')).look, Look.plain);
  });

  test('the source that the person puts first counts', () {
    expect(h.read(measureProvider('steps')).last!.value, 6420);
    h.read(sourceOrderProvider.notifier).putFirst(Source.phone);
    expect(h.read(measureProvider('steps')).last!.value, 6050);
    expect(
      h.read(measureProvider('steps')).recent(),
      everyElement(predicate<Reading>((r) => r.source == Source.phone)),
    );
  });

  test('an answer the person changed takes the place of the first one, and of no other', () {
    final readings = h.read(readingsProvider.notifier), energy = measureOf('energy');
    readings.add(energy, 2);
    final first = h.read(measureProvider('energy')).last!, before = h.read(readingsProvider).length;
    readings.add(energy, 0, insteadOf: first);
    expect(h.read(readingsProvider), hasLength(before));
    expect(h.read(readingsProvider), isNot(contains(first)));
    expect(h.read(measureProvider('energy')).last!.value, 0);
  });

  test('the topics that need a look are the ones with an alert or a value that is too old', () {
    final topics = {for (final t in h.read(topicsProvider)) t.topic: t.look};
    expect(topics[Topic.glucose], Look.off);
    expect(topics[Topic.labs], Look.off, reason: 'vitamin D is below the range of the lab');
    expect(topics[Topic.checks], Look.old);
    expect(topics[Topic.body], Look.old);
    expect(topics[Topic.heart], isNot(Look.off));
    expect(topics[Topic.sleep], isNot(Look.off));
  });

  test('a reminder without a day is off', () {
    final r = h.read(remindersProvider).first;
    expect(r.copyWith(days: {}).on, isFalse);
  });

  test('searches are kept once, the newest first, six at most', () {
    final keep = h.read(phoneSettingsProvider.notifier);
    for (final s in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'B']) {
      keep.searchedFor(s);
    }
    expect(h.read(phoneSettingsProvider).searches, ['B', 'g', 'f', 'e', 'd', 'c']);
  });
}
