import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/rendering.dart' show RenderFittedBox;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'every_screen.dart';
import 'phone.dart';

/// One part of a screen as Claude Design knows it: the name of the part in `design-system/`, what it was given, and what lies in it.
typedef DesignNode = Map<String, Object?>;

/// Reads what is on the screen as parts of the design system. A press is kept in [presses], and its number in the part, so that
/// [writeForDesign] can find out where it leads.
class DesignReader {
  DesignReader([this.more]);

  /// Knows the parts that only one app has, and that this package therefore does not know.
  final DesignNode? Function(DesignReader reader, Element e)? more;
  final presses = <VoidCallback>[];

  /// What has no counterpart in the design system: nothing should be in here.
  final unknown = <String>{};

  List<DesignNode> read(WidgetTester tester) => _walk(tester.binding.rootElement!);

  List<DesignNode> _walk(Element e) {
    final own = _part(e) ?? _menu(e) ?? more?.call(this, e) ?? _layout(e);
    if (own != null) return [own];
    final w = e.widget;
    if (w is CustomPaint && (w.painter ?? w.foregroundPainter) != null) {
      unknown.add('${w.painter ?? w.foregroundPainter}');
    }
    if (w is Image) unknown.add('Image ${w.image}');
    return _below(e);
  }

  List<DesignNode> _below(Element e) {
    final out = <DesignNode>[];
    e.debugVisitOnstageChildren((child) => out.addAll(_walk(child)));
    return out;
  }

  /// What [slot], a widget that was given to the part of [e], has become.
  List<DesignNode> _slot(Element e, Widget? slot) {
    if (slot == null) return const [];
    Element? found;
    void look(Element at) {
      if (found != null) return;
      if (identical(at.widget, slot)) {
        found = at;
      } else {
        at.debugVisitOnstageChildren(look);
      }
    }

    e.debugVisitOnstageChildren(look);
    return found == null ? const [] : _walk(found!);
  }

  List<DesignNode> _slots(Element e, Iterable<Widget> slots) => [for (final s in slots) ..._slot(e, s)];

  /// [part] with what it was [given], where [e] stands.
  DesignNode nodeOf(Element e, String part, Map<String, Object?> given, [List<DesignNode> inside = const []]) => {
    'c': part,
    'p': {
      for (final MapEntry(:key, :value) in given.entries)
        if (value != null && value != false) key: value,
    },
    if (inside.isNotEmpty) 'k': inside,
    'r': _place(e),
  };

  List<double>? _place(Element e) {
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    final at = box.localToGlobal(Offset.zero);
    return [
      for (final n in [at.dx, at.dy, box.size.width, box.size.height]) (n * 10).round() / 10,
    ];
  }

  int? _press(VoidCallback? go) {
    if (go == null) return null;
    presses.add(go);
    return presses.length - 1;
  }

  static final _names = {
    for (final MapEntry(:key, :value)
        in (jsonDecode(File('../../packages/emd_ui/tool/icons.json').readAsStringSync()) as Map).entries)
      (value as List).first as int: key as String,
  };
  String? _icon(EmdIcon? i) => i == null ? null : _names[i.line.codePoint];
  String? _obj(Obj? o) => o?.file.replaceAll('.webp', '');
  String? _tone(Tone t, [Tone usual = Tone.plain]) => t == usual ? null : t.name;
  String _n(num v) => v == v.roundToDouble() ? '${v.round()}' : '${double.parse(v.toStringAsFixed(3))}';

  Map<String, Object?> _fill(RingFill? f, RingPart tone) => {
    ...switch (f) {
      null => const {},
      RingShare(:final share) => {'share': _n(share)},
      RingPieces(:final parts) => {'parts': parts.map((p) => p.name).join(' ')},
      RingGauge(:final value, :final min, :final max, :final lo, :final hi) => {
        'value': _n(value),
        'min': _n(min),
        'max': _n(max),
        if (lo != null) 'lo': _n(lo),
        if (hi != null) 'hi': _n(hi),
      },
    },
    if (tone != RingPart.done) 'tone': tone.name,
  };

  /// A picture or first letters.
  Map<String, Object?> _face(String initials, Obj? pic) => pic != null ? {'pic': _obj(pic)} : {'initials': initials};

