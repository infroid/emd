import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/emergency/sos_controller.dart';
import 'package:emd_patient/features/emergency/sos_trial.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('only a hold of three seconds sends, and the page claims no help', (tester) async {
    final phone = await _onSos(tester);
    final hand = await phone.pressDown();
    await phone.wait(const Duration(milliseconds: 2900));
    expect(find.text('Let go to cancel'), findsOneWidget);
    await hand.up();
    await phone.wait();
    expect((phone.alarms, phone.page), (0, 'sos'), reason: 'letting go cancels, and a long press is no tap');

    await phone.hold();
    expect((phone.alarms, phone.page), (1, 'sosPending'));
    expect(find.text('Sending your request'), findsOneWidget);
    expect(find.textContaining('Nothing is confirmed.'), findsOneWidget);
    await phone.press('Call 112');
    expect(phone.did, ['Preview: the phone would call 112']);
  });

  testWidgets('112 and the ambulance are one tap away', (tester) async {
    final phone = await _onSos(tester);
    await phone.press('Call 112');
    await phone.press('Call the ambulance, 108');
    expect(phone.did, [contains('call 112'), contains('call 108')]);
  });

  testWidgets('a tap or a screen reader is asked first', (tester) async {
    final phone = await _onSos(tester);
    await tester.tap(find.byType(SosDome));
    await phone.wait();
    expect(find.text('Ask for emergency help?'), findsOneWidget);
    await phone.press('Cancel');
    expect(phone.alarms, 0);
    tester.semantics.tap(find.semantics.byLabel(RegExp('Ask for emergency help')));
    await phone.wait();
    await phone.press('Send request');
    expect((phone.alarms, phone.page), (1, 'sosPending'));
  });

  testWidgets('no answer is never called help, and a second press is no second alarm', (tester) async {
    final phone = await _onSos(tester);
    await phone.hold();
    await phone.pass(const Duration(seconds: 12));
    expect(find.text('No answer yet'), findsOneWidget);
    expect(find.text('0:12'), findsOneWidget);
    expect(find.textContaining('No help is confirmed.'), findsOneWidget);
    expect(find.text('Not confirmed'), findsNWidgets(2), reason: 'neither the service nor the contacts');

    tester.element(find.byType(EmdPage)).start('sos');
    await phone.wait();
    await phone.hold();
    expect(find.text('Your SOS is still open'), findsOneWidget);
    expect(phone.alarms, 1);
    await phone.press('Show it');
    expect((phone.alarms, phone.page), (1, 'sosPending'));
    await phone.end();
  });

  testWidgets('an answer names the service and its crew, and not that anybody has left', (tester) async {
    final phone = await _onSos(tester, answer: TrialAnswer.answered, crew: true);
    await phone.hold();
    expect(find.text('A service answered'), findsNothing);
    await phone.pass(const Duration(seconds: 4));
    expect(find.text('A service answered'), findsOneWidget);
    expect(find.textContaining('Their estimate, not live. Nobody is confirmed to have left.'), findsOneWidget);
    await phone.pull();
    await phone.press('Details');
    expect(find.text('They accepted'), findsOneWidget);
    await phone.end();
  });

  testWidgets('offline nothing is sent, and once back it goes out by itself as the same alarm', (tester) async {
    final phone = await _onSos(tester);
    phone.server.switches.offline = true;
    await phone.hold();
    expect(find.text('Request not sent'), findsOneWidget);
    expect(find.textContaining('You are offline. Nobody is on the way.'), findsOneWidget);
    final key = phone.memory.read(sosProvider)!.key;
    expect(find.text('Keeps trying'), findsOneWidget);
    await phone.press('Try again');
    expect(find.text('Request not sent'), findsOneWidget);
    phone.server.switches
      ..offline = false
      ..sos = 'waiting';
    await phone.wait(const Duration(seconds: 8));
    await phone.pass(const Duration(seconds: 3));
    expect(find.text('No answer yet'), findsOneWidget);
    expect(find.textContaining('Nobody is on the way'), findsNothing, reason: 'the old result is gone');
    expect((phone.alarms, phone.memory.read(sosProvider)!.key), (1, key));
  });

  testWidgets('cancelling warns, keeps a record and says what was not confirmed', (tester) async {
    final phone = await _onSos(tester);
    await phone.hold();
    await phone.pass(const Duration(seconds: 4));
    await phone.press('Cancel request');
    expect(find.text('This does not stop 112 or a service'), findsOneWidget);
    await phone.press('Keep the request open');
    expect(phone.memory.read(sosProvider), isNotNull);

    await phone.press('Cancel request');
    phone.server.switches.offline = true;
    await phone.press('Cancel and keep a record');
    expect(find.text('Not cancelled'), findsOneWidget, reason: 'a service may have it and was not told');
    phone.server.switches.offline = false;
    await phone.press('Cancel and keep a record');
    expect(phone.page, 'sos');
    expect(find.text('Cancelled. No help was confirmed'), findsOneWidget);
    final record = phone.requests.first;
    expect((record['state'], phone.alarms), ('cancelled', 1));
  });

  testWidgets('an SOS that never got through and a test stay in Past requests, and nobody was told', (tester) async {
    final phone = await _onSos(tester);
    phone.server.switches.offline = true;
    await phone.hold();
    await phone.press('Cancel request');
    await phone.press('Cancel and keep a record');
    phone.server.switches.offline = false;
    await phone.wait(const Duration(seconds: 6));
    await phone.press('Past requests');
    await phone.press('Run a test alert');
    expect(find.text('Test saved. Nobody was told'), findsOneWidget);
    expect(find.text('Tried in this demo'), findsOneWidget);
    expect(find.text('Test alert'), findsNWidgets(2), reason: 'one is a sample');
    expect(phone.alarms, 0);
    await phone.press(RegExp('Tried in this demo, SOS request'));
    expect(find.text('Not sent'), findsOneWidget);
  });

  testWidgets('a shared location says who sees it until when, and stops', (tester) async {
    final phone = await _onSos(tester);
    await phone.press(RegExp('Location'));
    expect(find.text('No emergency service is told.'), findsOneWidget);
    await phone.press('Share until 2:05 PM');
    await phone.wait(const Duration(seconds: 6));
    expect(find.text('Shared until 2:05 PM'), findsOneWidget);
    await phone.press(RegExp('Location'));
    expect(find.text('They can see it until today, 2:05 PM.'), findsOneWidget);
    expect(find.text('Aanya Patel'), findsOneWidget);
    await phone.press('Stop sharing');
    expect(find.text('Sharing stopped'), findsOneWidget);
    expect(phone.requests.first['state'], 'ended');
  });

  testWidgets('a number that cannot be called is not saved, and what was typed stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/sos/contacts/edit'));
    final contacts = phone.server.list('listContacts'), before = contacts.length;
    await tester.enterText(find.byType(EditableText).first, 'Test Person');
    await tester.enterText(find.byType(EditableText).last, '00000 123');
    await phone.press('Save contact');
    expect(find.text('Enter the full number'), findsOneWidget);
    expect(find.text('Test Person'), findsOneWidget);
    expect(contacts.length, before);
    await tester.enterText(find.byType(EditableText).last, '+91 00000 00123');
    await phone.press('Save contact');
    expect((contacts.length, contacts.last['phone']), (before + 1, '+910000000123'));
  });

  testWidgets('the Medical ID is only changed by its button, and leaving asks first', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/sos/medical-id'));
    await phone.press('Edit Medical ID');
    await phone.press('Remove Penicillin');
    await phone.press('Back');
    expect(find.text('Save your changes?'), findsOneWidget);
    expect(phone.medicalId['allergies'], ['Penicillin', 'Peanuts']);
    await phone.press('Save Medical ID');
    expect(phone.page, 'medical');
    expect(phone.medicalId['allergies'], ['Peanuts']);
    expect(find.text('Allergic to Peanuts'), findsOneWidget);
  });
}

