import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// How a stay ends.
enum LeaveKind { home, refer, against, died }

/// How a line of the paper is filled in: words of the doctor, a day, a time, or one of a few answers.
enum LineWay { words, day, time, days, weeks, yesNo, signer, travel }

typedef LeaveLine = ({String key, Obj obj, LineWay way});

const hipLines = <LeaveLine>[
  (key: 'stitches', obj: Obj.calendar, way: LineWay.days),
  (key: 'frame', obj: Obj.shoe, way: LineWay.weeks),
];

/// What a doctor has to write before each paper is signed. Samples: a hospital sets its own.
List<LeaveLine> linesFor(LeaveKind kind) => switch (kind) {
  LeaveKind.home => const [
    (key: 'found', obj: Obj.stethoscope, way: LineWay.words),
    (key: 'advice', obj: Obj.info, way: LineWay.words),
    (key: 'again', obj: Obj.calendar, way: LineWay.day),
  ],
  LeaveKind.refer => const [
    (key: 'where', obj: Obj.hospital, way: LineWay.words),
    (key: 'whyThere', obj: Obj.stethoscope, way: LineWay.words),
    (key: 'travel', obj: Obj.ambulance, way: LineWay.travel),
  ],
  LeaveKind.against => const [
    (key: 'risk', obj: Obj.info, way: LineWay.words),
    (key: 'signer', obj: Obj.sign, way: LineWay.signer),
    (key: 'again', obj: Obj.calendar, way: LineWay.day),
  ],
  LeaveKind.died => const [
    (key: 'hour', obj: Obj.clock, way: LineWay.time),
    (key: 'cause', obj: Obj.report, way: LineWay.words),
    (key: 'family', obj: Obj.people, way: LineWay.words),
    (key: 'police', obj: Obj.shield, way: LineWay.yesNo),
  ],
};

/// Asks for one line in the way that fits it, and answers with the words for the paper.
Future<String?> askLeaveLine(BuildContext context, LeaveLine line, String? before) async {
  final w = context.words, title = w.patientsLeaveLine(line.key), today = context.say.now.indiaDay;
  switch (line.way) {
    case LineWay.words:
      return context.sheet<String>((_) => _WordsSheet(title, before ?? '', hint: w.patientsLeaveHint(line.key)));
    case LineWay.day:
      final day = await context.askDay(title, start: today.add(7), first: today, last: today.add(180));
      return day == null || !context.mounted ? null : context.say.date(day);
    case LineWay.time:
      final now = context.say.now, at = await context.askTime(title, start: now.hour * 60 + now.minute, step: 1);
      return at == null || !context.mounted ? null : context.say.clock(at);
    case LineWay.days:
      return context.askOne(title, const ['18 Jun', '20 Jun', '22 Jun'], say: (d) => d, chosen: before);
    case LineWay.weeks:
      final weeks = await context.askOne(
        title,
        const [4, 6],
        say: w.patientsWeeks,
        sub: (n) => n == 4 ? w.patientsFromOrder : w.patientsFromNote,
      );
      return weeks == null ? null : w.patientsWeeks(weeks);
    case LineWay.yesNo || LineWay.signer || LineWay.travel:
      return context.askOne(
        title,
        [
          for (final o in switch (line.way) {
            LineWay.signer => const ['patient', 'family', 'refused'],
            LineWay.travel => const ['ambulance', 'own'],
            _ => const ['yes', 'no'],
          })
            w.patientsLeaveAnswer(o),
        ],
        say: (o) => o,
        chosen: before,
      );
  }
}

class _WordsSheet extends StatefulWidget {
  const _WordsSheet(this.title, this.start, {required this.hint});
  final String title, start, hint;

  @override
  State<_WordsSheet> createState() => _WordsSheetState();
}

class _WordsSheetState extends State<_WordsSheet> {
  late String _text = widget.start;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: widget.title,
    foot: [
      EmdButton(context.words.save, onPressed: _text.trim().isEmpty ? null : () => context.closeSheet(_text.trim())),
    ],
    children: [
      EmdField(
        widget.title,
        nameHidden: true,
        start: widget.start,
        hint: widget.hint,
        lines: 3,
        capitals: TextCapitalization.sentences,
        onChanged: (t) => setState(() => _text = t),
      ),
    ],
  );
}
