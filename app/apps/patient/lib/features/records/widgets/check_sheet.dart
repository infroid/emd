import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// One value of a paper beside what was read. It answers with the value as it is on the paper, empty when it stays blank.
class CheckSheet extends ConsumerStatefulWidget {
  const CheckSheet(this.field, {super.key, required this.value, required this.original});
  final RecordDraftField field;

  /// As it would be saved now.
  final String? value;

  /// The address of the scan.
  final String? original;

  @override
  ConsumerState<CheckSheet> createState() => _CheckSheetState();
}

class _CheckSheetState extends ConsumerState<CheckSheet> {
  late final _text = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(String value) => setState(() => _text.text = value);
  void _done() => context.closeSheet(_text.text.trim());

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = widget.field, now = _text.text.trim(), could = f.couldBe ?? const [];
    return EmdSheet(
      title: fieldName(context, f),
      sub: '${w.recordsPage('${f.page}')}. ${_why(context)}',
      foot: [
        EmdButton(
          now.isEmpty
              ? w.recordsLeaveBlank
              : now == f.value
              ? w.recordsCorrect
              : w.recordsCorrection,
          onPressed: _done,
        ),
        if (widget.original case final address?)
          EmdButton.quiet(
            w.recordsSeeOriginal,
            onPressed: () => ref.read(phoneToolsProvider).openPage(Uri.parse(address)),
          ),
      ],
      children: [
        if (could.length > 1) ...[
          EmdSeg(label: w.recordsWhichOne, options: [for (final v in could) (v, v)], chosen: now, onChanged: _set),
          const Gap(),
        ],
        if (f.kind == RecordDraftFieldKind.date) ..._day(context, now) else _field(context),
      ],
    );
  }

  /// Why the person is asked, or what was read.
  String _why(BuildContext context) {
    final w = context.words, f = widget.field, could = f.couldBe ?? const [], read = f.value;
    if (f.unsure case final why?) {
      return [w.recordsWhy(why.name), if (could.length == 2) w.recordsCouldBe(could.first, could.last)].join(' ');
    }
    if (read == null) return w.recordsWhy(UnsureReason.other.name);
    final day = f.kind == RecordDraftFieldKind.date ? dayOrNull(read) : null;
    return w.recordsWeRead(day == null ? [read, ?f.unit].join(' ') : context.say.date(day, year: true));
  }

  Widget _field(BuildContext context) => EmdField(
    widget.field.unit == null ? context.words.recordsValue : context.words.recordsValueIn(widget.field.unit!),
    controller: _text,
    help: context.words.recordsAsOnPaper,
    onChanged: (_) => setState(() {}),
    onDone: (_) => _done(),
  );

  List<Widget> _day(BuildContext context, String now) {
    final w = context.words, day = dayOrNull(now), today = ref.watch(nowProvider).indiaDay;
    return [
      EmdPicker(
        fieldName(context, widget.field),
        value: day == null ? null : context.say.date(day, year: true),
        hint: w.recordsBlank,
        icon: EmdIcons.calendar,
        onPressed: () async {
          final start = day == null || day > today ? today : day, first = Day(today.year - 120);
          final chosen = await context.askDay(
            fieldName(context, widget.field),
            start: start,
            first: first,
            last: today,
          );
          if (chosen != null && mounted) _set(chosen.iso);
        },
      ),
      if (now.isNotEmpty) EmdButton.quiet(w.recordsLeaveBlank, small: true, onPressed: () => _set('')),
    ];
  }
}

/// "HDL Cholesterol", "Date". The language files do not take the word `date` as a choice.
String fieldName(BuildContext context, RecordDraftField f) =>
    f.name ?? context.words.recordsFieldKind(f.kind == RecordDraftFieldKind.date ? 'day' : f.kind.name);

/// Null for words that are no day, such as a date that was misread.
Day? dayOrNull(String words) {
  if (!RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(words)) return null;
  final day = Day.parse(words);
  return day.iso == words ? day : null;
}
