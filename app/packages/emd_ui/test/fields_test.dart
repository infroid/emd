import 'dart:ui' show Tristate;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery_test.dart' show phone;

/// A browser switches a field off for screen readers unless the field says that it is on. Android does not, so only this shows it.
void main() {
  Future<SemanticsData> field(WidgetTester tester, Widget part) async {
    await tester.pumpWidget(phone((_) => Center(child: part), Brightness.light));
    await tester.pump(const Duration(seconds: 1));
    final fields = find.semantics.byPredicate((n) => n.getSemanticsData().flagsCollection.isTextField).evaluate();
    return fields.single.getSemanticsData();
  }

  for (final (name, part) in [
    ('a field', const EmdField('Email')),
    ('a search', const EmdSearch('Find a doctor')),
    ('a code', EmdOtp(label: '6 digit code', onChanged: (_) {})),
  ]) {
    testWidgets('$name can be typed in with a screen reader', (tester) async {
      final reader = tester.ensureSemantics();
      final data = await field(tester, part);
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      expect(data.label, isNotEmpty);
      reader.dispose();
    });
  }

  testWidgets('a second click on a code keeps what is typed', (tester) async {
    await tester.pumpWidget(
      phone(
        (_) => Center(
          child: EmdOtp(label: '6 digit code', onChanged: (_) {}),
        ),
        Brightness.light,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final code = tester.widget<EditableText>(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), '12');
    var lost = 0;
    code.focusNode.addListener(() => lost += code.focusNode.hasFocus ? 0 : 1);
    await tester.tap(find.byType(EmdOtp), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    expect(code.focusNode.hasFocus, isTrue);
    expect(lost, 0, reason: 'a field that gets the focus again marks all, and the next digit replaces it');
  }, variant: TargetPlatformVariant.desktop());
}
