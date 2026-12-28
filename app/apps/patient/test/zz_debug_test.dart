import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  testWidgets('x', (t) async {
    final p = await openPhone(t, const PatientApp(first: '/you/family'));
    await p.press(RegExp('^Raj Patel'));
    for (var i = 0; i < 6; i++) {
      final close = find.bySemanticsLabel('Close');
      debugPrint(
        '$i ${close.evaluate().map((e) => '${e.widget.runtimeType} ${t.getRect(find.byWidget(e.widget))}').join(' | ')} hit ${close.hitTestable().evaluate().length} ${find.bySemanticsLabel(RegExp('Close')).hitTestable().evaluate().length}',
      );
      if (i == 2) expect(find.descendant(of: find.byType(EmdSheet), matching: find.byType(EmdButton)), findsOneWidget);
      await p.wait();
    }
  });
}
