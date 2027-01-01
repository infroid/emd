import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A test has no graphics chip, just as a phone that cannot draw in 3D: there the still picture stays.
void main() {
  const heart = BodyPlace(BodyLayer.organs, 'Heart'), knee = BodyPlace(BodyLayer.bones, 'Kneecap', 'Left');

  Future<List<BodyPlace>> open(WidgetTester tester, BodyMotion motion) async {
    final pressed = <BodyPlace>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: EmdTheme(
            brightness: Brightness.light,
            child: Center(
              child: SizedBox(
                width: 340,
                height: 380,
                child: BodyStage(
                  motion: motion,
                  figure: BodyFigure.one,
                  label: 'Body',
                  closer: 'Closer',
                  further: 'Further away',
                  marks: [
                    for (final place in [heart, knee])
                      BodyMark(place, say: place.name, watch: true, onPressed: () => pressed.add(place)),
                  ],
                  instead: const Text('instead'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return pressed;
  }

  testWidgets('the parts of the view that is open can be touched on the still picture', (tester) async {
    final motion = BodyMotion(first: BodyLayer.organs), pressed = await open(tester, motion);
    expect(find.bySemanticsLabel('Heart'), findsOneWidget);
    expect(find.bySemanticsLabel('Kneecap'), findsNothing);
    await tester.tapAt(tester.getCenter(find.bySemanticsLabel('Heart')));
    await tester.tapAt(tester.getTopLeft(find.byType(BodyStage)) + const Offset(4, 4));
    expect(pressed, [heart], reason: 'beside the body there is nothing');
    motion.see(BodyLayer.bones);
    await tester.pump();
    expect(find.bySemanticsLabel('Kneecap'), findsOneWidget);
  });

  testWidgets('a part that is asked for has something that stands for it', (tester) async {
    final motion = BodyMotion(first: BodyLayer.organs);
    await open(tester, motion);
    expect(find.text('instead'), findsNothing);
    motion.ask(heart);
    await tester.pump();
    expect(find.text('instead'), findsOneWidget);
    expect(find.bySemanticsLabel('Heart'), findsNothing);
  });
}
