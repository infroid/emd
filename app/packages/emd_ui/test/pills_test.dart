import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page(Set<int> chosen) => Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: EmdTheme(
        brightness: Brightness.light,
        child: ListView(
          children: [
            const SizedBox(height: 300),
            EmdPills<int>(
              label: 'Its parts',
              slide: true,
              chosen: chosen,
              onChanged: (_) {},
              options: [for (var i = 0; i < 20; i++) (i, 'Chamber $i')],
            ),
            const SizedBox(height: 900),
          ],
        ),
      ),
    ),
  );

  testWidgets('a line of pills rolls to the one that was chosen elsewhere, and the page stays', (tester) async {
    double middle(int i) => tester.getCenter(find.text('Chamber $i')).dx;
    await tester.pumpWidget(page({15}));
    await tester.pumpAndSettle();
    final wide = tester.view.physicalSize.width / tester.view.devicePixelRatio,
        y = tester.getTopLeft(find.text('Chamber 15')).dy;
    expect(middle(15), inExclusiveRange(0, wide), reason: 'from the first picture on');
    await tester.pumpWidget(page({2}));
    await tester.pumpAndSettle();
    expect(middle(2), inExclusiveRange(0, wide));
    expect(tester.getTopLeft(find.text('Chamber 2')).dy, y);
  });
}
