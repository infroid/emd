import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/nurse/care_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/calls.dart';
import 'package:emd_provider/shared/queue.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/vitals.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _tall = Size(390, 2600);

/// A dangerous value never gets lost: not by closing a page, not because one number is missing, not because it is a child.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> measure(WidgetTester tester, String token, List<String> values) async {
    final phone = await openPhone(
      tester,
      ProviderApp(role: StaffRole.clinicNurse, first: '/ward/vitals/$token'),
      size: _tall,
    );
    for (final (i, v) in values.indexed) {
      if (v.isNotEmpty) await tester.enterText(find.byType(EditableText).at(i), v);
    }
    await phone.wait();
    await phone.press(w.save);
    return phone;
  }

  testWidgets('only the upper pressure was typed: the page opens and shows that one number', (tester) async {
    final phone = await measure(tester, 'A12', ['190']);
    expect(phone.page, 'nuHigh');
    expect(tester.takeException(), isNull);
    expect(find.text('190'), findsOneWidget, reason: 'not 190/82, the 82 is from the last visit');
  });

  testWidgets('whoever closes the alarm finds it on top of the queue until the doctor was told', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.clinicNurse, first: '/vitals'),
      size: _tall,
    );
    await phone.press(RegExp('^Lata Pawar'));
    await tester.enterText(find.byType(EditableText).at(0), '196');
    await tester.enterText(find.byType(EditableText).at(1), '112');
    await phone.wait();
    await phone.press(w.save);
    expect(phone.page, 'nuHigh');
    await phone.wait(const Duration(seconds: 6)); // until "Vitals saved" has gone
    await phone.press('Close');
    expect(phone.page, 'nuQueue');
    expect(phone.memory.read(untoldProvider), {'A14'});
    expect(find.text('BP 196/112'), findsOneWidget);
    expect(find.text(w.nurseTell('Dr. Kulkarni')), findsOneWidget);
  });

  testWidgets('the queue shows the alarm first, and telling the doctor ends it and puts the patient next', (
    tester,
  ) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.clinicNurse, first: '/vitals'),
      size: _tall,
    );
    await phone.answer(
      phone.memory.read(vitalsProvider.notifier).save('A14', const {Vital.upper: 196, Vital.lower: 112}),
    );
    expect(find.text('BP 196/112'), findsOneWidget);
    await phone.press(w.nurseTell('Dr. Kulkarni'));
    expect(phone.page, 'nuHigh');
    await phone.press(w.nurseTell('Dr. Kulkarni'));
    expect(phone.memory.read(untoldProvider), isEmpty);
    expect(phone.memory.read(waitingProvider).requireValue.firstWhere((p) => p.token == 'A14').done, isTrue);
    expect(phone.memory.read(callsProvider).requireValue.first.what, 'BP 196/112');
    final desk = phone.memory.read(deskProvider).requireValue;
    expect(desk.next(desk.doctors.first)!.id, 'A14', reason: 'goes in next, not only in words');
  });

  testWidgets('a child: fast breathing for the age calls the doctor', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.clinicNurse, first: '/ward/vitals/C9'),
      size: _tall,
    );
    await phone.press(RegExp('^${w.nurseMeasureMore}'));
    await tester.enterText(find.bySemanticsLabel(RegExp('^Breaths a minute')).first, '46');
    await phone.wait();
    expect(find.text(w.vitalOverAge), findsOneWidget);
    await phone.press(w.save);
    expect(phone.page, 'nuHigh');
    expect(find.text('46'), findsOneWidget);
  });

  testWidgets('one new value does not make the old ones new', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.nurse, first: '/ward/vitals/307'),
      size: _tall,
    );
    final old = phone.memory.read(vitalsProvider).requireValue['307']!.at;
    await tester.enterText(find.byType(EditableText).at(3), '37.0');
    await phone.wait();
    await phone.press(w.save);
    final now = phone.memory.read(vitalsProvider).requireValue['307']!;
    expect((now.timeOf(Vital.oxygen), now.timeOf(Vital.heat)), (old, phone.clock.now()));
    final bed = phone.memory.read(wardProvider).requireValue.firstWhere((b) => b.no == '307');
    expect(bed.news, 'Oxygen 91%, 12:41 PM', reason: 'the board says when the oxygen was measured');
    expect(bed.state, PlaceState.bad);
  });
}
