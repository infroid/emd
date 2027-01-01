import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a person sees of the page on top before scrolling, against the limits of `mockup/neu/DESIGN.md`. The bottom bar does not
/// count, nor do the words other people wrote in a chat.
class LookCount {
  LookCount.of(WidgetTester tester) : _screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio {
    final page = find.byType(EmdPage).last, foot = find.descendant(of: page, matching: find.byType(EmdFoot));
    _fold = foot.evaluate().isEmpty ? _screen.bottom : tester.getRect(foot.first).top;
    _visit(tester.element(page), null, inHead: false);
  }

  static const mostRaised = 6,
      mostPressed = 6,
      mostFilled = 1,
      mostWords = 45,
      mostWordsToSign = 60,
      longestSentence = 14;

  final Rect _screen;

  /// Where the buttons at the bottom begin: words of the page below it are only read after scrolling.
  late final double _fold;
  bool _inFoot = false;
  final words = <String>[];

  /// Groups count once: the element of the group, or the part itself.
  final raised = <Element>{}, pressed = <Element>{};
  final long = <String>[];
  int filled = 0;

  /// The slab of the last rows: its switches are one group.
  Element? _slab;

  /// A picture, a dial, a chart: every page needs one.
  bool hasPicture = false;

  List<String> wrong({bool signs = false}) => [
    if (words.length > (signs ? mostWordsToSign : mostWords)) '${words.length} words: ${words.join(' ')}',
    if (raised.length > mostRaised) '${raised.length} raised parts',
    if (pressed.length > mostPressed) '${pressed.length} pressed parts',
    if (filled > mostFilled) '$filled filled buttons',
    for (final s in long) 'long sentence: $s',
    if (!hasPicture) 'nothing to look at',
  ];

  void _visit(Element e, Element? group, {required bool inHead}) {
    final w = e.widget;
    if (w is EmdSlab) _slab = e;
    if (w is EmdBubble || w is EmdTabBar || (w is Offstage && w.offstage)) return;
    final head = inHead || w is EmdHead || w is EmdBigHead, own = group ?? (_isGroup(w) ? e : null);
    if (e is RenderObjectElement && _seen(e.renderObject)) {
      switch (e.renderObject) {
        // the letters under the beads are the days of the week and no words
        case final RenderParagraph text when own?.widget is! EmdBeads && (_inFoot || _topOf(text) < _fold):
          _read(text.text.toPlainText(includePlaceholders: false));
        case final RenderRelief relief when !head:
          if (relief.isUp && !_isWell(own?.widget)) raised.add(own ?? e);
          if (relief.isDent) pressed.add(own?.widget is EmdSwitch ? _slab ?? own! : own ?? e);
      }
    }
    if (_isPicture(w) && _seen(e.renderObject)) hasPicture = true;
    if (w is EmdButton && (w.kind == ButtonKind.primary || w.kind == ButtonKind.danger) && _seen(e.renderObject)) {
      filled++;
    }
    // a face or a leaf is not a part to press
    if (w is EmdAvatar || w is EmdLeaf || w is EmdTick) return;
    final foot = _inFoot;
    _inFoot = foot || w is EmdFoot;
    e.visitChildren((child) => _visit(child, own, inHead: head));
    _inFoot = foot;
  }

  static bool _isGroup(Widget w) =>
      w is EmdKeys ||
      w is EmdRings ||
      w is EmdSigns ||
      w is EmdPath ||
      w is EmdWay ||
      w is EmdDoseDay ||
      w is EmdPills ||
      w is EmdSeg ||
      w is EmdViews ||
      w is EmdDays ||
      w is EmdTimes ||
      w is EmdStepper ||
      w is EmdSwitch ||
      w is EmdSlider ||
      w is EmdTrack ||
      w is EmdBeads ||
      w is EmdDial ||
      w is EmdDayBar ||
      w is EmdRange ||
      w is EmdStages ||
      w is EmdSteps ||
      w is EmdOtp ||
      w is EmdPlaces ||
      w is EmdTalkBar;

  /// What rolls in a groove of its own is not one more part on the sheet: the groove counts, as in `mockup/neu/check.mjs`.
  static bool _isWell(Widget? w) =>
      w is EmdSwitch || w is EmdSeg || w is EmdDays || w is EmdStepper || w is EmdSlider || w is EmdTrack;

  static bool _isPicture(Widget w) =>
      w is EmdObject ||
      (w is EmdAvatar && w.pic != null) ||
      w is EmdDial ||
      w is EmdMiniDial ||
      w is EmdLeaf ||
      w is EmdTrend ||
      w is EmdBars ||
      w is EmdTrack ||
      w is EmdBeads ||
      w is EmdQr ||
      w is EmdDish ||
      w is EmdSteps ||
      w is EmdDayBar ||
      w is EmdRange ||
      w is EmdStages ||
      w is EmdSpark ||
      w is EmdPlaces ||
      w is EmdTalkBar;

  void _read(String text) {
    final word = RegExp(r'[\p{L}\p{N}]', unicode: true);
    List<String> count(String s) => s.split(RegExp(r'\s+')).where(word.hasMatch).toList();
    words.addAll(count(text));
    long.addAll(text.split(RegExp(r'[.?!।]\s|\n')).where((s) => count(s).length > longestSentence));
  }

  static double _topOf(RenderBox r) => r.localToGlobal(Offset.zero).dy;

  bool _seen(RenderObject? r) {
    if (r is! RenderBox || !r.attached || !r.hasSize || r.size.isEmpty) return false;
    final at = MatrixUtils.transformRect(r.getTransformTo(null), Offset.zero & r.size);
    return at.top < _screen.bottom - 12 && at.bottom > 0 && at.left < _screen.right && at.right > 0;
  }
}
