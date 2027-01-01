import 'package:emd_frame/emd_frame.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/desk/calls_controller.dart';
import 'package:emd_provider/features/desk/widgets/doctor_column.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/money_book.dart';
import 'package:emd_provider/shared/queue.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What must never go wrong at the desk: the right person, one token each, private stays private, nobody who owes or feels worse is lost.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String page, {StaffRole role = StaffRole.desk, Size? size}) => openPhone(
    tester,
    ProviderApp(role: role, first: page),
    size: size ?? const Size(390, 1500),
  );

  Future<void> back(Phone phone) async {
    await phone.tester.binding.handlePopRoute();
    await phone.wait();
  }

  List<Token> queue(Phone phone) => phone.memory.read(deskProvider).requireValue.tokens;
  String typed(Phone phone) => phone.tester.widget<EditableText>(find.byType(EditableText).first).controller.text;

  group('a walk-in', () {
    testWidgets('begins with nobody, also after a person was taken along and the page was left', (tester) async {
      final phone = await open(tester, '/desk');
      await phone.press(w.more);
      await phone.press(w.deskFind);
      await tester.enterText(find.byType(EditableText).first, 'Rohan');
      await phone.wait();
      await phone.press(RegExp('^Rohan Kadam'));
      await phone.press(w.deskGiveToken);
      expect(phone.page, 'fdWalkIn');
      expect(typed(phone), '90000 04417');
      await back(phone);
      await back(phone);
      await back(phone);
      expect(phone.page, 'fdToday');
      await phone.press(w.more);
      await phone.press(w.deskAddWalkIn);
      expect(phone.page, 'fdWalkIn');
      expect(typed(phone), isEmpty);
    });

    Future<void> choose(Phone phone, String name) async {
      await phone.tester.enterText(find.byType(EditableText).first, '90000 04417');
      await phone.wait();
      await phone.press(RegExp('^$name'));
    }

    testWidgets('who is in the queue of this doctor already gets that token, not a second one', (tester) async {
      final phone = await open(tester, '/desk/walk-in');
      final before = queue(phone).length;
      await choose(phone, 'Sushma Kadam');
      expect(find.text(w.deskInQueue('A15')), findsOneWidget);
      await phone.press(w.deskWhy('report'));
      await phone.press(RegExp(r'^Dr\. Arjun Kulkarni'));
      expect(find.textContaining(w.deskGiveToken), findsNothing);
      await phone.press(w.deskOpenToken('A15'));
      expect(find.text(w.deskArrived).evaluate().length + find.text(w.deskHere).evaluate().length, 1);
      expect(queue(phone), hasLength(before));
    });

    testWidgets('the same person can see a second doctor', (tester) async {
      final phone = await open(tester, '/desk/walk-in');
      await choose(phone, 'Sushma Kadam');
      await phone.press(w.deskWhy('report'));
      await phone.press(RegExp(r'^Dr\. Neha Sheikh'));
      await phone.press(RegExp('^Give a token'));
      expect(phone.page, 'fdToken');
      expect(queue(phone).last.line, 'B');
    });

    testWidgets('with a private reason keeps the name and the reason out of the queue', (tester) async {
      final phone = await open(tester, '/desk');
      await phone.press(w.more);
      await phone.press(w.deskAddWalkIn);
      await choose(phone, 'Rohan Kadam');
      await phone.press(w.deskWhy('private'));
      await phone.press(RegExp(r'^Dr\. Arjun Kulkarni'));
      await phone.press(RegExp('^Give a token'));
      final t = queue(phone).last;
      expect(t.private, isTrue);
      await back(phone);
      expect(phone.page, 'fdToday');
      expect(find.textContaining('Rohan Kadam'), findsNothing);
      expect(find.text(w.deskPrivate), findsOneWidget);
      phone.memory.listen(stillDueProvider(Firm.clinic), (_, _) {});
      await phone.wait();
      final due = phone.memory.read(stillDueProvider(Firm.clinic)).requireValue.firstWhere((d) => d.no == t.id);
      expect(due.who, isNot(contains('Rohan')));
    });
  });

  group('whoever owes', () {
    Future<Phone> seen(WidgetTester tester) async {
      final phone = await open(tester, '/desk');
      // Meena, Farhan and the one after him go in
      for (var i = 0; i < 3; i++) {
        await phone.press(RegExp('^Call A'));
      }
      expect(queue(phone).firstWhere((t) => t.id == 'A13').state, TokenState.done);
      return phone;
    }

    testWidgets('stays in sight after the visit', (tester) async {
      await seen(tester);
      expect(
        find.descendant(of: find.byType(DoctorColumn), matching: find.textContaining('Farhan Qureshi')),
        findsOneWidget,
      );
    });

    testWidgets('is found from the end of the day, with the way to take it', (tester) async {
      final phone = await seen(tester);
      await phone.press(RegExp('^${w.tab('fdClose')}'));
      await phone.press(RegExp('^${w.tillDue}'));
      expect(phone.page, 'fdDue');
      await phone.press(RegExp('^Farhan Qureshi'));
      expect(phone.page, 'fdFee');
      await phone.press(w.payPretend);
      expect(queue(phone).firstWhere((t) => t.id == 'A13').open, 0);
    });
  });

  group('whoever feels worse', () {
    testWidgets('stands on top of the notices, and the call list opens with that person', (tester) async {
      final phone = await open(tester, '/notices');
      final now = tester.getTopLeft(find.text(w.noticesNow)).dy;
      final dinesh = tester.getTopLeft(find.textContaining('Dinesh Lokhande')).dy;
      final farah = tester.getTopLeft(find.textContaining('Farah Khan')).dy;
      expect(now < dinesh && dinesh < farah, isTrue);
      await phone.press(RegExp('Dinesh Lokhande'));
      expect(phone.page, 'fdCalls');
      final call = phone.memory.read(openCallsProvider(Firm.clinic)).requireValue.first;
      expect((call.name, call.kind.name), ('Dinesh Lokhande', 'worse'));
      expect(find.text(w.deskWorseDanger), findsOneWidget);
    });

    testWidgets('is a call for the doctor at once, without waiting for the desk', (tester) async {
      await open(tester, '/notices', role: StaffRole.clinicDoctor);
      expect(find.textContaining('Dinesh Lokhande'), findsOneWidget);
    });
  });

  group('a locked screen', () {
    testWidgets('opens with the PIN only: no Back, no key of the phone', (tester) async {
      final phone = await open(tester, '/me');
      await phone.press(w.entryLock);
      expect(phone.page, 'stPin');
      expect(find.byType(BackKey), findsNothing);
      await back(phone);
      expect(phone.page, 'stPin');
      expect(find.text(w.entrySignOut), findsNothing);
      await tester.enterText(find.byType(EditableText), '2580');
      await phone.wait();
      expect(phone.page, 'fdToday');
    });

    testWidgets('takes digits at once, and waits after five wrong tries', (tester) async {
      final phone = await open(tester, '/me');
      await phone.press(w.entryLock);
      expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
      for (var i = 0; i < 5; i++) {
        await tester.enterText(find.byType(EditableText), '1111');
        await phone.wait();
      }
      expect(find.textContaining('Five wrong tries'), findsOneWidget);
      if (find.byType(EditableText).evaluate().isNotEmpty) await tester.enterText(find.byType(EditableText), '2580');
      await phone.wait();
      expect(phone.page, 'stPin', reason: 'not even the right one counts during the pause');
      await phone.wait(const Duration(seconds: 31));
      await tester.enterText(find.byType(EditableText), '2580');
      await phone.wait();
      expect(phone.page, 'fdToday');
    });
  });

  testWidgets('the next one is called without a scroll', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.desk, first: '/desk'),
      size: const Size(390, 844),
    );
    final call = find.widgetWithText(EmdButton, 'Call A12'), menu = find.byType(EmdTabBar);
    expect(tester.getRect(call).bottom, lessThanOrEqualTo(tester.getRect(menu).top));
    await phone.press('Call A12');
    expect(find.text('Call A13'), findsOneWidget);
  });
}
