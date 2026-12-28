import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery.dart';
import 'gallery_work.dart';
import 'pictures_test.dart' show loadEmdFonts;

/// Every part must fit and be usable on a small phone, with large letters, in light and in dark.
void main() {
  setUpAll(loadEmdFonts);
  Future<void> isUsable(WidgetTester tester, WidgetBuilder build, Size size, double letters) async {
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
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    await tester.pumpWidget(const SizedBox());
    handle.dispose();
  }

  for (final (size, letters) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 1.0),
    (const Size(320, 640), 1.3),
    (const Size(412, 915), 2.0),
  ]) {
    for (final MapEntry(key: name, value: build) in gallery.entries) {
      testWidgets(
        '$name at ${size.width.toInt()} wide, letters x$letters',
        (tester) => isUsable(tester, build, size, letters),
      );
    }
  }

  for (final (size, letters) in [(const Size(1280, 800), 1.0), (const Size(1000, 700), 1.3)]) {
    testWidgets(
      'the computer page at ${size.width.toInt()} wide, letters x$letters',
      (tester) => isUsable(tester, (_) => const ComputerPage(), size, letters),
    );
  }

  testWidgets('clear edges draw a line around what can be pressed, and around nothing else', (tester) async {
    Future<int> lines(Widget part, {required bool clear}) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: EmdTheme(
            brightness: Brightness.light,
            clearEdges: clear,
            child: Center(child: part),
          ),
        ),
      );
      return tester.allRenderObjects.whereType<RenderRelief>().toSet().where((r) => r.isLined).length;
    }

    void press() {}
    final key = EmdKey(EmdIcons.bell, label: 'Notifications', onPressed: press);
    expect(await lines(key, clear: false), 0);
    expect(await lines(key, clear: true), 1);
    expect(await lines(EmdButton('Take', onPressed: press), clear: true), 0, reason: 'its colour shows it');
    expect(await lines(const EmdDial.plain(label: '18 left', children: [DiscNumber('18')]), clear: true), 0);
    expect(await lines(const EmdMiniDial(number: '18'), clear: true), 0);
  });
}

Widget phone(WidgetBuilder build, Brightness side) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, child) => EmdTheme(brightness: side, still: true, child: child!),
  onGenerateRoute: (_) => PageRouteBuilder<void>(pageBuilder: (context, _, _) => build(context)),
);