  // ------------------------------------------------------------------------------------------------ the parts of the design system
  DesignNode? _part(Element e) {
    final w = e.widget;
    DesignNode node(String part, Map<String, Object?> given, [List<DesignNode> inside = const []]) =>
        nodeOf(e, part, given, inside);
    return switch (w) {
      // the frame
      EmdPage() => {
        'c': 'all',
        'k': [
          ..._slot(e, w.head),
          if (w.body != null)
            node('body', {}, _slot(e, w.body))
          else
            node('Page', {'end': w.fromEnd}, [..._notice(e), ..._slots(e, w.children)]),
          ..._slot(e, w.foot),
        ],
      },
      EmdHead() => node('Head', {
        'title': w.title,
        'sub': w.sub,
        if (w.face != null) ..._face(w.face!.initials, w.face!.pic),
        ..._back(e, w.leading),
      }, _slots(e, w.trailing)),
      EmdBigHead() => node('BigHead', {'title': w.title, 'over': w.over}, _keysOf(_slot(e, w.trailing))),
      EmdWideHead() => node(
        'WideHead',
        {'title': w.title, 'sub': w.sub, ..._back(e, w.leading)},
        [
          for (final (value, word) in w.numbers)
            {
              'c': 'Count',
              'p': {'value': value, 'word': word},
            },
          ..._slots(e, w.trailing),
        ],
      ),
      EmdSection() => node('Section', {
        'title': w.title,
        'action': w.action,
        'first': w.first,
        'tap': w.action == null ? null : _press(w.onAction),
      }),
      EmdFoot() => node('Foot', {'note': w.note}, _slots(e, w.children)),
      EmdTabBar() => node('TabBar', {'sunk': w.sunk}, _tabs(w.items, w.at, w.onChanged)),
      EmdRail() => node('Rail', {'name': w.name, 'obj': _obj(w.obj)}, _tabs(w.items, w.at, w.onChanged)),
      EmdPanes() => node('Panes', {}, _slots(e, w.panes)),
      EmdPane() => node(
        'Pane',
        {'flex': w.width == null ? '${w.flex}' : null, 'width': w.width == null ? null : _n(w.width!)},
        [
          ..._slots(e, w.children),
          if (w.foot.isNotEmpty) {'c': 'PaneFoot', 'k': _slots(e, w.foot)},
        ],
      ),
      EmdSheet() => node(
        'Sheet',
        {'title': w.title, 'sub': w.sub},
        [
          ..._slots(e, w.children),
          if (w.foot.isNotEmpty) {'c': 'SheetFoot', 'k': _slots(e, w.foot)},
        ],
      ),
      EmdFade() => {'c': 'none'},
      // words and space
      Gap() => {
        'c': 'gap',
        'p': {'size': w.size},
      },
      Words() => _words(e, w),
      WordParts() => _wordParts(e, w),
      WordLink() => node('Link', {'words': w.data, 'say': w.label, 'tap': _press(w.onPressed)}),
      EmdUnder() => node('Under', {'words': w.data, 'say': w.label, 'tap': _press(w.onPressed)}),
      // actions
      EmdButton() => node('Button', {
        'words': w.words,
        'kind': w.kind == ButtonKind.primary ? null : w.kind.name,
        'icon': _icon(w.icon),
        'iconAfter': _icon(w.iconAfter),
        'small': w.small,
        'red': w.red,
        'wide': w.wide,
        'off': w.onPressed == null,
        'say': w.label,
        'tap': _press(w.onPressed),
      }),
      EmdButtons() => node('Buttons', {}, _slots(e, w.children)),
      EmdKey() => node('Key', {
        'icon': _icon(w.icon),
        'letters': w.letters,
        'say': w.label,
        'kind': w.kind == KeyKind.raised ? null : w.kind.name,
        if (w.on != null) 'on': w.on! ? true : 'false',
        'news': w.news,
        'size': w.size == 52 ? null : _n(w.size),
        'off': w.onPressed == null,
        'tap': _press(w.onPressed),
      }),
      EmdKeys() => node(
        'Keys',
        {'columns': '${w.columns}'},
        [
          for (final k in w.items)
            {
              'c': 'KeyItem',
              'p': {
                'label': k.label,
                'sub': ?k.sub,
                'tone': ?_tone(k.tone, Tone.muted),
                'icon': ?_icon(k.icon),
                'obj': ?_obj(k.obj),
                if (w.big) 'big': true,
                if (k.on != null) 'on': k.on! ? true : 'false',
                if (k.news) 'news': true,
                'say': ?k.say,
                'tap': ?_press(k.onPressed),
              },
            },
        ],
      ),
      SosDome() => node('SosDome', {
        'words': w.words,
        'sub': w.sub,
        'small': w.small,
        'say': w.label,
        'tap': _press(w.onHeld),
      }),
      // lists
      EmdSlab() => node('Slab', {
        'pad': w.isPad,
        'tone': w.tone == SlabTone.plain ? null : w.tone.name,
        'choice': w.choice,
        'label': w.label,
        'tap': _press(w.onPressed),
      }, _slots(e, w.children)),
      EmdRow() => _row(e, w),
      EmdFactLines() => node('Facts', {}, [
        for (final (i, l) in w.lines.indexed)
          {
            'c': 'Fact',
            'p': {
              'name': l.name,
              'value': l.value,
              'tone': ?_tone(l.tone),
              if (w.total && i == w.lines.length - 1) 'total': true,
            },
          },
      ]),
      EmdTable() => _table(e, w),
      EmdPager() => node('Pager', {
        'from': '${w.from + 1}',
        'size': '${w.size}',
        'of': '${w.of}',
        'words': TableScope.of(e).range(w.from + 1, math.min(w.from + w.size, w.of), w.of),
        'less': TableScope.of(e).before,
        'more': TableScope.of(e).next,
      }),
      EmdDrop() => node('Drop', {
        'words': w.words,
        'sub': w.sub,
        'obj': w.obj == Obj.upload ? null : _obj(w.obj),
        'action': w.action,
        'over': w.over,
        'off': w.onPressed == null,
      }),
      EmdUpload() => node('Upload', {
        'name': w.name,
        'words': w.words,
        'obj': _obj(w.obj),
        'state': w.state.name,
        'share': w.state == UploadState.going ? _n(w.share) : null,
        'retry': w.retry,
        'stop': w.stop,
      }),
      EmdProse() => node(
        'Prose',
        {'lang': w.lang},
        [
          for (final p in w.parts)
            {
              'c': 'prose',
              'p': {'kind': p.kind.name, 'words': p.words, 'points': p.points},
            },
        ],
      ),
      EmdAvatar() => node('Avatar', {
        if (w.icon != null) 'icon': _icon(w.icon) else ..._face(w.initials, w.pic),
        'size': w.size == 46 ? null : _n(w.size),
      }),
      EmdFaces() => node('Faces', {
        'pics': w.people.where((p) => p.pic != null).map((p) => _obj(p.pic)).join(' '),
        'initials': w.people.where((p) => p.pic == null).map((p) => p.initials).join(' '),
        'label': w.label,
      }),
      EmdWho() => node('Who', {
        'name': w.name,
        'sub': w.sub,
        ..._face(w.initials, w.pic),
        'small': w.small,
      }, _slots(e, w.children)),
      EmdLeaf() => node('Leaf', {'day': w.day, 'month': w.month, 'icon': _icon(w.icon)}),
      EmdMore() => node('More', {
        'title': w.title,
        'icon': _icon(w.icon),
        'obj': _obj(w.obj),
        'open': w.open,
        'quiet': w.quiet,
      }, _slots(e, w.children)),
      EmdTimeline() => node('Timeline', {}, [
        for (final s in w.stops)
          {
            'c': 'Stop',
            'p': {'title': s.title, 'sub': ?s.sub, if (s.state != StopState.done) 'state': s.state.name},
          },
      ]),
      EmdStatus() => node('Status', {'words': w.words, 'tone': _tone(w.tone, Tone.muted), 'news': w.news}),
      EmdNote() => node('Note', {
        'words': w.words,
        'title': w.title,
        'tone': _tone(w.tone, Tone.muted),
        'icon': _icon(w.icon),
        'action': w.action,
        'tap': w.action == null ? null : _press(w.onAction),
      }),
      EmdPoints() => node('Points', {}, [
        for (final (icon, words) in w.items)
          {
            'c': 'Point',
            'p': {'words': words, 'icon': _icon(icon)},
          },
      ]),
      EmdStateLine() => node('StateLine', {
        'words': w.words,
        'icon': _icon(w.icon),
        'tone': _tone(w.tone, Tone.muted),
        'action': w.action,
        'tap': _press(w.onAction),
      }),
      EmdTick() => node('Tick', {'on': w.on, 'square': w.square, 'wrong': w.wrong}),
      EmdObject() => node('Obj', {'name': _obj(w.obj), 'size': _n(w.size)}),
      Ic() => node('Icon', {'name': _icon(w.icon), 'size': _n(w.size), 'on': w.chosen}),
      NewsDot() => {'c': 'none'},
      // numbers
      EmdDial() => node('Dial', {
        'parts': w.parts?.map((p) => p.name).join(' '),
        if (w.value != null) w.lo != null || w.hi != null ? 'value' : 'share': _n(w.value!),
        if (w.lo != null || w.hi != null) ...{
          'min': _n(w.min),
          'max': _n(w.max),
          if (w.lo != null) 'lo': _n(w.lo!),
          if (w.hi != null) 'hi': _n(w.hi!),
        },
        'tone': w.tone == RingPart.done ? null : w.tone.name,
        'plain': w.plain,
        'size': w.size == (w.plain ? 184 : 260) ? null : _n(w.size),
        'label': w.label,
        'tap': _press(w.onPressed),
      }, _slots(e, w.children)),
      DiscNumber() => node('DiscNumber', {'words': w.words}),
      DiscTitle() => node('DiscTitle', {'words': w.words}),
      DiscSmall() => node('DiscSmall', {'words': w.words, 'tone': _tone(w.tone, Tone.muted)}),
      DiscAction() => node('DiscAction', {'words': w.words}),
      EmdMiniDial() => node('MiniDial', {
        ..._fill(w.fill, w.tone),
        'number': w.number,
        'unit': w.unit,
        'obj': _obj(w.obj),
        'icon': _icon(w.icon),
        'size': w.size == 88 ? null : _n(w.size),
        'raised': w.raised,
        'flat': w.flat,
        'alert': w.alert?.name,
        'label': w.label,
      }),
      EmdRings() => node(
        'Rings',
        {'columns': w.columns == 3 ? null : '${w.columns}'},
        [
          for (final r in w.items)
            {
              'c': 'Ring',
              'p': {
                ..._fill(r.fill, r.tone),
                'number': ?r.number,
                'unit': ?r.unit,
                'obj': ?_obj(r.obj),
                'icon': ?_icon(r.icon),
                if (w.size != 88) 'size': _n(w.size),
                'label': r.label,
                'under': ?r.under,
                'sub': ?r.sub,
                'subTone': ?r.subTone?.name,
                'alert': ?r.alert?.name,
                'say': ?r.say,
                'tap': ?_press(r.onPressed),
              },
            },
        ],
      ),
      EmdBig() => node('Big', {
        'value': w.value,
        'unit': w.unit,
        'over': w.over,
        'tone': _tone(w.tone, Tone.muted),
        'center': w.center,
      }),
      EmdFacts() => node('Numbers', {}, [
        for (final (value, word) in w.items)
          {
            'c': 'Num',
            'p': {'value': value, 'word': word},
          },
      ]),
      EmdTrack() => node('Track', {'value': _n(w.value), 'low': w.low, 'label': w.label}),
      EmdDayBar() => node('DayBar', {'parts': w.parts.map((p) => p.name).join(' '), 'label': w.label}),
      EmdRange() => node('Range', {
        'value': _n(w.value),
        'lo': _n(w.lo),
        'hi': _n(w.hi),
        'tone': _tone(w.tone),
        'label': w.label,
      }),
      EmdStages() => node('Stages', {'at': '${w.at}', 'of': '${w.of}', 'bad': w.bad, 'label': w.label}),
      EmdTrend() => node('Trend', {
        'series': w.series.map(_n).join(' '),
        'lo': w.lo == null ? null : _n(w.lo!),
        'hi': w.hi == null ? null : _n(w.hi!),
        'height': w.height == 110 ? null : _n(w.height),
        'label': w.label,
      }),
      EmdSpark() => node('Spark', {
        'series': w.series.map(_n).join(' '),
        'lo': w.lo == null ? null : _n(w.lo!),
        'hi': w.hi == null ? null : _n(w.hi!),
      }),
      EmdBars() => node('Bars', {
        'series': w.series.map(_n).join(' '),
        'goal': w.goal == null ? null : _n(w.goal!),
        'height': w.height == 110 ? null : _n(w.height),
        'label': w.label,
      }),
      EmdBeads() => node('Beads', {
        'values': w.values.map((v) => v == null ? '-' : _n(v)).join(' '),
        'words': w.words?.join(' '),
        'label': w.label,
      }),
      EmdDoseDay() => node('DoseDay', {
        for (final p in DayPart.values) p.name: w.amounts[p] ?? '0',
        'names': DayPart.values.map((p) => w.names[p]).join(', '),
        'label': w.label,
      }),
      // moments
      EmdDish() => node('Dish', {'size': w.size == 200 ? null : _n(w.size)}, _slot(e, w.child)),
      EmdMoment() => node('Moment', {
        'title': w.title,
        'words': w.words,
        'obj': _obj(w.obj),
        'icon': _icon(w.icon),
        'small': w.small,
        if (w.hero != null) 'hero': _slot(e, w.hero),
      }, _slots(e, w.children)),
      EmdEmpty() => node('Empty', {
        'title': w.title,
        'words': w.words,
        'obj': _obj(w.obj),
        'icon': _icon(w.icon),
        'action': w.action,
        'actionIcon': _icon(w.actionIcon),
        'tap': _press(w.onAction),
      }),
      EmdError() => node('Failed', {
        'title': w.title,
        'words': w.words,
        'icon': _icon(w.icon),
        'retry': w.retry,
        'back': w.back,
        'tap': _press(w.onRetry),
      }),
      EmdNoPermission() => node('NoPermission', {
        'title': w.title,
        'why': w.why,
        'icon': _icon(w.icon),
        'settings': w.settings,
        'manual': w.manual,
        'tap': _press(w.onManual),
      }),
      EmdSteps() => node('Steps', {'at': '${w.at}', 'of': '${w.of}', 'label': w.label}),
      EmdWay() => node('Way', {
        for (final (side, end) in [('start', w.from), ('end', w.to)]) ...{
          side: end.word,
          if (end.pic != null)
            '${side}Pic': _obj(end.pic)
          else if (end.icon != null)
            '${side}Icon': _icon(end.icon)
          else
            '${side}Initials': end.initials,
          '${side}Sub': end.sub,
          '${side}Tone': _tone(end.tone, Tone.muted),
        },
        'ride': _obj(w.ride),
        'at': _n(w.at),
        'tone': w.tone == RingPart.done ? null : w.tone.name,
        'label': w.label,
      }),
      EmdSigns() => node('Signs', {}, [
        for (final s in w.items)
          {
            'c': 'Sign',
            'p': {'words': s.words, 'icon': ?_icon(s.icon), 'obj': ?_obj(s.obj), 'tone': ?_tone(s.tone)},
          },
      ]),
      EmdPath() => node(
        'Path',
        {'label': w.label},
        [
          for (final s in w.stations)
            {
              'c': 'Station',
              'p': {'say': s.say, 'icon': _icon(s.icon), 'state': s.state.name, 'time': ?s.time},
            },
        ],
      ),
      EmdSpin() => node('Spin', {'size': _n(w.size)}),
      EmdWait() => node('Wait', {'words': w.words, 'center': w.center}),
      EmdLoading() => node('Loading', {'words': w.words, 'rows': '${w.rows}'}),
      EmdDone() => node('Done', {'size': _n(w.size)}),
      // choices
      EmdPillsOff() => node(
        'Pills',
        {'label': w.label},
        [
          for (final (_, words) in w.options)
            {
              'c': 'Pill',
              'p': {'words': words, 'iconAfter': 'x-lg'},
            },
        ],
      ),
      EmdPills() => node(
        'Pills',
        {'label': w.label, 'slide': w.slide, 'lead': w.lead},
        [
          for (final (value, words) in w.options)
            {
              'c': 'Pill',
              'p': {'words': words, 'on': _chosen(w).contains(value) ? true : 'false'},
            },
        ],
      ),
      EmdPill() => node('Pill', {
        'words': w.words,
        if (w.on != null) 'on': w.on! ? true : 'false',
        'icon': _icon(w.icon),
        'iconAfter': _icon(w.iconAfter),
        'tight': w.tight,
        'say': w.say,
        'tap': _press(w.onPressed),
      }),
      EmdSwitch() => node('Switch', {
        'on': w.on ? true : 'false',
        'label': w.label,
        'off': (w as dynamic).onChanged == null,
      }),
      EmdSeg() => node(
        'Seg',
        {'label': w.label},
        [
          for (final (i, (value, words)) in w.options.indexed)
            {
              'c': 'SegItem',
              'p': {'words': words, if (value == (w as dynamic).chosen) 'on': true, 'lang': ?w.langs?[i]},
            },
        ],
      ),
      EmdCheck() => node('Check', {'words': w.words, 'note': w.note, 'on': w.on, 'wrong': w.wrong}),
      EmdDays() => node(
        'Days',
        {'label': w.label},
        [
          for (final d in w.days)
            {
              'c': 'Day',
              'p': {
                'weekday': d.weekday,
                'date': d.date,
                'say': d.say,
                if (d.value == (w as dynamic).chosen) 'on': true,
                if (d.off) 'off': true,
              },
            },
        ],
      ),
      EmdTimes() => _times(e, w),
      EmdStepper() => node('Stepper', {
        'value': _n(w.value),
        'min': w.min == 0 ? null : _n(w.min),
        'max': w.max == 99 ? null : _n(w.max),
        'step': w.step == 1 ? null : _n(w.step),
        'words': w.words,
        'less': w.less,
        'more': w.more,
      }),
      EmdSlider() => node('Slider', {
        'value': _n(w.value),
        'min': w.min == 0 ? null : _n(w.min),
        'max': w.max == 10 ? null : _n(w.max),
        'steps': w.steps == 10 ? null : '${w.steps}',
        'label': w.label,
      }),
      EmdWheels() => node('Wheels', {}, [
        for (final one in w.wheels)
          {
            'c': 'Wheel',
            // five are seen: the chosen one in the middle
            'p': {
              'items': [
                for (var i = one.at - 2; i <= one.at + 2; i++) i < 0 || i >= one.items.length ? ' ' : one.items[i],
              ].join(','),
              'at': '2',
              'label': one.label,
            },
          },
      ]),
      EmdField() => _field(e, w),
      EmdPicker() => node('Picker', {
        'name': w.name,
        'value': w.value,
        'hint': w.hint,
        'icon': w.icon == EmdIcons.chevronDown ? null : _icon(w.icon),
        'tap': _press(w.onPressed),
      }),
      EmdSearch() => node('Search', {
        'hint': w.hint,
        'value': w.controller?.text.isEmpty ?? true ? null : w.controller!.text,
        'opens': w.onOpen != null,
        'tap': _press(w.onOpen),
      }),
      EmdOtp() => node('Otp', {
        'value': w.controller?.text,
        'length': w.length == 6 ? null : '${w.length}',
        'wrong': w.wrong,
        'label': w.label,
      }),
      // care
      EmdQr() => node('Qr', {
        'data': w.data,
        'size': w.size == 190 ? null : _n(w.size),
        'onSlab': w.onSlab,
        'label': w.label,
      }),
      EmdViews() => node(
        'Views',
        {'label': w.label},
        [
          for (final (i, v) in w.items.indexed)
            {
              'c': 'View',
              'p': {
                'label': v.label,
                'picture': _file(v.picture),
                if (i == w.chosen) 'on': true,
                if (v.watch) 'watch': true,
                'say': ?v.say,
                'tap': _press(() => w.onChosen(i)),
              },
            },
        ],
      ),
      EmdPlaces() => node(
        'Places',
        {'wide': w.wide},
        [
          for (final (i, p) in w.places.indexed)
            {
              'c': 'Place',
              'p': {
                'name': p.name,
                'sub': ?p.sub,
                if (p.state != PlaceState.taken) 'state': p.state.name,
                if (p.on) 'on': true,
                'say': p.say,
                if (w.onOpen != null) 'tap': _press(() => w.onOpen!(i)),
              },
            },
        ],
      ),
      EmdBubble() => node('Bubble', {
        'words': w.words,
        'mine': w.mine,
        'icon': _icon(w.icon),
        'note': w.note,
      }, _slots(e, w.children)),
      EmdWhen() => node('When', {'words': w.words}),
      EmdTalkBar() => node('TalkBar', {}, _slots(e, [...w.before, w.field, ...w.after])),
      EmdFace() => node('Face', {..._face(w.initials, w.pic), 'size': w.size == 240 ? null : _n(w.size)}),
      EmdSelf() => node('Self', {'label': w.label}, _slot(e, w.child)),
      EmdFinder() => node('Finder', {
        'looking': w.looking ? null : 'false',
        'wide': w.wide,
        'label': w.label,
      }, _slot(e, w.child)),
      _ => null,
    };
  }

