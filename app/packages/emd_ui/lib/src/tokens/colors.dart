import 'package:flutter/widgets.dart';

import 'fill.dart';

/// The one palette. Violet means act or chosen, amber means keep an eye on this, red means emergency, overdue or destroys
/// something. When all is well there is no colour. Numbers match `mockup/neu/app/tokens.css`.
@immutable
class EmdColors {
  const EmdColors._({
    required this.brightness,
    required this.bg,
    required this.well,
    required this.faceHi,
    required this.faceLo,
    required this.light,
    required this.shade,
    required this.lightIn,
    required this.shadeIn,
    required this.edge,
    required this.scrim,
    required this.fg,
    required this.muted,
    required this.faint,
    required this.action,
    required this.actionHi,
    required this.actionLo,
    required this.actionText,
    required this.amber,
    required this.amberText,
    required this.red,
    required this.redHi,
    required this.redLo,
    required this.redText,
  });

  final Brightness brightness;

  /// The sheet, and every part that rises out of it.
  final Color bg;

  /// The floor of a pressed part.
  final Color well;

  /// Knobs, discs and thumbs only, see [face].
  final Color faceHi, faceLo;

  /// The lit and the shaded side of a raised part, and of a pressed one.
  final Color light, shade, lightIn, shadeIn;

  /// 3:1 edge for fields and switches.
  final Color edge;
  final Color scrim;

  /// Ink. [faint] is for arrows and empty marks, never for words.
  final Color fg, muted, faint;
  final Color action, actionHi, actionLo, actionText;
  final Color amber, amberText;
  final Color red, redHi, redLo, redText;

  bool get isDark => brightness == Brightness.dark;

  /// On a filled part.
  static const on = Color(0xFFFFFFFF);

  /// QR modules, the plaque behind them, and the ground of a camera view. The same in light and dark.
  static const ink = Color(0xFF221F33);
  static const plaque = Color(0xFFFAFAFB);
  static const camera = Color(0xFF17171B);

  /// The shade inside a pressed red or violet part.
  static const redShadeIn = Color(0x995C0618);
  static const violetShadeIn = Color(0x80230852);
  static const fillLightIn = Color(0x38FFFFFF);

  /// Knobs, discs and thumbs.
  EmdFill get face => EmdFill.slope(145, [faceHi, faceLo]);

  /// The one filled button, and what is chosen.
  EmdFill get violet => EmdFill.slope(150, [actionHi, action, actionLo], const [0, .5, 1]);
  EmdFill get danger => EmdFill.slope(150, [const Color(0xFFE04058), red, redLo], const [0, .5, 1]);

  /// A filled red slab: a little darker than the button, small words lie on it.
  EmdFill get alarm => EmdFill.slope(150, [const Color(0xFFD5354C), const Color(0xFFC9213A), redLo], const [0, .48, 1]);
  EmdFill get dome => EmdFill.ball(const Offset(.34, .16), [redHi, red, redLo], const [0, .46, 1]);
  EmdFill get tabDome => EmdFill.ball(const Offset(.36, .04), [redHi, red, redLo], const [0, .34, 1]);
  static const knob = EmdFill.ball(
    Offset(.34, .28),
    [Color(0xFFFFFFFF), Color(0xFFEFEFF2), Color(0xFFCFCFD7)],
    [0, .52, 1],
  );

  /// With "more contrast" on, grey words turn to ink.
  EmdColors get moreContrast => _inked(muted: fg);

  /// The same palette on a violet or red part: every word is white.
  EmdColors get onFill => _inked(fg: on, muted: on, actionText: on, amberText: on, redText: on);

  EmdColors _inked({Color? fg, required Color muted, Color? actionText, Color? amberText, Color? redText}) =>
      EmdColors._(
        brightness: brightness,
        bg: bg,
        well: well,
        faceHi: faceHi,
        faceLo: faceLo,
        light: light,
        shade: shade,
        lightIn: lightIn,
        shadeIn: shadeIn,
        edge: edge,
        scrim: scrim,
        fg: fg ?? this.fg,
        muted: muted,
        faint: muted,
        action: action,
        actionHi: actionHi,
        actionLo: actionLo,
        actionText: actionText ?? this.actionText,
        amber: amber,
        amberText: amberText ?? this.amberText,
        red: red,
        redHi: redHi,
        redLo: redLo,
        redText: redText ?? this.redText,
      );

  static const day = EmdColors._(
    brightness: Brightness.light,
    bg: Color(0xFFF1F1F3),
    well: Color(0xFFE9E9EC),
    faceHi: Color(0xFFF8F8F9),
    faceLo: Color(0xFFEBEBEE),
    light: Color(0xFFFFFFFF),
    shade: Color(0x6B9898A6),
    lightIn: Color(0xFFFFFFFF),
    shadeIn: Color(0x6B8E8E9E),
    edge: Color(0xFF817F8E),
    scrim: Color(0x47545362),
    fg: Color(0xFF25223A),
    muted: Color(0xFF56516D),
    faint: Color(0xFF817F8E),
    action: Color(0xFF6A3DE0),
    actionHi: Color(0xFF7A4FEA),
    actionLo: Color(0xFF5B31CC),
    actionText: Color(0xFF5527C2),
    amber: Color(0xFFC67C08),
    amberText: Color(0xFF7A4600),
    red: Color(0xFFD0243D),
    redHi: Color(0xFFEA6477),
    redLo: Color(0xFFAE1930),
    redText: Color(0xFFA8142C),
  );

  static const night = EmdColors._(
    brightness: Brightness.dark,
    bg: Color(0xFF29292E),
    well: Color(0xFF222226),
    faceHi: Color(0xFF35353B),
    faceLo: Color(0xFF28282D),
    light: Color(0x0FFFFFFF),
    shade: Color(0x8C060609),
    lightIn: Color(0x0EFFFFFF),
    shadeIn: Color(0x99060609),
    edge: Color(0xFF8B8A98),
    scrim: Color(0x8C07070A),
    fg: Color(0xFFF3F1FA),
    muted: Color(0xFFB4AECA),
    faint: Color(0xFF8B8A98),
    action: Color(0xFF7A52F0),
    actionHi: Color(0xFF8159F0),
    actionLo: Color(0xFF6238D8),
    actionText: Color(0xFFC0AEFF),
    amber: Color(0xFFEDA935),
    amberText: Color(0xFFF7C873),
    red: Color(0xFFD22A43),
    redHi: Color(0xFFEA6477),
    redLo: Color(0xFFB01C33),
    redText: Color(0xFFFF9DAB),
  );
}

/// What a word or a line is about. A tone never stands alone: the words say it too.
enum Tone {
  /// Ink. The usual one.
  plain,

  /// Support.
  muted,

  /// Keep an eye on this.
  warn,

  /// Emergency, overdue, failed, or destroys something.
  bad,

  /// Act, or chosen.
  act;

  Color of(EmdColors c) => switch (this) {
    Tone.plain => c.fg,
    Tone.muted => c.muted,
    Tone.warn => c.amberText,
    Tone.bad => c.redText,
    Tone.act => c.actionText,
  };
}
