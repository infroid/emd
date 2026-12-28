import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _out = String.fromEnvironment('OUT'), _set = String.fromEnvironment('SET'), _hi = bool.fromEnvironment('HI');

typedef Shot = (String name, String first, List<Pattern> presses, double height, void Function(dynamic s)? change);

void main() {
  setUpAll(loadLetters);
  const h = '/health';
  final sets = <String, List<Shot>>{
    'measures': [
      ('glucose', '$h/measures/glucose', [], 1500, null),
      ('hba1c', '$h/measures/hba1c', [], 1500, null),
      ('foot', '$h/measures/footCheck', [], 1100, null),
      ('weight', '$h/measures/weight', [], 1500, null),
      ('bp', '$h/measures/bp', [], 1500, null),
      ('temp', '$h/measures/temp', [], 1500, null),
      ('mood', '$h/measures/mood', [], 1100, null),
      ('b12', '$h/measures/b12', [], 1100, null),
      ('stress', '$h/measures/stress', [], 1100, null),
      ('steps', '$h/measures/steps', [], 1500, null),
    ],
    'topics': [
      ('t-glucose', '$h/topics/glucose', [], 900, null),
      ('t-checks', '$h/topics/checks', [], 900, null),
      ('t-move', '$h/topics/move', [], 900, null),
      ('t-body', '$h/topics/body', [], 900, null),
      ('t-food', '$h/topics/food', [], 900, null),
      ('t-mind', '$h/topics/mind', [], 900, null),
      ('t-breath', '$h/topics/breath', [], 900, null),
      ('t-labs', '$h/topics/labs', [], 900, null),
      ('t-symptoms', '$h/topics/symptoms', [], 900, null),
      ('track', h, [], 1300, null),
    ],
    'sheets': [
      ('readings', '$h/measures/bp', ['All readings'], 1500, null),
      ('remove', '$h/measures/bp', ['All readings', RegExp('^124/79')], 1500, null),
      ('goal', '$h/measures/weight', ['Change your goal'], 1500, null),
      ('which', h, ['Log a reading'], 844, null),
      ('logbp', '$h/measures/bp', ['Log a reading'], 844, null),
      ('source', '$h/sources', [RegExp('^Weighing scale')], 844, null),
      ('add', '$h/sources', [RegExp('^Add a device')], 844, null),
      ('order', '$h/sources', [RegExp('^Steps')], 844, null),
      ('choose', '$h/for-doctor', ['Choose'], 1200, null),
      ('share', '$h/for-doctor', ['Share'], 844, null),
      ('shared', '$h/for-doctor', ['Share', 'Share with Dr. Rao'], 844, null),
    ],
    'main': [
      ('track', h, [], 1300, null),
      ('sleep', '$h/measures/sleep', [], 1500, null),
      ('plan', '$h/plan', [], 1300, null),
      ('sources', '$h/sources', [], 844, null),
      ('todo', '$h/to-do', [], 844, null),
      ('week', '$h/week', [], 844, null),
      ('doctor', '$h/for-doctor', [], 1100, null),
      ('glucose', '$h/measures/glucose', [], 1500, null),
      ('checks', '$h/topics/checks', [], 844, null),
    ],
    'states': [
      ('new', h, [], 844, (s) => s.empty = true),
      ('off', h, [], 844, (s) => s.offline = true),
      ('fail', h, [], 844, (s) => s.failing = true),
    ],
  };
  for (final (name, first, presses, height, change) in sets[_set]!) {
    testWidgets(name, (tester) async {
      if (_hi) tester.platformDispatcher.localesTestValue = const [Locale('hi')];
      final phone = await openPhone(
        tester,
        PatientApp(first: first),
        pixels: 1.5,
        size: Size(390, height),
        change: change,
      );
      for (final p in presses) {
        await phone.press(p);
      }
      await loadPictures(tester);
      await tester.pump(const Duration(seconds: 1));
      await savePicture(tester, '$_out/$name.png');
      expect(find.byType(EmdPage), findsWidgets);
    });
  }
}
