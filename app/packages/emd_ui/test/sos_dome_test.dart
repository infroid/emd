import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int held, tapped;

  Future<Offset> show(WidgetTester tester) async {
    held = tapped = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: EmdTheme(
          brightness: Brightness.light,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SosDome(
                  words: 'SOS',
                  sub: 'Hold 3 seconds',
                  label: 'SOS',
                  onHeld: () => held++,
                  onTapped: () => tapped++,
                  onAsked: () {},
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    return tester.getCenter(find.byType(SosDome));
  }

  Future<void> pass(WidgetTester tester, int tenths) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a second finger neither ends the hold nor starts another', (tester) async {
    final at = await show(tester);
    final first = await tester.startGesture(at);
    await pass(tester, 10);
    final palm = await tester.startGesture(at + const Offset(40, 40));
    await pass(tester, 5);
    await palm.up();
    await pass(tester, 17);
    expect((held, tapped), (1, 0));
    final again = await tester.startGesture(at + const Offset(40, 40));
    await pass(tester, 35);
    expect(held, 1, reason: 'the first finger still lies on it');
    await again.up();
    await first.up();
    await pass(tester, 5);
    expect((held, tapped), (1, 0));
  });

  testWidgets('a shaking finger holds on, and letting go early sends nothing', (tester) async {
    final at = await show(tester);
    final hand = await tester.startGesture(at);
    for (var i = 0; i < 16; i++) {
      await hand.moveBy(Offset(i.isEven ? 30 : -30, i.isEven ? -12 : 12));
      await pass(tester, 2);
    }
    expect(held, 1);
    await hand.up();
    await pass(tester, 5);
    final short = await tester.startGesture(at);
    await pass(tester, 29);
    await short.up();
    await pass(tester, 10);
    expect((held, tapped), (1, 0));
  });

  testWidgets('scrolling the page from the dome is no tap', (tester) async {
    final at = await show(tester);
    await tester.dragFrom(at, const Offset(0, -120));
    await pass(tester, 5);
    expect((held, tapped), (0, 0));
    await tester.tapAt(tester.getCenter(find.byType(SosDome)));
    await pass(tester, 5);
    expect((held, tapped), (0, 1));
  });

  testWidgets('a key that is held sends, one that loses the focus does not', (tester) async {
    await show(tester);
    final focus = Focus.of(tester.element(find.text('SOS')))..requestFocus();
    await pass(tester, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await pass(tester, 10);
    focus.unfocus();
    await pass(tester, 35);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect((held, tapped), (0, 0));
    focus.requestFocus();
    await pass(tester, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await pass(tester, 32);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect((held, tapped), (1, 0));
  });
}
