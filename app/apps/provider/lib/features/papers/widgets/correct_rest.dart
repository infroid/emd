import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/signed_rx.dart';

/// What stands on a prescription beside the medicines.
enum RestPart {
  diagnosis(Obj.stethoscope),
  tests(Obj.lab),
  advice(Obj.chat),
  next(Obj.calendar);

  const RestPart(this.obj);
  final Obj obj;

  String name(AppWords w) => switch (this) {
    diagnosis => w.papersDiagnosis,
    tests => w.papersTests,
    advice => w.papersAdvice,
    next => w.papersNext,
  };
}

/// Everything beside the medicines as it can be typed: one diagnosis and one test on each line, the next visit in days from today.
Map<RestPart, String> restOf(AppWords w, RxVersion v, Day today) => {
  RestPart.diagnosis: [for (final d in v.diagnoses) d.suspected ? w.papersSuspected(d.name) : d.name].join('\n'),
  RestPart.tests: v.tests.join('\n'),
  RestPart.advice: v.advice ?? '',
  RestPart.next: '${v.nextVisit?.since(today) ?? ''}',
};

List<String> _lines(String text) => [
  for (final l in text.split('\n'))
    if (l.trim().isNotEmpty) l.trim(),
];

/// The next version, with [rest] as it was typed. [inSpite]: what was given although the check said something, and why.
RxVersion versionOf(
  AppWords w,
  RxVersion was,
  Map<RestPart, String> rest, {
  required DateTime at,
  required String why,
  required List<PrescribedMedicine> medicines,
  required Map<String, String> inSpite,
}) {
  final suspected = w.papersSuspected('');
  return RxVersion(
    was.number + 1,
    at,
    medicines: medicines,
    inSpite: inSpite,
    diagnoses: [
      for (final l in _lines(rest[RestPart.diagnosis]!))
        l.endsWith(suspected)
            ? VisitDiagnosis(name: l.substring(0, l.length - suspected.length), suspected: true)
            : VisitDiagnosis(name: l, suspected: false),
    ],
    tests: _lines(rest[RestPart.tests]!),
    testsInMonths: was.testsInMonths,
    advice: rest[RestPart.advice]!.isEmpty ? null : rest[RestPart.advice],
    nextVisitInDays: int.tryParse(rest[RestPart.next]!),
    why: why,
  );
}

class CorrectRest extends StatelessWidget {
  const CorrectRest(this.was, this.now, {super.key, required this.onChanged});
  final Map<RestPart, String> was, now;
  final void Function(RestPart part, String text) onChanged;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final part in RestPart.values)
        EmdRow(
          part.name(context.words),
          obj: part.obj,
          sub: restShown(context, part, now[part]!),
          subTone: was[part] == now[part] ? Tone.muted : Tone.warn,
          onPressed: () async {
            final text = await context.sheet<String>((_) => _RestSheet(part, now[part]!));
            if (text != null) onChanged(part, text);
          },
        ),
    ],
  );
}

/// The text of one part in one line, the next visit as its day.
String? restShown(BuildContext context, RestPart part, String text) => text.isEmpty
    ? null
    : part == RestPart.next
    ? context.say.date(context.say.now.indiaDay.add(int.parse(text)), weekday: true)
    : _lines(text).join(', ');

class _RestSheet extends StatefulWidget {
  const _RestSheet(this.part, this.start);
  final RestPart part;
  final String start;

  @override
  State<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends State<_RestSheet> {
  late String _text = widget.start;

  @override
  Widget build(BuildContext context) {
    final w = context.words, days = widget.part == RestPart.next, name = widget.part.name(w);
    return EmdSheet(
      title: name,
      foot: [EmdButton(w.save, onPressed: () => context.closeSheet(_text.trim()))],
      children: [
        EmdField(
          switch (widget.part) {
            RestPart.next => w.papersInDays,
            RestPart.advice => name,
            _ => w.papersOneEach,
          },
          start: widget.start,
          lines: days ? 1 : 4,
          capitals: TextCapitalization.sentences,
          keyboard: days ? TextInputType.number : null,
          formatters: days ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)] : null,
          onChanged: (t) => _text = t,
        ),
      ],
    );
  }
}
