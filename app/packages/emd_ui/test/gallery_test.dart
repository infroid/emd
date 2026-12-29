import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery.dart';
import 'pictures_test.dart' show loadEmdFonts;

/// Every part must fit and be usable on a small phone, with large letters, in light and in dark.
void main() {
  setUpAll(loadEmdFonts);
  for (final (size, letters) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 1.0),
    (const Size(320, 640), 1.3),
    (const Size(412, 915), 2.0),
  ]) {
    for (final MapEntry(key: name, value: build) in gallery.entries) {
      testWidgets('$name at ${size.width.toInt()} wide, letters x$letters', (tester) async {
        final handle = tester.ensureSemantics();
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = letters;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        for (final side in Brightness.values) {
          await tester.pumpWidget(phone(build, side));
          await tester.pump(const Duration(seconds: 1));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
        await tester.pumpWidget(const SizedBox());
        handle.dispose();
      });
    }
  }
}

Widget phone(WidgetBuilder build, Brightness side) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, child) => EmdTheme(brightness: side, still: true, child: child!),
  onGenerateRoute: (_) => PageRouteBuilder<void>(pageBuilder: (context, _, _) => build(context)),
);
