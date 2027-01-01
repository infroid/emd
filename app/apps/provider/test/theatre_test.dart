import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/theatre.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _tall = Size(390, 2600);

/// The three stops in the theatre, and the way back to the ward.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Operation of(Phone phone, String bed) =>
      phone.memory.read(theatreProvider).requireValue.firstWhere((o) => o.bed == bed);

  bool isOpen(WidgetTester tester, String label) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).lastWhere((b) => b.words == label).onPressed != null;

  Future<Phone> stops(WidgetTester tester) => openPhone(
    tester,
    const ProviderApp(role: StaffRole.nurse, first: '/theatre/322'),
    size: _tall,
  );

  Future<void> answer(Phone phone, String line, String said) async {
    await phone.press(RegExp('^${w.nurseStopLine(line)}'));
    await phone.press(said);
  }

  testWidgets('the checklist begins at the first stop, and nothing is answered for the team', (tester) async {
    final phone = await stops(tester);
    expect(find.text(w.nurseStop('sleep')), findsOneWidget);
    expect(find.text(w.nurseAnswersLeft(5)), findsOneWidget);
    expect(of(phone, '322').said, isEmpty);
  });

  testWidgets('a line that does not apply is "Not needed" and does not stop the team', (tester) async {
    final phone = await stops(tester);
    for (final l in const ['person', 'consent', 'allergy', 'airway']) {
      await answer(phone, l, w.nurseYes);
    }
    await answer(phone, 'mark', w.nurseNo);
    expect(isOpen(tester, w.nurseStopTeam), isFalse);
    await answer(phone, 'mark', w.nurseNotNeeded);
    expect(isOpen(tester, w.nurseCloseStop), isTrue);
    await phone.press(w.nurseCloseStop);
    expect(find.text(w.nurseStop('cut')), findsOneWidget);
    expect(find.text(w.nurseAnswersLeft(5)), findsOneWidget);
  });

  testWidgets('whether it is the right person can never be "Not needed"', (tester) async {
    final phone = await stops(tester);
    await phone.press(RegExp('^${w.nurseStopLine('person')}'));
    expect(find.text(w.nurseNotNeeded), findsNothing);
  });

  testWidgets('the answers are still there when somebody opens the page again', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/theatre'),
      size: _tall,
    );
    await phone.press(RegExp('^Tarun Vaidya'));
    await phone.press(w.nurseOpenStops);
    await answer(phone, 'person', w.nurseYes);
    await phone.press('Back');
    await phone.press(w.nurseOpenStops);
    expect(find.text(w.nurseAnswersLeft(4)), findsOneWidget);
  });

  testWidgets('after waking up the patient goes back to the ward, and the ward board says so', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/theatre'),
      size: _tall,
    );
    await phone.answer(phone.memory.read(theatreProvider.notifier).move('310', TheatreStage.recovery));
    await phone.press(RegExp('^Lata Mane'));
    await phone.press(w.nurseBackOnWard);
    expect(of(phone, '310').stage, TheatreStage.back);
    final bed = phone.memory.read(wardProvider).requireValue.firstWhere((b) => b.no == '310');
    expect(bed.news, w.nurseBackAt('1:05 PM'));
  });
}
