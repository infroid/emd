import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/shared/warning_words.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  List<String> done(Phone phone) => (phone.memory.read(phoneToolsProvider) as PretendPhone).done;

  Future<Phone> type(WidgetTester tester, String page, String words, {void Function(MockSwitches)? change}) async {
    final phone = await openPhone(tester, PatientApp(first: page), change: change);
    await tester.enterText(find.byType(EditableText), words);
    await phone.wait();
    return phone;
  }

  test('danger is heard in many words, in both languages', () {
    for (final words in [
      'chest pain',
      'Pain in my chest',
      'stroke',
      'I can’t breathe',
      'cannot breathe',
      'short of breath',
      'he fainted', //
      'baby having fits',
      'coughing up blood',
      'snake bite',
      'सीने में दर्द',
      'साँस फूल रही है',
      'सांस नहीं आ रही',
      'लकवा', //
      'seene mein dard', 'behosh', 'बहुत खून बह रहा है',
    ]) {
      expect(warningIn(words), Warning.body, reason: words);
    }
    for (final words in ['I want to die', 'suicide', 'suicidal thoughts', 'मरना चाहता हूँ', 'आत्महत्या']) {
      expect(warningIn(words), Warning.mind, reason: words);
    }
  });

  test('everyday words are no danger', () {
    for (final words in [
      '', 'heart', 'fitness', 'blood pressure', 'blood test', 'knee pain', 'piles', 'breath', 'दिल', 'खून की जाँच', //
      'can I take breathing tests', 'diet', 'chest x-ray', 'my family', 'दर्द',
    ]) {
      expect(warningIn(words), isNull, reason: words);
    }
  });

  testWidgets('chest pain in the search: 112 and SOS first, then the heart doctors', (tester) async {
    final phone = await type(tester, '/search', 'chest pain');
    expect(find.text('This can be an emergency'), findsOneWidget);
    await phone.press('Call 112');
    expect(done(phone).single, endsWith('would call 112'));
    expect(find.text('Cardiology'), findsWidgets, reason: 'the doctors stand below');
    await phone.press('SOS');
    expect(phone.page, 'sos');
  });

  testWidgets('without internet the warning is there all the same', (tester) async {
    await type(tester, '/search', 'stroke', change: (s) => s.offline = true);
    expect(find.text('This can be an emergency'), findsOneWidget);
    expect(find.text('Call 112'), findsWidgets);
  });

  testWidgets('who wants to die gets somebody to talk to, and 112 beside it', (tester) async {
    final phone = await type(tester, '/search', 'I want to die');
    await phone.press('Call 14416');
    await phone.press('Call 112');
    expect(done(phone), [endsWith('would call 14416'), endsWith('would call 112')]);
  });

  testWidgets('a common complaint leads to a speciality', (tester) async {
    final phone = await type(tester, '/search', 'piles');
    expect(find.textContaining('Nothing'), findsNothing);
    expect(find.text('This can be an emergency'), findsNothing);
    await phone.press(RegExp('General surgery'));
    expect(phone.page, 'specialtyDocs');
  });

  testWidgets('the search for doctors says it too', (tester) async {
    await openPhone(tester, const PatientApp(first: '/doctors/results?q=chest%20pain'));
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('Dr. Kavya Reddy'), findsOneWidget);
  });

  testWidgets('the help page says it too', (tester) async {
    await type(tester, '/help', 'heart attack');
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('Chat with us'), findsNothing, reason: 'nobody watches the chat for emergencies');
  });
}
