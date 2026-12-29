import 'dart:math' as math;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  for (final c in [EmdColors.day, EmdColors.night]) {
    test('words can be read in ${c.brightness.name}', () {
      for (final ground in [c.bg, c.well, c.faceHi, c.faceLo]) {
        for (final ink in [c.fg, c.muted, c.actionText, c.amberText, c.redText]) {
          expect(contrast(ink, ground), greaterThanOrEqualTo(4.5), reason: '$ink on $ground');
        }
        for (final mark in [c.edge, c.faint, c.action, c.red]) {
          expect(contrast(mark, ground), greaterThanOrEqualTo(c.isDark ? 2.4 : 3), reason: '$mark on $ground');
        }
      }
    });

    test('white can be read on what is filled in ${c.brightness.name}', () {
      for (final fill in [c.violet, c.danger, c.alarm]) {
        // the first colour is only in the corner, words lie further in
        final middle = Color.lerp((fill as SlopeFill).colors[0], fill.colors[1], .5)!;
        expect(contrast(EmdColors.on, middle), greaterThanOrEqualTo(4.5), reason: '$middle');
      }
    });
  }
}