  /// The line of a page without internet. It lies above what scrolls.
  List<DesignNode> _notice(Element page) => const [];

  /// `m-organs` for `m_organs.webp`.
  static String? _file(ImageProvider picture) =>
      picture is AssetImage ? picture.assetName.split('/').last.split('.').first.replaceAll('_', '-') : null;

  Set<Object?> _chosen(EmdPills<Object?> w) => {...?((w as dynamic).chosen as Set?)};

  List<DesignNode> _tabs(List<TabItem> items, int at, ValueChanged<int> go) => [
    for (final (i, t) in items.indexed)
      {
        'c': 'Tab',
        'p': {
          'label': t.label,
          if (t.icon == null) 'dome': true else 'icon': _icon(t.icon),
          if (i == at) 'on': true,
          if (t.news) 'news': true,
          'tap': _press(() => go(i)),
        },
      },
  ];

  /// The key in front of a title is a part of the head itself.
  Map<String, Object?> _back(Element e, Widget? leading) {
    final key = _slot(e, leading).firstOrNull;
    if (key == null) return const {};
    final given = key['p']! as Map<String, Object?>;
    return {'back': true, 'tap': given['tap'], if (given['icon'] == 'x-lg') 'close': true};
  }

  /// Keys that stand side by side are the children of the head: the row between them is not needed.
  List<DesignNode> _keysOf(List<DesignNode> nodes) => [
    for (final n in nodes)
      if (n['c'] == 'div')
        ..._keysOf((n['k'] as List? ?? const []).cast())
      else if (n['c'] != 'gap' && n['c'] != 'none')
        n,
  ];

