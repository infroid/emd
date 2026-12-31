import 'dart:convert';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_body_trial/src/view_keys.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real letters: those of a test are square and much wider.
Future<void> letters() async {
  final all = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final font in all.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(font['family'] as String);
    for (final f in (font['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(f['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(letters);
  for (final (width, large) in [(296.0, 1.0), (388.0, 1.0), (296.0, 2.0)]) {
    testWidgets('all seven views can be pressed and read on $width points with letters x$large', (tester) async {
      final pressed = <BodyLayer>[];
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(large)),
          child: EmdTheme(
            brightness: Brightness.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: width,
                  child: ViewKeys(figure: BodyFigure.one, chosen: BodyLayer.skin, onChosen: pressed.add),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      var end = 0.0;
      for (final view in BodyLayer.values) {
        final word = tester.getRect(find.text(viewNames[view]!));
        expect(word.left, greaterThan(end + 1), reason: '${viewNames[view]} runs into the word before it');
        end = word.right;
        await tester.tap(find.text(viewNames[view]!));
      }
      expect(pressed, BodyLayer.values);
      await tester.pump(const Duration(milliseconds: 300));
    });
  }
}