Future<Phone> _onSos(WidgetTester tester, {TrialAnswer answer = TrialAnswer.waiting, bool crew = false}) async {
  final phone = await openPhone(tester, const PatientApp(first: '/sos'));
  phone.memory.read(sosTrialProvider.notifier).next(answer, crew: crew);
  return phone;
}

extension on Phone {
  List<Map<String, dynamic>> get requests => server.list('listEmergencyRequests');

  /// How many SOS the server has, without the one of the samples.
  int get alarms => requests.where((r) => r['kind'] == 'sos').length - 1;

  Map<String, dynamic> get medicalId => server.live('getMedicalId');

  List<String> get did => (memory.read(phoneToolsProvider) as PretendPhone).done;

  Future<TestGesture> pressDown() async {
    final hand = await tester.startGesture(tester.getCenter(find.byType(SosDome)));
    await tester.pump(); // the hold is counted from the next frame
    return hand;
  }

  Future<void> hold() async {
    final hand = await pressDown();
    await wait(const Duration(milliseconds: 3060));
    await hand.up();
    await wait();
  }

  /// Shows what is further down.
  Future<void> pull() async {
    await tester.drag(find.byType(EmdMoment), const Offset(0, -400));
    await wait();
  }

  /// Lets time go by, for the server and for the page.
  Future<void> pass(Duration time) async {
    clock.skip(time);
    await wait(const Duration(seconds: 4));
  }

  /// Nothing may be asked for any more when the test ends.
  Future<void> end() async {
    await tester.pumpWidget(const SizedBox());
    memory.dispose();
  }
}