  DesignNode _words(Element e, Words w) {
    final size = (e as StatelessElement).findText();
    return {
      'c': 'p',
      'p': {
        'type': size,
        'tone': ?_tone(w.tone),
        if (w.strong) 'strong': true,
        if (w.center) 'center': true,
        if (w.digits) 'num': true,
        'lang': ?w.lang,
        'lines': ?w.lines,
      },
      'x': w.data,
      'r': _place(e),
    };
  }

  DesignNode _wordParts(Element e, WordParts w) => {
    'c': 'p',
    'p': {'type': (e as StatelessElement).findText(), 'tone': ?_tone(w.tone), if (w.center) 'center': true},
    'parts': [
      for (final p in w.parts) {'x': p.words, if (p.strong) 'strong': true, if (p.tone != null) 'tone': p.tone!.name},
    ],
    'r': _place(e),
  };

  DesignNode _row(Element e, EmdRow w) {
    final lead = w.lead, front = <String, Object?>{};
    var other = const <DesignNode>[];
    if (lead is EmdLeaf && lead.day != null) {
      front.addAll({'day': lead.day, 'month': lead.month});
    } else if (lead is EmdAvatar && lead.icon == null && lead.size == 46) {
      front.addAll(_face(lead.initials, lead.pic));
    } else if (lead != null) {
      other = _slot(e, lead);
    }
    final under = _slots(e, w.under), news = w.news;
    return nodeOf(e, 'Row', {
      'title': w.title,
      'fact': w.fact,
      'sub': w.sub,
      'subTone': _tone(w.subTone, Tone.muted),
      'icon': lead == null ? _icon(w.icon) : null,
      'obj': lead == null ? _obj(w.obj) : null,
      ...front,
      if (other.isNotEmpty) 'lead': other,
      if (under.isNotEmpty) 'under': under,
      'value': w.value,
      'unit': w.unit,
      'valueSub': w.valueSub,
      'valueTone': _tone(w.valueTone),
      'when': w.when,
      'acts': w.acts,
      if (w.opens != null) 'opens': w.opens! ? true : 'false',
      'danger': w.danger,
      if (w.picked != null) 'picked': w.picked! ? true : 'false',
      'many': w.many,
      if (news != null) 'news': news ? true : 'false',
      'say': w.say,
      'lang': w.lang,
      'tap': _press(w.onPressed),
    }, _slot(e, w.end));
  }

