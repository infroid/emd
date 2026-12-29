import 'package:emd_core/emd_core.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'frame_words.dart';

/// Small questions in a sheet. Null: the person closed it without an answer.
extension Ask on BuildContext {
  /// One of a list. [say] writes an option, [sub] a second line under it, [obj] is its picture.
  Future<T?> askOne<T extends Object>(
    String title,
    List<T> options, {
    required String Function(T option) say,
    String? Function(T option)? sub,
    Obj Function(T option)? obj,
    T? chosen,
  }) => sheet<T>(
    (context) => EmdSheet(
      title: title,
      children: [
        EmdSlab(
          label: title,
          choice: true,
          children: [
            for (final o in options)
              EmdRow(
                say(o),
                sub: sub?.call(o),
                obj: obj?.call(o),
                picked: o == chosen,
                onPressed: () => context.closeSheet(o),
              ),
          ],
        ),
      ],
    ),
  );

  /// A time of day, as minutes since midnight.
  Future<int?> askTime(String title, {required int start, int step = 5}) =>
      sheet<int>((_) => _TimeSheet(title, start: start, step: step));

  /// A day between [first] and [last]. [sub] says which days those are, where the person can not know it.
  Future<Day?> askDay(String title, {String? sub, required Day start, required Day first, required Day last}) =>
      sheet<Day>((_) => _DaySheet(title, sub: sub, start: start, first: first, last: last));

  /// Before something that can not be taken back. [signs] show what happens, [action] names it on a red button. True: go on.
  Future<bool> sure(
    String title, {
    String? sub,
    List<SignItem> signs = const [],
    required String action,
    String? stay,
  }) async =>
      await sheet<bool>(
        (context) => EmdSheet(
          title: title,
          sub: sub,
          foot: [
            EmdButton.danger(action, onPressed: () => context.closeSheet(true)),
            EmdButton.quiet(stay ?? FrameWords.of(context).cancel, onPressed: context.closeSheet<bool>),
          ],
          children: [if (signs.isNotEmpty) EmdSigns(signs)],
        ),
      ) ??
      false;
}

class _TimeSheet extends StatefulWidget {
  const _TimeSheet(this.title, {required this.start, required this.step});
  final String title;
  final int start, step;

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late int _hour = widget.start ~/ 60 % 24 % 12, _step = widget.start % 60 ~/ widget.step, _half = widget.start ~/ 720;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context);
    return EmdSheet(
      title: widget.title,
      foot: [
        EmdButton(words.set, onPressed: () => context.closeSheet((_half * 12 + _hour) * 60 + _step * widget.step)),
      ],
      children: [
        EmdWheels([
          Wheel(
            label: words.hour,
            items: ['12', for (var h = 1; h < 12; h++) '$h'],
            at: _hour,
            onChanged: (i) => setState(() => _hour = i),
          ),
          Wheel(
            label: words.minute,
            items: [for (var m = 0; m < 60; m += widget.step) '$m'.padLeft(2, '0')],
            at: _step,
            onChanged: (i) => setState(() => _step = i),
          ),
          Wheel(
            label: words.halfOfDay,
            items: const ['AM', 'PM'],
            at: _half,
            onChanged: (i) => setState(() => _half = i),
          ),
        ]),
      ],
    );
  }
}

class _DaySheet extends StatefulWidget {
  const _DaySheet(this.title, {this.sub, required this.start, required this.first, required this.last});
  final String title;
  final String? sub;
  final Day start, first, last;

  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  late int _year = widget.start.year, _month = widget.start.month, _day = widget.start.day;

  int get _days => DateTime.utc(_year, _month + 1, 0).day;
  Day get _chosen => Day(_year, _month, _day > _days ? _days : _day);
  bool get _fits => _chosen.since(widget.first) >= 0 && _chosen.since(widget.last) <= 0;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context), first = widget.first.year;
    return EmdSheet(
      title: widget.title,
      sub: widget.sub,
      foot: [EmdButton(words.set, onPressed: _fits ? () => context.closeSheet(_chosen) : null)],
      children: [
        EmdWheels([
          Wheel(
            label: words.day,
            items: [for (var d = 1; d <= _days; d++) '$d'],
            at: _chosen.day - 1,
            onChanged: (i) => setState(() => _day = i + 1),
          ),
          Wheel(
            label: words.month,
            items: [for (var m = 1; m <= 12; m++) context.say.month(m)],
            at: _month - 1,
            onChanged: (i) => setState(() => _month = i + 1),
          ),
          Wheel(
            label: words.year,
            items: [for (var y = first; y <= widget.last.year; y++) '$y'],
            at: _year - first,
            onChanged: (i) => setState(() => _year = first + i),
          ),
        ]),
      ],
    );
  }
}
