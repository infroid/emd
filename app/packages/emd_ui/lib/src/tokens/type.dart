import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Six sizes, one font. 48 the number, 28 page, 20 title, 17 heading, 16 text, 14 support, and 11.5 only under the tab icons.
abstract final class EmdType {
  static const _package = 'packages/emd_ui/';
  static const family = '${_package}Jakarta';
  static const fallback = ['${_package}Devanagari', 'Noto Sans', 'Roboto', 'sans-serif'];

  static const hero = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 48,
    height: 1.05,
    fontWeight: FontWeight.w700,
    letterSpacing: -2.2,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const page = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -.78,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const title = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -.4,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const head = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -.25,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const text = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const small = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Only under the icons of the tab bar.
  static const tab = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 11.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Id numbers only: all digits equally wide.
  static const mono = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w600,
    letterSpacing: .3,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

extension EmdTextStyle on TextStyle {
  /// Hindi letters hang from a line: no tight spacing, and more room between lines.
  TextStyle inTongue(BuildContext context, {String? lang}) {
    if ((lang ?? Localizations.maybeLocaleOf(context)?.languageCode) != 'hi') return this;
    return copyWith(letterSpacing: 0, height: math.max(height ?? 0, 1.45));
  }

  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get semi => copyWith(fontWeight: FontWeight.w600);
  TextStyle get strong => copyWith(fontWeight: FontWeight.w700);

  /// All digits equally wide, so doses and readings line up and do not jump.
  TextStyle get digits => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
