import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:emd_data/emd_data.dart';
import 'package:emd_data/mock.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// An app on a pretend phone. The clock stands still on the day of the samples, answers come at once, nothing moves by itself.
class Phone {
  Phone._(this.tester, this.memory, this.server, this.clock, this.files);
  final WidgetTester tester;

  /// Everything the app knows: `phone.memory.read(provider)`.
  final ProviderContainer memory;
  final MockServer server;
  final StoppedClock clock;
  final PretendFiles files;

  /// Gives answers time to arrive. Do not use `pumpAndSettle`: a loading line never settles.
  Future<void> wait([Duration time = const Duration(milliseconds: 600)]) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(time ~/ 6);
    }
  }

  /// What the test asks the server for by itself: it only comes while time passes. `await phone.answer(repository.save(...))`.
  Future<T> answer<T>(Future<T> asked) async {
    asked.ignore();
    await wait();
    return asked;
  }

  /// Presses what a screen reader calls [label], and waits.
  Future<void> press(Pattern label) async {
    final target = find.bySemanticsLabel(label).hitTestable().first;
    await tester.tap(target);
    await wait();
  }

  /// The name of the page on top, the id in `mockup/neu`. A sheet over it stays open.
  String get page => tester.stateList<NavigatorState>(find.byType(Navigator)).last.widget.pages.last.name!;
}

/// Opens [app] and signs in. [letters] is how much larger the person set the text of the phone. A [size] from 900 wide is a computer.
Future<Phone> openPhone(
  WidgetTester tester,
  Widget app, {
  Size size = const Size(390, 844),
  bool dark = false,
  double letters = 1,
  double pixels = 1,
  String language = 'en',
  bool signedIn = true,
  bool still = true,
  void Function(MockSwitches switches)? change,
}) async {
  tester.view
    ..physicalSize = size * pixels
    ..devicePixelRatio = pixels
    ..padding = FakeViewPadding(top: 44 * pixels, bottom: 20 * pixels)
    ..viewPadding = FakeViewPadding(top: 44 * pixels, bottom: 20 * pixels);
  tester.platformDispatcher
    ..textScaleFactorTestValue = letters
    ..localesTestValue = [Locale(language)]
    ..localeTestValue = Locale(language)
    ..platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final clock = StoppedClock(), switches = MockSwitches(delay: Duration.zero);
  change?.call(switches);
  final server = pretendServer(clock: clock, switches: switches), files = PretendFiles();
  final memory = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      clockProvider.overrideWithValue(clock),
      mockServerProvider.overrideWithValue(server),
      computerFilesProvider.overrideWithValue(files),
    ],
  );
  if (signedIn) memory.read(sessionProvider.notifier).open('test');
  addTearDown(memory.dispose);
  final phone = Phone._(tester, memory, server, clock, files);
  await tester.pumpWidget(UncontrolledProviderScope(container: memory, child: app));
  await phone.wait();
  return phone;
}

/// The files of a computer, without a browser: `phone.files.move(FileDrag.dropped([...]))`.
class PretendFiles implements ComputerFiles {
  final _drags = StreamController<FileDrag>.broadcast(sync: true);

  /// What somebody picks when a page asks. Null: they change their mind.
  DeskFile? next = const DeskFile('patients.xlsx', 24000);

  void move(FileDrag drag) => _drags.add(drag);

  @override
  bool get takesDrops => true;
  @override
  Stream<FileDrag> get drags => _drags.stream;
  @override
  Future<DeskFile?> choose(List<String> kinds) async => next;
}

/// The pretend server with its samples, which a test has to read by itself.
MockServer pretendServer({Clock? clock, MockSwitches? switches}) => MockServer(
  clock: clock ?? StoppedClock(),
  switches: switches ?? MockSwitches(delay: Duration.zero),
)..loadFrom(_samples);

final _samples = File('../../packages/emd_data/assets/mock.json').readAsStringSync();

/// The real letters instead of the boxes that tests draw, and the names of days and months. Call it in `setUpAll`.
Future<void> loadLetters() async {
  await initializeDateFormatting();
  final fonts = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final font in fonts.cast<Map<String, Object?>>()) {
    final loader = FontLoader(font['family']! as String);
    for (final file in (font['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(file['asset']! as String));
    }
    await loader.load();
  }
}

/// Loads the pictures on the screen, which a test does not do by itself.
Future<void> loadPictures(WidgetTester tester) => tester.runAsync(() async {
  for (final e in find.byType(Image, skipOffstage: false).evaluate()) {
    await precacheImage((e.widget as Image).image, e);
  }
});

/// The side of the theme, for a test that asks.
extension PhoneLook on Phone {
  EmdColors get colors => tester.element(find.byType(EmdPage).last).c;
}
