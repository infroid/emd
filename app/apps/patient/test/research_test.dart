import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/shared/research_fit.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart' show EmdPage;
import 'package:flutter/widgets.dart' show Offset, Size, ValueKey;

final _today = Day(2026, 6, 12);

ResearchItem _read(String id, {Day? added, Day? changed}) => ResearchItem(
  id: id,
  title: 'Does it help?',
  answer: 'A little.',
  points: const [
    ResearchPoint(text: 'It helped.', sources: [1]),
  ],
  conditions: const ['asthma'],
  studies: 3,
  people: 400,
  whoWasStudied: 'Adults',
  notKnown: 'How long it lasts',
  sources: const [
    ResearchSource(
      title: 'A paper',
      publisher: 'A journal',
      year: 2026,
      design: StudyDesign.review,
      url: 'https://doi.org/10.1000/x',
    ),
  ],
  addedOn: added ?? Day(2026, 6),
  changedOn: changed,
);

void main() {
  setUpAll(loadLetters);

  group('the read of today', () {
    final a = _read('a'), b = _read('b');

    test('is the first that is new, and the first one opened stays until tomorrow', () {
      expect(readOfTheDay([a, b], opened: const {}, today: _today), a);
      expect(readOfTheDay([a, b], opened: {'b': _today}, today: _today), b);
      expect(readOfTheDay([a, b], opened: {'b': _today}, today: _today.add(1)), a);
    });

    test('is none when all are read, until a page is written again', () {
      final opened = {'a': _today, 'b': _today};
      expect(readOfTheDay([a, b], opened: opened, today: _today.add(1)), isNull);
      final again = _read('b', changed: _today.add(1));
      expect(readOfTheDay([a, again], opened: opened, today: _today.add(1)), again);
    });
  });

  testWidgets('nothing is picked before the person said yes, then the newest page is the read of today', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'));
    expect(find.text('Short reads for you'), findsOneWidget);
    expect(phone.memory.read(readTopicsProvider), isNull);
    await phone.press('Use my Medical ID');
    expect(find.text('Does yoga help with sugar?'), findsOneWidget);
    expect(find.text('Diabetes'), findsOneWidget);
    expect(find.text('Asthma'), findsOneWidget);
    expect(
      find.text('Does low-sodium salt help?'),
      findsNothing,
      reason: 'high blood pressure is not on the Medical ID',
    );
  });

  testWidgets('"Not now" is an answer: no topic, and Home does not ask again', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/home'));
    await tester.ensureVisible(find.text('Short reads for you'));
    await phone.press('Short reads for you');
    await phone.press('Not now');
    expect(phone.page, 'home');
    expect(find.text('Short reads for you'), findsNothing);
    expect(find.text('Today’s read'), findsNothing);
  });

  testWidgets('topics of one’s own do not look at the Medical ID', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'));
    await phone.press('Choose topics myself');
    await phone.press('Blood pressure');
    await phone.press('Done');
    expect(find.text('Does low-sodium salt help?'), findsOneWidget);
    expect(find.text('Diabetes'), findsNothing);
    expect(phone.memory.read(readTopicsProvider)!.fromMedicalId, isFalse);
  });

  testWidgets('a page says how sure its source is, and that no doctor checked it, and is then read', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/home'));
    phone.memory.read(readTopicsProvider.notifier).useMedicalId();
    await phone.wait();
    expect(find.text('Today’s read'), findsOneWidget);
    await tester.ensureVisible(find.text('Next steps'));
    await phone.press(RegExp('^Does yoga help'));
    expect(phone.page, 'researchDetail');
    expect(find.bySemanticsLabel('How sure is this? Early signs, 1 of 3'), findsOneWidget);
    expect(find.text('Not checked by a doctor'), findsOneWidget);
    await phone.press('Back');
    expect(find.text('Today’s read'), findsNothing, reason: 'it was read');
    await tester.drag(find.byType(EmdPage), const Offset(0, 900));
    await phone.wait();
    await phone.press(RegExp('^Your health'));
    await tester.ensureVisible(find.text('Research'));
    await phone.press('Research');
    expect(find.text('Read again'), findsOneWidget);
  });

  testWidgets('every page and the list keep to the limits of the look', (tester) async {
    final wrong = <String, List<String>>{};
    for (final id in ['yoga', 'walk', 'remission', 'salt', 'homebp', 'breathing']) {
      final phone = await openPhone(tester, PatientApp(key: ValueKey(id), first: '/research/$id'));
      await loadPictures(tester);
      if (LookCount.of(tester).wrong(signs: true) case final all when all.isNotEmpty) wrong[id] = all;
      expect(phone.page, 'researchDetail');
    }
    expect(wrong, isEmpty);
    final phone = await openPhone(tester, const PatientApp(key: ValueKey('list'), first: '/research'));
    phone.memory.read(readTopicsProvider.notifier).useMedicalId();
    await phone.wait();
    expect(LookCount.of(tester).wrong(), isEmpty);
  });

  for (final (size, letters) in [(const Size(320, 640), 1.3), (const Size(412, 915), 2.0)]) {
    testWidgets('the list, Home and a page with a warning fit with letters of $letters', (tester) async {
      for (final page in ['/research', '/home', '/research/salt']) {
        final handle = tester.ensureSemantics();
        final phone = await openPhone(
          tester,
          PatientApp(key: ValueKey(page), first: page),
          size: size,
          letters: letters,
        );
        phone.memory.read(readTopicsProvider.notifier).useMedicalId();
        await phone.wait();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    });
  }

  testWidgets('without a grade in the papers it says so, and a doctor can be asked', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research/walk'));
    expect(find.bySemanticsLabel('Not graded'), findsOneWidget);
    expect(find.text('Not said'), findsOneWidget);
    await phone.press(RegExp('^Ask Dr'));
    expect(phone.page, 'chat');
  });

  testWidgets('a child gets no reads, only the safety notices', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'), change: (_) {});
    final child = PersonRequest(name: 'Aarav Patel', phone: '+910000000010', birthDate: Day(2014, 3, 14));
    await phone.answer(phone.memory.read(personRepository).save(child));
    await phone.wait();
    expect(find.text('Short reads for you'), findsNothing);
    expect(find.text('Safety notices'), findsOneWidget);
  });

  testWidgets('a safety notice shows only for a medicine that is taken, also before the choice', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'));
    expect(find.text('Safety notices'), findsNothing);
    phone.server.list('listMedicines').first['ingredient'] = 'Sampletinib 5 mg';
    phone.memory.invalidate(medicinesProvider);
    await phone.wait();
    await phone.press(RegExp('One batch taken back'));
    expect(find.text('Never change a medicine alone'), findsOneWidget);
  });
}