  /// A table where there is room for one, else the rows it became.
  DesignNode? _table(Element e, EmdTable<Object?> w) {
    final cells = <Element>[];
    void look(Element at) => at.widget is EmdCell || _isCell(at) ? cells.add(at) : at.debugVisitOnstageChildren(look);
    final room = _place(e)![2];
    if (room < EmdTable.least) return null;
    final shown = [
      for (final c in w.columns)
        if (c.from <= room) c,
    ];
    e.debugVisitOnstageChildren(look);
    final dyn = w as dynamic;
    final heads = shown.length, lines = cells.length ~/ heads - 1;
    DesignNode cell(int i, {bool head = false}) {
      final col = shown[i % heads], at = cells[i], one = at.widget;
      final given = one is EmdCell
          ? {
              'words': one.words,
              if (!head) ...{
                'sub': one.sub,
                'tone': _tone(one.tone),
                'subTone': _tone(one.subTone, Tone.muted),
                'strong': one.strong,
              },
            }
          : <String, Object?>{};
      return nodeOf(at, 'Cell', {
        ...given,
        'head': head,
        'end': col.end,
        'flex': col.flex == 2 ? null : '${col.flex}',
        if (head) 'words': col.name,
        if (head && col.sorts) 'sort': 'can',
      }, one is EmdCell || head ? const [] : _walk(at));
    }

    final table = nodeOf(
      e,
      'Table',
      {'label': w.label},
      [
        {
          'c': 'TableHead',
          'k': [for (var i = 0; i < heads; i++) cell(i, head: true)],
        },
        // a page as it opens: in the order it has the lines, the first ones of a long table
        for (final (n, r) in w.rows.take(lines).indexed)
          {
            'c': 'Line',
            'p': {
              if (dyn.isOpen != null && dyn.isOpen(r) == true) 'on': true,
              if (dyn.onOpen != null) 'tap': _press(() => dyn.onOpen(r)),
            },
            'k': [for (var i = 0; i < heads; i++) cell((n + 1) * heads + i)],
          },
      ],
    );
    if (lines == w.rows.length) return table;
    Element? pager;
    void find(Element at) => at.widget is EmdPager ? pager = at : at.debugVisitOnstageChildren(find);
    e.debugVisitOnstageChildren(find);
    return {
      'c': 'all',
      'k': [table, ?(pager == null ? null : _part(pager!))],
    };
  }

