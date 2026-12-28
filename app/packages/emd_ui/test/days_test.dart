import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<int?> press(WidgetTester tester, {required double width, required int chosen, required int day}) async {
    int? got;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: EmdTheme(
          brightness: Brightness.light,
          child: Center(
            child: SizedBox(
              width: width,
              child: EmdDays<int>(
                key: UniqueKey(),
                label: 'Day',
                days: [for (var i = 0; i < 7; i++) DayItem(i, weekday: 'Mon', date: '${i + 10}', say: 'Day $i')],
                chosen: chosen,
                onChanged: (i) => got = i,
              ),
            ),
          ),
        ),
      ),
    );
    final strip = tester.getRect(find.byType(EmdDays<int>)), at = tester.getRect(find.text('${day + 10}'));
    if (at.right <= strip.right && at.left >= strip.left) await tester.tapAt(at.center);
    await tester.pumpAndSettle();
    return got;
  }

  testWidgets('a week fits on a usual phone', (tester) async {
    expect(await press(tester, width: 342, chosen: 0, day: 6), 6);
  });

  testWidgets('on a narrow phone the last day slides in, and a chosen one is in sight from the start', (tester) async {
    expect(await press(tester, width: 312, chosen: 0, day: 6), isNull);
    expect(await press(tester, width: 312, chosen: 6, day: 6), 6);
    await press(tester, width: 312, chosen: 0, day: 0);
    await tester.drag(find.byType(EmdDays<int>), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('16')).right, lessThan(tester.getRect(find.byType(EmdDays<int>)).right));
  });
}
