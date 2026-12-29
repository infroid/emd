import 'package:emd_ui/emd_ui.dart';
import 'package:emd_ui/src/parts/roll_well.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [TabItem('Home', icon: EmdIcons.house), TabItem('SOS'), TabItem('You', icon: EmdIcons.person)];

  /// The size of the dent under the open tab.
  Future<Size> dent(WidgetTester tester, int at) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: EmdTheme(
            brightness: Brightness.light,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: EmdTabBar(items: items, at: at, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return tester.getSize(find.descendant(of: find.byType(RollWell), matching: find.byType(Relief)));
  }

  testWidgets('the dent is a circle under the round SOS, and a pill under a sign with its word', (tester) async {
    final sos = await dent(tester, 1), you = await dent(tester, 2);
    expect(sos.width, sos.height);
    expect(you.width, greaterThan(you.height));
    expect(you.height, sos.height);
  });
}