  /// A cell that is not words: what stands in the place that the table gives to a column.
  bool _isCell(Element at) {
    var mine = false;
    if (at.widget.runtimeType == Align) return false;
    at.visitAncestorElements((up) {
      mine = up.widget is Align && up.widget.runtimeType == Align;
      return false;
    });
    return mine;
  }

  DesignNode _times(Element e, EmdTimes<Object?> w) {
    final dyn = w as dynamic, chosen = dyn.chosen;
    DesignNode time(({Object? value, String words, bool off}) t) => {
      'c': 'Time',
      'p': {'words': t.words, if (t.value == chosen) 'on': true, if (t.off) 'off': true},
    };
    if (dyn.partOf == null) return nodeOf(e, 'Times', {}, [for (final t in w.times) time(t)]);
    final by = <DayPart, List<DesignNode>>{};
    for (final t in w.times) {
      (by[dyn.partOf(t.value) as DayPart] ??= []).add(time(t));
    }
    return nodeOf(
      e,
      'Slab',
      {'choice': true},
      [
        for (final p in DayPart.values)
          if (by[p] != null)
            {
              'c': 'Times',
              'p': {'part': _obj(p.obj)},
              'k': by[p],
            },
      ],
    );
  }

  DesignNode _field(Element e, EmdField w) {
    var typed = w.controller?.text ?? w.start;
    void look(Element at) {
      if (at.widget case EditableText(:final controller)) typed = controller.text;
      at.debugVisitOnstageChildren(look);
    }

    look(e);
    return nodeOf(e, 'Field', {
      'name': w.name,
      'value': typed.isEmpty ? null : typed,
      'hint': w.hint,
      'help': w.help,
      'error': w.error,
      'lines': w.lines == 1 ? null : '${w.lines}',
      'readOnly': w.readOnly,
      'secret': w.secret,
      'nameHidden': w.nameHidden,
    });
  }

