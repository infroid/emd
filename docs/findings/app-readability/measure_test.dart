// Copied into apps/<app>/test/ by measure.sh and removed again. Opens every screen at the size of a low-cost phone and writes down each
// part to press, each raised or pressed-in part and each line of words, with a picture. measure.py does the sums.
import 'dart:convert';
import 'dart:io';

import 'package:APP/app/app.dart';
import 'package:APP/app/screens.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const out = String.fromEnvironment('OUT');
const shard = int.fromEnvironment('SHARD'), shards = int.fromEnvironment('SHARDS', defaultValue: 1);

/// As long as the longest page, so that nothing is below the fold.
const height = int.fromEnvironment('HEIGHT', defaultValue: 2600);
const hindi = bool.fromEnvironment('HI'), dark = bool.fromEnvironment('DARK'), clear = bool.fromEnvironment('CLEAR');

/// Some screens only: `ONLY=home,profile`.
const only = String.fromEnvironment('ONLY');

List<double> boxOf(RenderBox r) {
  final at = MatrixUtils.transformRect(r.getTransformTo(null), Offset.zero & r.size);
  return [at.left, at.top, at.width, at.height];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // also where ONLY leaves a part without screens
  setUpAll(loadLetters);
  for (final (i, screen) in allScreens.indexed) {
    if (i % shards != shard || (only.isNotEmpty && !only.split(',').contains(screen.name))) continue;
    testWidgets(screen.name!, (tester) async {
      final phone = await openPhone(
        tester,
        MAKE(first: addressOf(screen)),
        size: Size(360, height.toDouble()),
        pixels: 2,
        dark: dark,
        language: hindi ? 'hi' : 'en',
        signedIn: !screen.open,
      );
      if (clear) phone.memory.read(phoneSettingsProvider.notifier).setClearEdges(true);
      await phone.wait();
      await loadPictures(tester);
      await tester.pump(const Duration(seconds: 1));
      final presses = <Map<String, Object?>>[], still = <Map<String, Object?>>[], words = <Map<String, Object?>>[];

      void visit(Element e, Map<String, Object?>? press, String owner) {
        final w = e.widget;
        if (w is Offstage && w.offstage) return;
        final name = w.runtimeType.toString();
        if (name.startsWith('Emd') && name != 'EmdScope' && name != 'EmdTheme') owner = name;
        if (w is Pressable && e.renderObject is RenderBox && !(e.renderObject! as RenderBox).size.isEmpty) {
          press = {
            'box': boxOf(e.renderObject! as RenderBox),
            'label': w.label ?? '',
            'on': w.onPressed != null,
            'role': w.role.name,
            'owner': owner,
            'reliefs': <Object>[],
            'words': <String>[],
          };
          presses.add(press);
        }
        if (e is RenderObjectElement) {
          final r = e.renderObject;
          if (r is RenderRelief && !r.size.isEmpty) {
            final relief = {'box': boxOf(r), 'up': r.isUp, 'dent': r.isDent, 'owner': owner};
            press == null ? still.add(relief) : (press['reliefs']! as List).add(relief);
          }
          if (r is RenderParagraph && !r.size.isEmpty) {
            final text = r.text.toPlainText(includePlaceholders: false);
            if (press != null) (press['words']! as List).add(text);
            words.add({'text': text, 'cut': r.didExceedMaxLines, 'size': r.textScaler.scale(r.text.style?.fontSize ?? 0)});
          }
        }
        e.visitChildren((c) => visit(c, press, owner));
      }

      visit(tester.element(find.byType(EmdPage).last), null, '');
      final bar = find.byType(EmdTabBar);
      if (bar.evaluate().isNotEmpty && !tester.widget<EmdTabBar>(bar.first).sunk) visit(tester.element(bar.first), null, '');
      await savePicture(tester, '$out/${screen.name}.png');
      File('$out/${screen.name}.json').writeAsStringSync(
        jsonEncode({'screen': screen.name, 'presses': presses, 'still': still, 'words': words}),
      );
    });
  }
}
