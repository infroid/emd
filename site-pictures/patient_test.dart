// Draws the screens of the patient app that the web page shows, by walking through the app like a finger does, and prints
// where the finger presses, in percent of the screen. Started by site-pictures/take.sh, which copies it into app/apps/patient/test.
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _out = String.fromEnvironment('OUT');
const _phone = Size(390, 844);

void main() {
  setUpAll(loadLetters);
  for (final dark in [false, true]) {
    final side = dark ? 'dark' : 'light';

    /// [steps]: a picture, then what the finger presses to come to the next one. A step without a picture starts with `-`.
    void walk(String first, List<(String, Pattern?)> steps) => testWidgets('$first $side', (tester) async {
      final phone = await openPhone(tester, PatientApp(first: addressOf(allScreens.firstWhere((s) => s.name == first))), dark: dark, pixels: 2, size: _phone);
      for (final (name, next) in steps) {
        await loadPictures(tester);
        await tester.pump(const Duration(seconds: 1));
        if (!name.startsWith('-')) await savePicture(tester, '$_out/$name-$side.png');
        if (const bool.fromEnvironment('TELL')) {
          debugPrint('SEE $name ${phone.page}: ${find.bySemanticsLabel(RegExp('.')).evaluate().map((e) => e.renderObject?.debugSemantics?.label.replaceAll('\n', ' / ')).toSet().join(' | ')}');
        }
        if (next == null) continue;
        final at = tester.getCenter(find.bySemanticsLabel(next).hitTestable().first);
        if (!dark) debugPrint('TAP $name ${(at.dx / _phone.width * 100).round()},${(at.dy / _phone.height * 100).round()}');
        await phone.press(next);
        await phone.wait(const Duration(seconds: 2));
      }
    });

    walk('home', [('home', null)]);
    walk('anatomy', [('body', RegExp('^Heart')), ('heart', null)]);
    walk('track', [('health', RegExp('^Fasting sugar')), ('sugar', null)]);
    walk('rx', [('meds', RegExp('^Metformin')), ('dose', null)]);
    walk('ehr', [('records', RegExp('^Add')), ('upload', RegExp('^Camera')), ('-read', null)]);
    walk('labDetail', [('lab', null)]);
    walk('doctors', [('doctors', RegExp('Bhat')), ('doctor', RegExp('^Book')), ('booking', null)]);
    walk('share', [('share', null)]);
    walk('accessLog', [('log', null)]);
    walk('sosPending', [('sospending', null)]);
    testWidgets('sos $side', (tester) async {
      await openPhone(tester, PatientApp(first: '/sos'), dark: dark, pixels: 2, size: _phone);
      await loadPictures(tester);
      await tester.pump(const Duration(seconds: 1));
      await savePicture(tester, '$_out/sos-$side.png');
      final button = find.bySemanticsLabel(RegExp('^SOS, hold')), at = tester.getCenter(button), wide = tester.getSize(button).width;
      if (!dark) debugPrint('TAP sos ${(at.dx / 3.9).round()},${(at.dy / 8.44).round()}, the button is ${(wide / 3.9).round()} percent wide');
      final finger = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 30));   // the page fills the ring itself
      await tester.pump(const Duration(milliseconds: 30));
      await savePicture(tester, '$_out/soshold-$side.png');
      await finger.up();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }
}
