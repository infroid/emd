import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/visits/people_controller.dart';
import 'package:emd_provider/features/visits/visits_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What a doctor says on the phone while the nurse stands at a home: an order, and an answer to a dangerous value.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  HomeVisit visitOf(Phone phone, String id) =>
      phone.memory.read(homeDayProvider(HomeCarer.nurse)).requireValue.firstWhere((v) => v.id == id);
  bool isOpen(WidgetTester tester, String words) =>
      tester.widgetList<EmdButton>(find.byType(EmdButton)).lastWhere((b) => b.words == words).onPressed != null;
  Finder field(String name) => find.descendant(
    of: find.byWidgetPredicate((f) => f is EmdField && f.name == name),
    matching: find.byType(EditableText),
  );
  Future<void> type(Phone phone, WidgetTester tester, String name, String text) async {
    await tester.enterText(field(name), text);
    await phone.wait();
  }

  Future<Phone> atHome(WidgetTester tester, String id) async {
    final phone = await openPhone(
      tester,
      ProviderApp(role: StaffRole.ownNurse, first: '/home-visits/at/$id'),
      size: const Size(390, 2600),
    );
    await phone.press(w.visitsStep('planned'));
    await phone.press(w.visitsStep('onWay'));
    return phone;
  }

  testWidgets('an order by phone is read back and checked against the allergy, and opens the drip', (tester) async {
    final phone = await atHome(tester, 'h-vimal');
    await phone.press(RegExp('^${w.visitsTask('drip')}'));
    await phone.press(w.orderPhoneTitle);
    await type(phone, tester, w.orderWhat, 'Amoxicillin 1 g');
    await type(phone, tester, w.visitsHow, 'In 100 ml, over 30 minutes');
    await type(phone, tester, w.visitsWhoOrdered, 'Dr. Meera Nair');
    await phone.press(w.orderReadBack);
    expect(isOpen(tester, w.orderWriteDown), isFalse, reason: 'nobody has asked about allergies');
    await phone.press(w.orderAskAllergy);
    await type(phone, tester, w.lineMedicine, 'Penicillin');
    await phone.press(w.save);
    expect(isOpen(tester, w.orderWriteDown), isFalse, reason: 'amoxicillin belongs to penicillin');
    await type(phone, tester, w.orderWhat, 'Normal saline 500 ml');
    await phone.press(w.orderWriteDown);
    final order = visitOf(phone, 'h-vimal').tasks.last.order!;
    expect((order.what, order.by, order.byPhone), ('Normal saline 500 ml', 'Dr. Meera Nair', true));
    await phone.press(w.visitsRightPerson('Vimal Shah', 79));
    await phone.press(w.visitsRightStrip);
    await phone.press(w.visitsGiven);
    expect(visitOf(phone, 'h-vimal').tasks.last.done, isTrue);
  });

  Future<Phone> pressure(WidgetTester tester, String upper, String lower) async {
    final phone = await atHome(tester, 'h-vimal');
    await phone.press(RegExp('^${w.visitsTask('vitals')}'));
    await tester.enterText(find.byType(EditableText).at(4), upper);
    await tester.enterText(find.byType(EditableText).at(5), lower);
    await phone.wait();
    await phone.press(w.nurseSaveAndCall);
    return phone;
  }

  testWidgets('a dangerous value keeps the visit open until it is written down who was told', (tester) async {
    final phone = await pressure(tester, '190', '125');
    expect(find.textContaining('190/125'), findsWidgets);
    expect(find.text(w.visitsTold('none')), findsNothing, reason: 'this cannot wait');
    await tester.tapAt(const Offset(195, 20)); // closes the sheet without an answer
    await phone.wait();
    await phone.press(RegExp('^${w.visitsTask('drip')}'));
    await phone.press(w.visitsLeaveOut);
    expect(visitOf(phone, 'h-vimal').left, 1, reason: 'nobody was told');
    expect(isOpen(tester, w.visitsLeft(1)), isFalse);
    expect(find.text(w.visitsNotPossible), findsNothing, reason: 'nor by the back door');
    await phone.press(RegExp('^${w.visitsTask('vitals')}'));
    await phone.press(w.visitsTold('doctor'));
    expect(isOpen(tester, w.save), isFalse, reason: 'what did they say?');
    await type(phone, tester, w.visitsSaid, 'Hospital today');
    await phone.press(w.save);
    expect(visitOf(phone, 'h-vimal').left, 0);
    expect(find.textContaining('Hospital today'), findsOneWidget);
    await phone.press(w.visitsFinish);
    await phone.press(w.visitsWay('cash'));
    final past = phone.memory.read(homePeopleProvider).requireValue.firstWhere((p) => p.name == 'Vimal Shah').past;
    expect(past.first.note, allOf(contains('190/125'), contains('Hospital today')));
  });

  testWidgets('a value that is only a little off may wait, with a word why', (tester) async {
    final phone = await pressure(tester, '150', '92');
    await phone.press(w.visitsTold('none'));
    await type(phone, tester, w.visitsSaid, 'Always like this');
    await phone.press(w.save);
    expect(visitOf(phone, 'h-vimal').tasks.first.told, isNotNull);
  });
}
