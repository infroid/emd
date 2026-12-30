import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_body_trial/src/find_page.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

var _id = 0;
BodyPart part(BodyNetKind net, String name, String medical, [String side = '']) => BodyPart(
  net: net,
  id: _id++,
  name: name,
  medical: medical,
  side: side,
  hidden: false,
  along: 0,
  firstFace: 0,
  faces: 1,
  firstPoint: 0,
  points: 3,
);

void main() {
  final parts = {
    BodyLayer.organs: [
      part(BodyNetKind.organs, 'Heart', 'Cor'),
      part(BodyNetKind.organs, 'Eyes', 'Oculi'),
      part(BodyNetKind.organs, 'Bladder', 'Vesica urinaria'),
    ],
    BodyLayer.bones: [
      part(BodyNetKind.bones, 'Thigh bone', 'Femur', 'Right'),
      part(BodyNetKind.bones, 'Thigh bone', 'Femur', 'Left'),
    ],
    BodyLayer.muscles: [part(BodyNetKind.muscles, 'Front thigh muscle', 'Quadriceps', 'Left')],
    BodyLayer.vessels: [part(BodyNetKind.vessels, 'Heart', 'Cor')],
  };
  BodyMotion motion() => BodyMotion()..partsOf = (view) => parts[view] ?? const [];

  test('every part stands once in the list, those of the open view first', () {
    final all = everyPart(motion()..see(BodyLayer.bones));
    expect(['${all.first.$2}', for (final f in all) f.$2.name].where((n) => n == 'Heart').length, 1);
    expect('${all.first.$2}', 'Thigh bone, left');
    expect(all.length, 6);
  });

  test('a part is found by its plain name, its medical name and its side', () {
    final all = everyPart(motion());
    List<String> found(String words) => [for (final f in matching(all, words)) '${f.$2}'];
    expect(found('femur'), ['Thigh bone, left', 'Thigh bone, right']);
    expect(found('right thigh'), ['Thigh bone, right']);
    expect(found('thigh'), ['Thigh bone, left', 'Thigh bone, right', 'Front thigh muscle, left']);
    expect(found('  EYE'), ['Eyes']);
    expect(found('gills'), isEmpty);
  });

  testWidgets('typing a name leaves the parts that have it, a tap gives the part and its view', (tester) async {
    Found? got;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (_, child) => EmdTheme(brightness: Brightness.light, child: child!),
        pageRouteBuilder: <T>(settings, builder) =>
            PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
        home: Builder(
          builder: (context) => GestureDetector(
            onTap: () async =>
                got = await Navigator.of(context)
                    .push<Found>(PageRouteBuilder(pageBuilder: (_, _, _) => FindPage(motion: motion()))),
            child: const ColoredBox(color: Color(0xFFFFFFFF), child: SizedBox.expand()),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ColoredBox).first);
    await tester.pumpAndSettle();
    expect(find.text('Heart'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'femur');
    await tester.pumpAndSettle();
    expect(find.text('Heart'), findsNothing);
    await tester.tap(find.text('Thigh bone, right'));
    await tester.pumpAndSettle();
    expect((got?.$1, got?.$2.side), (BodyLayer.bones, 'Right'));
  });
}
