import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery_test.dart' show phone;
import 'pictures_test.dart' show loadEmdFonts;

/// Pages, order and the growing list of an [EmdTable].
void main() {
  setUpAll(loadEmdFonts);

  Future<void> show(WidgetTester tester, int count, {Size size = const Size(1000, 900)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      phone(
        (_) => EmdPage(
          head: const EmdHead('Bills'),
          children: [
            EmdTable<int>(
              rows: [for (var i = 1; i <= count; i++) i],
              columns: [
                EmdCol('Number', (i) => EmdCell('No $i'), by: (i) => i),
                // 0 for all, so that only the order of the page is left
                EmdCol('Sum', (i) => EmdCell('$i rupees', end: true), end: true, by: (_) => 0),
                EmdCol('Note', (i) => const EmdCell('')),
              ],
              row: (i) => EmdRow('No $i'),
            ),
          ],
        ),
        Brightness.light,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> press(WidgetTester tester, String label) async {
    final it = find.bySemanticsLabel(label);
    await tester.ensureVisible(it);
    await tester.pump();
    await tester.tap(it);
    await tester.pumpAndSettle();
  }

  testWidgets('a table of 49 lines stands whole', (tester) async {
    await show(tester, 49);
    expect(find.byType(EmdPager), findsNothing);
    expect(find.text('No 49', skipOffstage: false), findsOne);
  });

  testWidgets('a table of 50 lines comes in pages', (tester) async {
    await show(tester, 50);
    expect(find.text('1 to 25 of 50', skipOffstage: false), findsOne);
    expect(find.text('No 26', skipOffstage: false), findsNothing);
  });

  testWidgets('turns over to the last page and back, and stops at both ends', (tester) async {
    await show(tester, 60);
    EmdKey key(String label) =>
        tester.widget<EmdKey>(find.byWidgetPredicate((w) => w is EmdKey && w.label == label, skipOffstage: false));
    expect(key('Page before').onPressed, isNull);
    await press(tester, 'Next page');
    expect(find.text('26 to 50 of 60', skipOffstage: false), findsOne);
    await press(tester, 'Next page');
    expect(find.text('51 to 60 of 60', skipOffstage: false), findsOne);
    expect(find.text('No 60', skipOffstage: false), findsOne);
    expect(key('Next page').onPressed, isNull);
    await press(tester, 'Page before');
    expect(find.text('26 to 50 of 60', skipOffstage: false), findsOne);
  });

  testWidgets('a column puts all lines in order, not only those of the page', (tester) async {
    await show(tester, 60);
    String first() => tester.widgetList<EmdCell>(find.byType(EmdCell, skipOffstage: false)).elementAt(3).words;
    await press(tester, 'Next page');
    await press(tester, 'Sort by Number');
    expect(first(), 'No 1', reason: 'a new order begins on the first page');
    await press(tester, 'Number, sorted up');
    expect(first(), 'No 60');
    await press(tester, 'Number, sorted down');
    expect(first(), 'No 1');
    expect(find.bySemanticsLabel('Sort by Number'), findsOne, reason: 'as the page had them');
    await press(tester, 'Sort by Sum');
    await press(tester, 'Sum, sorted up');
    expect(first(), 'No 1', reason: 'equal lines keep their places, down too');
    expect(find.bySemanticsLabel('Sort by Note'), findsNothing);
  });

  testWidgets('the list of a phone grows while somebody scrolls, and says when it ends', (tester) async {
    await show(tester, 60, size: const Size(390, 844));
    expect(find.byType(EmdRow, skipOffstage: false), findsNWidgets(25));
    expect(find.text('All 60 shown', skipOffstage: false), findsNothing);
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(EmdPage), const Offset(0, -700));
      await tester.pumpAndSettle();
    }
    expect(find.byType(EmdRow, skipOffstage: false), findsNWidgets(60));
    expect(find.text('All 60 shown'), findsOne);
  });

  testWidgets('a round key shows its name to a mouse and to the keyboard, not to a finger', (tester) async {
    await tester.pumpWidget(
      phone(
        (_) => Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 40,
            children: [
              for (final name in ['Print', 'Send']) EmdKey(EmdIcons.printer, label: name, onPressed: () {}),
            ],
          ),
        ),
        Brightness.light,
      ),
    );
    final print = find.text('Print'), send = find.text('Send');
    await tester.longPress(find.byType(EmdKey).first);
    await tester.pumpAndSettle();
    expect(print, findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(EmdKey).first));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(print, findsOne);
    expect(tester.getTopLeft(print).dy, greaterThan(tester.getBottomLeft(find.byType(EmdKey).first).dy));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(print, findsNothing);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(print, findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect((print.evaluate().length, send.evaluate().length), (0, 1), reason: 'only the one that has the focus');
  });
}
