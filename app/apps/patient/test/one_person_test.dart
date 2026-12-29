import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// The app is about the person who is signed in. Aman, 29 December 2026: "specific to the user himself".
void main() {
  setUpAll(loadLetters);

  // people of the samples whom the signed-in person looks after, whose records they may see, or who named them as nominee
  final others = RegExp(r'\b(Raj|Meera|Ira|Kabir)\b');

  /// Family and what opens from it. Nothing else.
  const family = {'family', 'caredPerson', 'careInvite', 'emergencyAuth', 'abhaDependents'};

  /// Here a relative is a contact, or somebody to ask for help: the own data of the signed-in person.
  const own = {'contacts', 'inviteCarer'};

  testWidgets('only Family shows somebody else', (tester) async {
    final found = <String>{};
    for (final screen in allScreens) {
      final app = PatientApp(key: UniqueKey(), first: addressOf(screen));
      await openPhone(tester, app, signedIn: !screen.open, size: const Size(390, 6000));
      if (find.textContaining(others).evaluate().isNotEmpty) found.add(screen.name!);
    }
    expect(found.difference({...family, ...own}), isEmpty);
    expect(found, containsAll(['family', 'caredPerson']), reason: 'the names of the samples still fit');
  });
}
