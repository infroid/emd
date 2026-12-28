import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../review_controller.dart';
import 'check_sheet.dart';

typedef OnCheck = void Function(RecordDraftField field);

/// The fields the reader was not sure of: a value of the lab large, everything else in a line.
class OpenFields extends StatelessWidget {
  const OpenFields(this.draft, this.review, {super.key, required this.onCheck});
  final RecordDraft draft;
  final Review review;
  final OnCheck onCheck;

  @override
  Widget build(BuildContext context) {
    final open = draft.fields.where(review.isOpen),
        values = open.where(_isValue),
        lines = open.where((f) => !_isValue(f));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (values.firstOrNull case final first?) ..._dial(context, first),
        if (values.length > 1) ...[
          EmdRings([
            for (final f in values.skip(1))
              RingItem(
                f.name ?? '',
                number: f.value ?? '?',
                unit: f.value == null ? null : f.unit,
                fill: const RingShare(1),
                tone: RingPart.watch,
                sub: _or(context, f) ?? context.words.recordsNotChecked,
                say: _said(context, review, f),
                onPressed: () => onCheck(f),
              ),
          ]),
          const Gap(),
        ],
        if (lines.isNotEmpty)
          EmdSlab(
            children: [
              for (final f in lines)
                EmdRow(
                  fieldName(context, f),
                  lead: EmdAvatar('', pic: _objOf(f)),
                  sub: f.value == null ? context.words.recordsNotRead : f.value!,
                  subTone: Tone.warn,
                  say: _said(context, review, f),
                  onPressed: () => onCheck(f),
                ),
            ],
          ),
      ],
    );
  }

  List<Widget> _dial(BuildContext context, RecordDraftField f) => [
    EmdDial.parts(
      const [RingPart.watch],
      size: 200,
      label: _said(context, review, f),
      onPressed: () => onCheck(f),
      children: [DiscSmall(f.name ?? ''), DiscNumber(f.value ?? '?'), if (f.unit != null) DiscSmall(f.unit!)],
    ),
    const Gap.s(),
    if (_or(context, f) case final or?) Words(or, center: true, tone: Tone.warn, strong: true),
    const Gap(),
  ];

  /// "64 or 84?"
  static String? _or(BuildContext context, RecordDraftField f) =>
      f.couldBe?.length == 2 ? context.words.recordsOr(f.couldBe!.first, f.couldBe!.last) : null;
}

/// What was read clearly, or was checked: the values as small dials, the rest as lines.
class ReadFields extends StatelessWidget {
  const ReadFields(this.draft, this.review, {super.key, required this.onCheck});
  final RecordDraft draft;
  final Review review;
  final OnCheck onCheck;

  @override
  Widget build(BuildContext context) {
    final rest = draft.fields.where((f) => !review.isOpen(f)), values = rest.where(_isValue);
    final lines = rest.where((f) => !_isValue(f));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (values.isNotEmpty) ...[
          EmdRings(columns: values.length == 4 ? 2 : 3, [for (final f in values) _ring(context, f)]),
          const Gap.slab(),
        ],
        if (lines.isNotEmpty) EmdSlab(children: [for (final f in lines) _line(context, f)]),
      ],
    );
  }

  RingItem _ring(BuildContext context, RecordDraftField f) {
    final value = review.valueOf(f);
    return RingItem(
      f.name ?? '',
      number: value ?? context.words.recordsBlank,
      unit: value == null ? null : f.unit,
      sub: review.checked.containsKey(f.id) ? context.words.recordsCheckedByYou : null,
      say: _said(context, review, f),
      onPressed: () => onCheck(f),
    );
  }

  Widget _line(BuildContext context, RecordDraftField f) {
    final w = context.words, value = review.valueOf(f), wrong = review.wrong[f.id];
    return EmdRow(
      value == null ? w.recordsBlank : _written(context, f, value),
      lead: EmdAvatar('', pic: f.kind == RecordDraftFieldKind.patient && value != null ? _face(value) : _objOf(f)),
      sub: switch (wrong) {
        null => [fieldName(context, f), if (review.checked.containsKey(f.id)) w.recordsCheckedByYou].join(', '),
        'date_in_future' => w.recordsAhead,
        _ => w.recordsNotADay,
      },
      subTone: wrong == null ? Tone.muted : Tone.bad,
      say: _said(context, review, f),
      onPressed: () => onCheck(f),
    );
  }

  static Obj _face(String name) => pictureOf(name) ?? Obj.user;
}

bool _isValue(RecordDraftField f) => f.kind == RecordDraftFieldKind.labValue;

String _written(BuildContext context, RecordDraftField f, String value) {
  final day = f.kind == RecordDraftFieldKind.date ? dayOrNull(value) : null;
  return day == null ? value : context.say.date(day, weekday: true, year: true);
}

Obj _objOf(RecordDraftField f) => switch (f.kind) {
  RecordDraftFieldKind.title => Obj.report,
  RecordDraftFieldKind.issuer || RecordDraftFieldKind.labValue => Obj.lab,
  RecordDraftFieldKind.date => Obj.calendar,
  RecordDraftFieldKind.patient => Obj.user,
  RecordDraftFieldKind.note => Obj.stethoscope,
};

/// The name, the value and how sure it is, for a screen reader.
String _said(BuildContext context, Review review, RecordDraftField f) {
  final w = context.words, value = review.valueOf(f), open = review.isOpen(f);
  final what = [
    fieldName(context, f),
    if (value == null) open ? w.recordsNotRead : w.recordsBlank else [_written(context, f, value), ?f.unit].join(' '),
  ].join(', ');
  if (open) return w.recordsSayPlease(what);
  return [what, review.checked.containsKey(f.id) ? w.recordsCheckedByYou : w.recordsReadClearly].join('. ');
}
