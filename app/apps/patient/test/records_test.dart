import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/records/upload_controller.dart';
import 'package:emd_test/emd_test.dart';

void main() {
  setUpAll(loadLetters);

  /// How long a toast lies over the keys at the top.
  const toast = Duration(seconds: 6);

  /// What the server holds, asked past the app.
  List<Map<String, dynamic>> shares(Phone phone) => phone.server.list('listRecordShares');
  int records(Phone phone) => phone.server.list('listRecords').length;

  /// Picks the sample file and waits until it is read.
  Future<void> readFile(Phone phone) async {
    await phone.press('File');
    phone.clock.skip(const Duration(seconds: 5));
    await phone.wait(const Duration(seconds: 3));
  }

  testWidgets('a share holds what the page says, and nothing is shared offline', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/share?ids=lipid&what=Lipid%20panel'));
    final before = shares(phone).length;
    expect(find.text('Every test report dated 10 Jun 2026'), findsOneWidget);
    phone.server.switches.offline = true;
    await phone.press('Share for 7 days');
    expect(find.text('You are offline. Nothing was shared'), findsOneWidget);
    phone.server.switches.offline = false;
    expect(shares(phone).length, before);
    await phone.press('30 days');
    await phone.press('Share for 30 days');
    expect(shares(phone).length, before + 1);
    final share = shares(phone).firstWhere((s) => '${s['id']}'.startsWith('share-new'));
    expect(share['kinds'], ['diagnostic_report']);
    expect(share['dates'], {'from': '2026-06-10', 'to': '2026-06-10'});
    expect(DateTime.parse('${share['endsAt']}').difference(DateTime.parse('${share['startedAt']}')).inDays, 30);
  });

  testWidgets('a value nobody checked stays a draft and never looks fine', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    await readFile(phone);
    await phone.press('Save, 2 not checked');
    expect(find.text('2 values are still drafts'), findsOneWidget);
    await phone.press('See the record');
    expect(phone.page, 'labDetail');
    expect(find.text('Not checked'), findsWidgets);
    expect(find.text('1 more to compare with the paper'), findsOneWidget);
  });

  testWidgets('a value the person corrects is saved as typed, and says so', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    await readFile(phone);
    await phone.press(RegExp('^HDL'));
    await phone.press('84');
    await phone.press('Save correction');
    await phone.press('Save, 1 not checked');
    await phone.press('See the record');
    expect(find.textContaining('84', findRichText: true), findsWidgets);
    expect(find.textContaining('Corrected by you'), findsOneWidget);
  });

  testWidgets('going back saves nothing, and asks first when values were checked', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    final before = records(phone);
    await readFile(phone);
    await phone.press(RegExp('^HDL'));
    await phone.press('This is correct');
    await phone.wait(toast);
    await phone.press('Back');
    expect(find.text('Leave without saving?'), findsOneWidget);
    await phone.press('Keep checking');
    expect(find.text('Check and save'), findsOneWidget);
    await phone.press('Back');
    await phone.press('Discard');
    expect(find.text('Add a record'), findsOneWidget);
    expect(records(phone), before);
  });

  testWidgets('an upload that stopped goes on without a second copy', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    final before = records(phone);
    phone.server.switches.offline = true;
    await phone.press('File');
    expect(find.text('The upload stopped'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    phone.clock.skip(const Duration(seconds: 5));
    await phone.wait(const Duration(seconds: 3));
    await phone.press('Save, 2 not checked');
    expect(records(phone), before + 1);
  });

  testWidgets('a paper that cannot be read can still be kept, without values', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    final file = PickedFile(name: 'unreadable.pdf', mime: 'application/pdf', bytes: Uint8List(20), pages: 1);
    phone.memory.read(uploadProvider.notifier).send(file).ignore();
    await phone.wait();
    phone.clock.skip(const Duration(seconds: 5));
    await phone.wait(const Duration(seconds: 3));
    expect(find.text('We could not read it'), findsOneWidget);
    await phone.press('Save the original only');
    await phone.press(RegExp('^Lab reports'));
    expect(find.text('Original saved'), findsOneWidget);
    await phone.press('See the record');
    expect(phone.page, 'recordDetail');
  });

  testWidgets('without the camera there are other ways', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/upload'));
    (phone.memory.read(phoneToolsProvider) as PretendPhone).refuses = {PhonePermission.camera};
    await phone.press(RegExp('^Camera'));
    expect(find.text('The camera is off'), findsOneWidget);
    await phone.press('Choose a photo instead');
    expect(find.text('Reading'), findsOneWidget);
  });

  testWidgets('a lab report opens as the lab page by either name, the value to look at first', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/papers/lipid'));
    expect(find.text('1 of 4 needs a look'), findsOneWidget);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Triglycerides'), lessThan(top('LDL Cholesterol')));
    expect(find.text('Borderline'), findsOneWidget);
    expect(find.text('Lab range: up to 150'), findsOneWidget);
    expect(phone.page, 'recordDetail');
  });

  testWidgets('no score is shown before a clinician has approved how it is worked out', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/body'));
    expect(find.textContaining('of 100'), findsNothing);
    expect(find.text('Keep an eye on this'), findsNothing);
    await phone.press(RegExp('^Heart, Ask a doctor about Triglycerides'));
    await tester.tap(find.text('Ask a doctor about Triglycerides.'));
    await phone.wait();
    expect(phone.page, 'organ');
    expect(find.text('172'), findsWidgets, reason: 'the values of the lab stay');
    expect(find.textContaining('of 100'), findsNothing);
  });

  testWidgets('a tap on the figure chooses a part, and only what needs a look is named', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/body'), change: (s) => s.scores = true);
    expect(find.text('Keep an eye on this'), findsOneWidget, reason: 'the lowest part comes first');
    await phone.press(RegExp('^Liver, 84 of 100'));
    expect(find.text('Nothing stands out'), findsOneWidget);
    await phone.press(RegExp('^Heart, 76 of 100'));
    expect(find.text('Keep an eye on this'), findsOneWidget);
  });

  testWidgets('a part is tracked only when the server says so', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/records/body/heart'));
    phone.server.switches.failingCalls.add('trackBodyPart');
    await phone.press('More');
    await phone.press('Track this');
    expect(find.text('Tracking Heart'), findsNothing);
    phone.server.switches.failingCalls.clear();
    await phone.wait(toast);
    await phone.press('More');
    await phone.press('Track this');
    expect(find.text('Tracking Heart'), findsOneWidget);
    await phone.wait(toast);
    await phone.press('More');
    expect(find.text('Stop tracking'), findsOneWidget);
  });
}
