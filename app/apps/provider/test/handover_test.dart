import 'package:emd_data/emd_data.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/chart.dart';
import 'package:emd_provider/shared/orders.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/vitals.dart';
import 'package:emd_provider/shared/ward.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

const _tall = Size(390, 2600);

/// The handover is read from the chart at that moment, and the check of the shift can be seen again.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();

  Future<Phone> open(WidgetTester tester, String first) => openPhone(
    tester,
    ProviderApp(role: StaffRole.nurse, first: first),
    size: _tall,
  );

  testWidgets('each patient of mine stands in the handover, by name', (tester) async {
    final phone = await open(tester, '/ward/handover');
    final mine = phone.memory.read(wardProvider).requireValue.where((b) => b.mine);
    expect(mine, hasLength(7));
    for (final b in mine) {
      expect(find.text(b.name!), findsOneWidget);
    }
    expect(find.textContaining('Oxygen 91%'), findsOneWidget);
    expect(find.textContaining('Theatre at 2:30 PM'), findsOneWidget);
    expect(find.textContaining('Not given: Pantoprazole'), findsOneWidget);
  });

  testWidgets('a good reading, a new order and the check of the shift are in the handover at once', (tester) async {
    final phone = await open(tester, '/ward/handover');
    final m = phone.memory, now = m.read(clockProvider).now();
    await phone.answer(m.read(assessmentsProvider.future));
    const good = {Vital.oxygen: 97.0, Vital.pulse: 80.0, Vital.breaths: 16.0, Vital.heat: 36.8};
    await phone.answer(m.read(vitalsProvider.notifier).save('307', {...good, Vital.upper: 120, Vital.lower: 78}));
    await phone.answer(
      m
          .read(wardOrdersProvider.notifier)
          .add(WardOrder('new', '308', OrderKind.medicine, 'Furosemide', dose: '40 mg', by: 'Dr. Meera Nair', at: now)),
    );
    await phone.answer(
      m
          .read(assessmentsProvider.notifier)
          .save('311', Assessment(now, 'Reshma Pawar', pain: 6, falls: const {'fell'}, sore: 'Left heel')),
    );
    await phone.wait();
    expect(find.textContaining('Oxygen 91%'), findsNothing);
    expect(find.textContaining('New: Furosemide 40 mg'), findsOneWidget);
    expect(find.textContaining('Pain 6 of 10, fell this year, sore skin: Left heel'), findsOneWidget);
  });

  testWidgets('the check of the shift stands on the bed page, in the chart and above the next check', (tester) async {
    final phone = await open(tester, '/ward/bed/307');
    final said = find.textContaining('Pain 3 of 10, needs help to walk');
    expect(said, findsOneWidget);
    await phone.press(RegExp('^${w.checkShift}'));
    expect(phone.page, 'nuFirst');
    expect(said, findsOneWidget);
    await phone.press(w.checkNoPain);
    await phone.press(w.save);
    expect(phone.page, 'nuBed');
    expect(said, findsNothing);
    expect(find.textContaining(w.checkNoPain), findsOneWidget);
    await phone.press(w.chart);
    await phone.press(w.chartPart('notes'));
    expect(find.textContaining(w.checkNoPain), findsOneWidget);
  });
}