  DesignNode? _menu(Element e) {
    if ('${e.widget.runtimeType}' != '_MenuBox') return null;
    final items = (e.widget as dynamic).items as List<MenuItem>;
    return nodeOf(
      e,
      'Menu',
      {'top': _n(_place(e)![1])},
      [
        for (final m in items)
          {
            'c': 'MenuItem',
            'p': {'words': m.words, 'icon': _icon(m.icon), if (m.danger) 'danger': true, 'tap': _press(m.onPressed)},
          },
      ],
    );
  }

  // ------------------------------------------------------------------------------------------------ what stands between the parts
  DesignNode? _layout(Element e) {
    final w = e.widget;
    DesignNode? box(Map<String, Object?> style) {
      final inside = _below(e);
      // nothing in it, or nothing to say about one thing: then the box is not needed
      if (inside.isEmpty) return null;
      return {'c': 'div', 's': style, 'k': inside, 'r': _place(e)};
    }

    if (w is Text) {
      return {
        'c': 'p',
        'p': {'type': _type(w.style)},
        'x': w.data ?? w.textSpan?.toPlainText() ?? '',
        'r': _place(e),
      };
    }
    if (w is EmdNight) return {'c': 'night', 'k': _below(e)};
    if (w is SideBySide) {
      return box({
        'display': 'flex',
        'justifyContent': 'space-between',
        'alignItems': w.top ? 'flex-start' : 'center',
        'gap': '${_n(w.gap)}px',
      });
    }
    if (w is Flex) {
      final down = w.direction == Axis.vertical;
      return box({
        'display': 'flex',
        if (down) 'flexDirection': 'column',
        if (w.spacing > 0) 'gap': '${_n(w.spacing)}px',
        'alignItems': switch (w.crossAxisAlignment) {
          CrossAxisAlignment.stretch => 'stretch',
          CrossAxisAlignment.start => 'flex-start',
          CrossAxisAlignment.end => 'flex-end',
          CrossAxisAlignment.baseline => 'baseline',
          CrossAxisAlignment.center => 'center',
        },
        'justifyContent': ?switch (w.mainAxisAlignment) {
          MainAxisAlignment.center => 'center',
          MainAxisAlignment.end => 'flex-end',
          MainAxisAlignment.spaceBetween => 'space-between',
          MainAxisAlignment.spaceAround => 'space-around',
          MainAxisAlignment.spaceEvenly => 'space-evenly',
          MainAxisAlignment.start => null,
        },
      });
    }
    if (w is Flexible) return box({'flex': w.fit == FlexFit.tight ? '${w.flex} 1 0' : '0 1 auto', 'minWidth': '0'});
    if (w is Wrap) {
      return box({
        'display': 'flex',
        'flexWrap': 'wrap',
        if (w.spacing > 0 || w.runSpacing > 0) 'gap': '${_n(w.runSpacing)}px ${_n(w.spacing)}px',
        if (w.alignment == WrapAlignment.center) 'justifyContent': 'center',
        if (w.crossAxisAlignment == WrapCrossAlignment.center) 'alignItems': 'center',
      });
    }
    if (w is Padding) {
      final p = w.padding.resolve(TextDirection.ltr);
      return p == EdgeInsets.zero
          ? null
          : box({'padding': '${_n(p.top)}px ${_n(p.right)}px ${_n(p.bottom)}px ${_n(p.left)}px'});
    }
    if (w is Align) {
      final a = w.alignment.resolve(TextDirection.ltr);
      String at(double v) => v < 0 ? 'flex-start' : (v > 0 ? 'flex-end' : 'center');
      return box({'display': 'flex', 'justifyContent': at(a.x), 'alignItems': at(a.y)});
    }
    // things that lie at a place of their own, beside or over what fills the box: the readings beside the body on Home
    if (w is Stack && w.fit == StackFit.expand && w.children.any((c) => c is Positioned)) {
      return box({'position': 'relative', 'width': '100%', 'height': '100%'});
    }
    if (w is Positioned && e.findAncestorWidgetOfExactType<Stack>()?.fit == StackFit.expand) {
      return box({
        'position': 'absolute',
        for (final (side, at) in [
          ('left', w.left),
          ('right', w.right),
          ('top', w.top),
          ('bottom', w.bottom),
          ('width', w.width),
          ('height', w.height),
        ])
          if (at != null) side: '${_n(at)}px',
      });
    }
    if (w is FittedBox) {
      final outer = e.renderObject! as RenderFittedBox, inner = outer.child!.size;
      final zoom = math.min(outer.size.width / inner.width, outer.size.height / inner.height);
      return {
        'c': 'div',
        's': {'display': 'flex', 'justifyContent': 'center', 'alignItems': 'center', 'height': '100%'},
        'k': [
          {
            'c': 'div',
            's': {'zoom': zoom.toStringAsFixed(2), 'flex': 'none'},
            'k': _below(e),
          },
        ],
        'r': _place(e),
      };
    }
    if (w is SizedBox) {
      final inside = _below(e);
      final size = {
        // as wide as it is here: a box of 480 on a phone of 390 is narrower
        if (w.width != null && w.width!.isFinite) 'width': '${_n(math.min(w.width!, e.size?.width ?? w.width!))}px',
        if (w.height != null && w.height!.isFinite) 'height': '${_n(w.height!)}px',
      };
      if (inside.isEmpty && (w.width ?? 0) == 0 && (w.height ?? 0) == 0) return {'c': 'none'};
      if (size.isEmpty) return null;
      return {
        'c': 'div',
        's': {...size, 'flex': 'none'},
        if (inside.isNotEmpty) 'k': inside,
        'r': _place(e),
      };
    }
    if (w is ConstrainedBox) {
      final c = w.constraints;
      final size = {
        if (c.minHeight > 0 && c.minHeight.isFinite) 'minHeight': '${_n(c.minHeight)}px',
        if (c.maxWidth.isFinite) 'maxWidth': '${_n(c.maxWidth)}px',
      };
      return size.isEmpty ? null : box(size);
    }
    return null;
  }

