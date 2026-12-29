import 'dart:ui' show Tristate;

import 'package:emd_ui/emd_ui.dart';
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
}
