import 'dart:io';
import 'dart:ui' as ui;

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'look_count.dart';
import 'phone.dart';

/// The address of a screen, opened with its sample.
String addressOf(EmdScreen screen) {
  final path = screen.path.replaceAllMapped(RegExp(r':(\w+)'), (m) => screen.sample[m.group(1)]!);
  final rest = {
    for (final MapEntry(:key, :value) in screen.sample.entries)
      if (!screen.inPath.contains(key)) key: value,
  };
  return Uri(path: path, queryParameters: rest.isEmpty ? null : rest).toString();
}

/// Opens every screen on a usual, a small and a large phone, light and dark, with large letters, offline and with a new account.
/// Nothing may overflow, every target is large enough and has a name, and what is seen first keeps to the limits of the look.
///
/// `--dart-define=ONLY=rx,rxDetail` does only these. [signs] are the screens where someone gives consent or signs: they may have more words.
void testEveryScreen(List<EmdScreen> screens, Widget Function(String first) app, {Set<String> signs = const {}}) {
  setUpAll(loadLetters);
  for (final screen in _chosen(screens)) {
    group(screen.name!, () {
      final first = addressOf(screen);
      testWidgets('keeps to the limits of the look', (tester) async {
        await openPhone(tester, app(first), signedIn: !screen.open);
        await loadPictures(tester);
        expect(LookCount.of(tester).wrong(signs: signs.contains(screen.name)), isEmpty);
      });
      for (final (words, size, letters, dark) in [
        ('usual phone', const Size(390, 844), 1.0, false),
        ('small phone, dark', const Size(320, 640), 1.0, true),
        ('small phone, large letters', const Size(320, 640), 1.3, false),
        ('very large letters', const Size(412, 915), 2.0, false),
      ]) {
        testWidgets('fits: $words', (tester) async {
          final handle = tester.ensureSemantics();
          await openPhone(tester, app(first), size: size, letters: letters, dark: dark, signedIn: !screen.open);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });
      }
      testWidgets('says what is wrong when offline, failing or empty', (tester) async {
        await openPhone(tester, app(first), signedIn: !screen.open, change: (s) => s.offline = true);
        await openPhone(tester, app(first), signedIn: !screen.open, change: (s) => s.failing = true);
        await openPhone(tester, app(first), signedIn: !screen.open, change: (s) => s.empty = true);
      });
    });
  }
}

/// Draws every screen as a PNG, to look at: `flutter test test/pictures_test.dart --dart-define=OUT=/some/folder`, also with `WIDTH=320`,
/// `LETTERS=200`, `SIDE=light`, `EDGES=true`, `HINDI=true`, or how things stand: `STATE=empty`, `clinic` (new, with a prescription of today),
/// `offline` or `failing`.
void drawEveryScreen(List<EmdScreen> screens, Widget Function(String first) app) {
  const out = String.fromEnvironment('OUT'), width = int.fromEnvironment('WIDTH', defaultValue: 390);
  const letters = int.fromEnvironment('LETTERS', defaultValue: 100) / 100;
  const side = String.fromEnvironment('SIDE'), state = String.fromEnvironment('STATE');
  const edges = bool.fromEnvironment('EDGES'), hindi = bool.fromEnvironment('HINDI');
  if (out.isEmpty) return;
  setUpAll(loadLetters);
  for (final screen in _chosen(screens)) {
    for (final dark in [if (side != 'dark') false, if (side != 'light') true]) {
      testWidgets('${screen.name} ${dark ? 'dark' : 'light'}', (tester) async {
        const size = width < 360 ? Size(320, 640) : Size(390, 844);
        final phone = await openPhone(
          tester,
          app(addressOf(screen)),
          dark: dark,
          pixels: 2,
          size: size,
          letters: letters,
          signedIn: !screen.open,
          change: (s) => s
            ..empty = state == 'empty' || state == 'clinic'
            ..fromClinic = state == 'clinic'
            ..offline = state == 'offline'
            ..failing = state == 'failing',
        );
        if (edges) phone.memory.read(phoneSettingsProvider.notifier).setClearEdges(true);
        if (hindi) {
          phone.memory.read(languageProvider.notifier).set('hi');
          await phone.wait();
        }
        await loadPictures(tester);
        await tester.pump(const Duration(seconds: 1));
        await savePicture(tester, '$out/${dark ? 'dark' : 'light'}/${screen.name}.png');
      });
    }
  }
}

/// Saves what is on the screen.
Future<void> savePicture(WidgetTester tester, String path) => tester.runAsync(() async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
});

const _only = String.fromEnvironment('ONLY');
Iterable<EmdScreen> _chosen(List<EmdScreen> screens) =>
    _only.isEmpty ? screens : screens.where((s) => _only.split(',').contains(s.name));
