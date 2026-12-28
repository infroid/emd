@Tags(['pictures'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery.dart';

/// Draws the gallery as PNG files, to look at: `flutter test --tags pictures --dart-define=OUT=/some/folder`.
void main() {
  const out = String.fromEnvironment('OUT');
  if (out.isEmpty) return;
  setUpAll(loadEmdFonts);
  for (final night in [false, true]) {
    for (final MapEntry(key: name, value: build) in gallery.entries) {
      testWidgets('$name ${night ? 'dark' : 'light'}', (tester) async {
        tester.view
          ..physicalSize = const Size(780, 1688)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: WidgetsApp(
              color: const Color(0xFFFFFFFF),
              debugShowCheckedModeBanner: false,
              builder: (context, child) =>
                  EmdTheme(brightness: night ? Brightness.dark : Brightness.light, still: true, child: child!),
              onGenerateRoute: (_) => PageRouteBuilder<void>(pageBuilder: (context, _, _) => build(context)),
            ),
          ),
        );
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/$name-${night ? 'dark' : 'light'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data!.buffer.asUint8List());
        });
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}

/// The real letters instead of the boxes that tests draw.
Future<void> loadEmdFonts() async {
  for (final (family, files) in [
    ('Jakarta', ['PlusJakartaSans-500', 'PlusJakartaSans-600', 'PlusJakartaSans-700', 'PlusJakartaSans-800']),
    ('Devanagari', ['NotoSansDevanagari-500', 'NotoSansDevanagari-600', 'NotoSansDevanagari-700']),
    ('BootstrapIcons', ['bootstrap-icons']),
  ]) {
    final loader = FontLoader('packages/emd_ui/$family');
    for (final f in files) {
      loader.addFont(rootBundle.load('packages/emd_ui/assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}
