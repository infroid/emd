import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  final field = find.byType(EditableText);
  List<SupportMessage> talk(Phone phone) => phone.memory.read(supportMessagesProvider).value!.items;
  List<String> done(Phone phone) => (phone.memory.read(phoneToolsProvider) as PretendPhone).done;

  Future<void> write(WidgetTester tester, Phone phone, String words) async {
    await tester.enterText(field, words);
    await phone.wait();
    await phone.press('Send');
  }

  testWidgets('a word from an answer finds its question', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help'));
    await tester.enterText(field, 'PDF');
    await phone.wait();
    await phone.press('How do I take my data with me?');
    expect(find.textContaining('Export all data'), findsOneWidget);
    await tester.enterText(field, 'xyz');
    await phone.wait();
    expect(find.text('No answer found'), findsOneWidget);
    await phone.press('Clear search');
    expect(find.text('What do you need help with?'), findsOneWidget);
    expect(find.text('Medicines'), findsOneWidget);
  });

  testWidgets('each topic says how many answers it holds, opens them, and leads on to the chat', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help'));
    await phone.press(RegExp('Visits and payments.*3 answers', dotAll: true));
    await phone.press('How do refunds work?');
    expect(find.textContaining('more than 2 hours before'), findsOneWidget);
    await phone.press('Chat with us');
    expect(phone.page, 'supportChat');
    expect(find.text('A payment'), findsOneWidget);
  });

  testWidgets('112 is not on the page, but under SOS and when somebody looks for an emergency', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help'));
    expect(find.textContaining('112'), findsNothing);
    await phone.press(RegExp('How SOS works'));
    expect(
      find.text('Chat with us'),
      findsOneWidget,
      reason: 'only the one on the page: nobody watches the chat for emergencies',
    );
    await phone.press('Call 112');
    await phone.press('Close');
    await tester.enterText(field, 'SOS');
    await phone.wait();
    await phone.press('In an emergency, call 112');
    expect(done(phone), [contains('call 112'), contains('call 112')]);
  });

  testWidgets('the ABDM helpline is with the answers about ABHA', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help'));
    await phone.press(RegExp('Records and ABHA'));
    await phone.press(RegExp('ABDM helpline'));
    expect(done(phone), [contains('call 14477')]);
  });

  testWidgets('a call is asked for once', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help'));
    await phone.press(RegExp('Ask for a call'));
    expect(find.textContaining('We will call the number ending'), findsOneWidget);
    await phone.press(RegExp('Ask for a call'));
    expect(find.textContaining('You already asked'), findsOneWidget);
  });

  testWidgets('without a connection nothing is called sent, and the words stay', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help/chat'));
    phone.server.switches.offline = true;
    await write(tester, phone, 'My refund is missing');
    expect(find.text('You are offline'), findsWidgets);
    expect(tester.widget<EditableText>(field).controller.text, 'My refund is missing');
    phone.server.switches.offline = false;
    await phone.press('Send');
    expect(talk(phone).first.text, 'My refund is missing');
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
  });

  testWidgets('what the chat was opened about goes along with the first message only', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help/chat?topic=recordAccess&about=e1'));
    expect(find.text('Is this about who opened your records?'), findsOneWidget);
    await write(tester, phone, 'Who is this?');
    await write(tester, phone, 'Please stop it');
    final mine = talk(phone).where((m) => m.sender == SupportSender.me).toList();
    expect([for (final m in mine) (m.topic, m.aboutId)], [(null, null), (SupportTopic.recordAccess, 'e1')]);
  });

  testWidgets('a prepared answer says that no person wrote it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help/chat'));
    await phone.press('A payment');
    phone.clock.skip(const Duration(seconds: 2));
    await phone.wait(const Duration(seconds: 6));
    expect(find.textContaining('automatic answer'), findsOneWidget);
    expect(find.text('Something else'), findsNothing, reason: 'the topics are only there to begin with');
  });

  testWidgets('a photo is sent with the message, or taken away before', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/help/chat'));
    await phone.press('Attach a file');
    await phone.press('Take a photo');
    await phone.press('Remove photo.png');
    expect(find.byType(EmdRow), findsNothing);
    await phone.press('Attach a file');
    await phone.press('Choose a file');
    await phone.press('Send');
    expect(talk(phone).first.file?.name, 'lab report.pdf');
  });
}