  /// Which of the sizes a style is.
  static String _type(TextStyle? s) {
    for (final (name, style) in [
      ('hero', EmdType.hero),
      ('page', EmdType.page),
      ('title', EmdType.title),
      ('head', EmdType.head),
      ('tab', EmdType.tab),
      ('small', EmdType.small),
      ('code', EmdType.mono),
    ]) {
      if (s?.fontSize == style.fontSize && (name != 'code' || s?.letterSpacing == style.letterSpacing)) return name;
    }
    return 'text';
  }
}

extension on StatelessElement {
  /// The size of the words that this element draws.
  String findText() {
    var type = 'text';
    void look(Element at) {
      if (at.widget case Text(:final style)) {
        type = DesignReader._type(style);
      } else {
        at.debugVisitOnstageChildren(look);
      }
    }

    debugVisitOnstageChildren(look);
    return type;
  }
}

typedef Reached = (String from, Future<void> Function(Phone phone)? then);

/// Writes every screen as parts of the design system, for Claude Design: `flutter test test/design_test.dart --dart-define=OUT=/folder`,
/// also with `WIDTH=1280`, `SIDE=dark`, `ONLY=rx,home`, `LINKS=false` (faster, without where a press leads).
/// `design-system/canvas.mjs` makes the canvas out of these files.
/// [reached] is for a screen that stands empty when only its address is opened: where to start, and what is done there first.
void writeForDesign(
  String place,
  List<EmdScreen> screens,
  Widget Function(String first) app, {
  Map<String, Reached> reached = const {},
  DesignNode? Function(DesignReader reader, Element e)? more,
}) {
  const out = String.fromEnvironment('OUT'), width = int.fromEnvironment('WIDTH', defaultValue: 390);
  const links = bool.fromEnvironment('LINKS', defaultValue: true), dark = String.fromEnvironment('SIDE') == 'dark';
  const share = int.fromEnvironment('SHARE'), of = int.fromEnvironment('OF', defaultValue: 1);
  if (out.isEmpty) return;
  setUpAll(loadLetters);
  final mine = chosenScreens(screens).toList();
  if (mine.length == screens.length) {
    File('$out/$place/order.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode([for (final s in mine) s.name]));
  }
  for (final (n, screen) in mine.indexed) {
    if (n % of != share) continue;
    testWidgets('$place ${screen.name}', (tester) async {
      const size = width >= 900 ? Size(width * 1.0, 900) : Size(width * 1.0, 844);
      Future<Phone> open() async {
        await tester.pumpWidget(const SizedBox());
        final (from, then) = reached[screen.name] ?? (addressOf(screen), null);
        final phone = await openPhone(tester, app(from), size: size, dark: dark, signedIn: !screen.open);
        await then?.call(phone);
        await tester.pump(const Duration(seconds: 1));
        return phone;
      }

      final folder = '$out/$place/$width', first = DesignReader(more);
      var phone = await open();
      final own = _page(tester) ?? screen.name,
          nodes = first.read(tester),
          leads = <String, Object?>{},
          over = <String, Map<String, Object?>>{};
      if (first.unknown.isNotEmpty) debugPrint('$place ${screen.name}: ${first.unknown}');

      /// Presses one part after the other, and says what is seen then: a sheet or a page.
      Future<Element?> press(List<int> way) async {
        phone = await open();
        for (final (step, i) in way.indexed) {
          final now = DesignReader(more);
          final sheet = step == 0 ? null : _over(tester);
          sheet == null ? now.read(tester) : now._walk(sheet);
          if (i >= now.presses.length) return null;
          try {
            now.presses[i]();
            await phone.wait();
            await tester.pump(const Duration(milliseconds: 500));
          } on Object catch (_) {
            // a press that this test cannot answer, such as a call: it leads nowhere
          }
          tester.takeException();
        }
        return _over(tester);
      }

      for (var i = 0; links && i < first.presses.length; i++) {
        final sheet = await press([i]);
        if (sheet == null) {
          if (_page(tester) case final to? when to != own) leads['$i'] = {'page': to};
          continue;
        }
        final read = DesignReader(more), lies = read._walk(sheet), title = _name(lies);
        final id = title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim().replaceAll(' ', '-');
        leads['$i'] = {'over': id};
        if (over.containsKey(id)) continue;
        final on = <String, Object?>{};
        over[id] = {'title': title, 'nodes': lies, 'leads': on};
        for (var j = 0; j < read.presses.length && j < 12; j++) {
          final next = await press([i, j]);
          if (next == null && _page(tester) != null) on['$j'] = {'page': _page(tester)};
        }
      }
      File('$folder/${screen.name}.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          jsonEncode({
            'name': screen.name,
            'place': place,
            'tab': screen.tab,
            'wide': screen.wide,
            'width': width,
            'nodes': nodes,
            'leads': leads,
            'over': over,
          }),
        );
    });
  }
}

/// The page on top. Null when the press led out of the app, such as to the choice of a place of work.
String? _page(WidgetTester tester) =>
    tester.stateList<NavigatorState>(find.byType(Navigator)).lastOrNull?.widget.pages.lastOrNull?.name;

/// The sheet or the menu that lies over the page.
Element? _over(WidgetTester tester) {
  Element? found;
  void look(Element at) {
    if (at.widget is EmdSheet || '${at.widget.runtimeType}' == '_MenuBox') found = at;
    at.debugVisitOnstageChildren(look);
  }

  look(tester.binding.rootElement!);
  return found;
}

String _name(List<DesignNode> nodes) => switch (nodes.firstOrNull) {
  {'c': 'Sheet', 'p': {'title': final String title}} => title,
  _ => 'Menu',
};
