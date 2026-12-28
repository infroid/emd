import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';

void main() {
  setUpAll(loadLetters);

  testWidgets('only what fits is shown, and topics change it on the phone', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'));
    expect(find.text('2 new for you'), findsOneWidget);
    expect(find.textContaining('Sleep and blood pressure'), findsNothing);
    await phone.press('Choose topics');
    await phone.press('Blood pressure');
    await phone.press('Done');
    expect(find.text('3 new for you'), findsOneWidget);
  });

  testWidgets('a study says how sure it is and that it is a sample, and is then read', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/research'));
    await phone.press(RegExp('^Sample: Walking'));
    expect(find.bySemanticsLabel(RegExp('How sure is this. Strong evidence, 3 of 4')), findsOneWidget);
    expect(find.text('Nobody yet'), findsOneWidget);
    await phone.press(RegExp('^Ask Dr'));
    expect(phone.page, 'chat');
  });

  testWidgets('a safety notice shows only for a medicine that is taken', (tester) async {
    final phone = await openPhone(
      tester,
      const PatientApp(first: '/research'),
      change: (_) {},
    );
    expect(find.text('None for your medicines'), findsOneWidget);
    phone.server.list('listMedicines').first['ingredient'] = 'Sampletinib 5 mg';
    phone.memory.invalidate(medicinesProvider);
    await phone.wait();
    expect(find.text('None for your medicines'), findsNothing);
    await phone.press(RegExp('One batch taken back'));
    expect(find.text('Never change a medicine alone'), findsOneWidget);
  });
}
