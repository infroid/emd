import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/older.dart';
import '../chat_controller.dart';

extension ChatWords on BuildContext {
  /// "10:05 AM" today, else "Sat 13 Jun, 10:05 AM". For the middle of a sentence.
  String byWhen(DateTime at) =>
      at.indiaDay == say.now.indiaDay ? say.time(at) : '${say.date(at.indiaDay, weekday: true)}, ${say.time(at)}';

  /// By when the doctor means to answer. An aim and no promise, and the words say so.
  String aimWords(DateTime by) => by.indiaDay.since(say.now.indiaDay) == 1
      ? words.doctorsReplyTomorrow(say.time(by))
      : words.doctorsReplyBy(byWhen(by).replaceAll(' ', '\u00a0'));

  /// "Photo, 2.4 MB".
  String fileWords(String mime, int bytes) =>
      '${mime == 'application/pdf' ? words.doctorsPdf : words.doctorsPhoto}, ${say.size(bytes)}';

  /// Until when the doctor can look at a record, or that it is over.
  String recordWords(DateTime until) =>
      until.isAfter(say.now) ? words.doctorsRecordOpen(byWhen(until)) : words.doctorsRecordOver;

  /// Why a message of this kind was refused, and what fits.
  String refusalWords(String code, [String? mime]) => switch (code) {
    'file_too_big' => words.doctorsTooBig(say.size(mime == 'application/pdf' ? pdfLimit : photoLimit)),
    'too_many_pages' => words.doctorsTooLong(pageLimit),
    'file_type_not_accepted' => words.doctorsWrongType,
    'doctor_not_verified' => words.doctorNotVerified,
    _ => words.doctorsNotSent,
  };
}

/// What was sent on a line of its own, then the time and how far it got.
String _note(List<String> facts, String time, String? state) => [
  ...facts,
  [time, ?state].join(', '),
].join('\n');

/// "Replies Mon to Sat, 9:00 AM to 6:00 PM."
class AnswerHours extends StatelessWidget {
  const AnswerHours(this.hours, {super.key});
  final ChatHours hours;

  static int _minutes(String hhmm) => int.parse(hhmm.substring(0, 2)) * 60 + int.parse(hhmm.substring(3));

  @override
  Widget build(BuildContext context) => EmdWhen(
    context.words.doctorsAnswers(
      _days(context.words),
      context.say.clock(_minutes(hours.from)),
      context.say.clock(_minutes(hours.to)),
    ),
  );

  /// "Mon to Sat" for days in a row, else "Mon, Wed, Fri".
  String _days(AppWords w) {
    final days = [...hours.days]..sort((a, b) => a.index.compareTo(b.index)), names = days.map((d) => d.name);
    if (days.length == ChatDay.values.length) return w.doctorsEveryDay;
    final inRow = days.length > 2 && days.last.index - days.first.index == days.length - 1;
    return inRow
        ? w.doctorsDaysTo(w.doctorsWeekday(names.first), w.doctorsWeekday(names.last))
        : names.map(w.doctorsWeekday).join(', ');
  }
}

/// What was said, day by day, the newest at the end.
class History extends StatelessWidget {
  const History(this.newestFirst, {super.key, required this.doctor, required this.onOlder});
  final List<DoctorMessage> newestFirst;
  final String doctor;

  /// Null: this is all.
  final Future<void> Function()? onOlder;

  @override
  Widget build(BuildContext context) {
    if (newestFirst.isEmpty) return EmdEmpty(context.words.doctorsNoMessages, obj: Obj.chat);
    Day? day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onOlder != null) Older(onOlder!),
        for (final m in newestFirst.reversed) ...[
          if (m.sentAt.indiaDay != day) ...[EmdWhen(context.say.onDay(day = m.sentAt.indiaDay)), const Gap()],
          _bubble(context, m),
          const Gap(),
        ],
      ],
    );
  }

  Widget _bubble(BuildContext context, DoctorMessage m) {
    final w = context.words, mine = m.from == DoctorMessageSender.person, file = m.file, record = m.record;
    return EmdBubble(
      [?m.text, ?file?.name, ?record?.title].join('\n'),
      mine: mine,
      icon: file == null && record == null ? null : EmdIcons.paperclip,
      say: mine ? w.doctorsYou : doctor,
      note: _note(
        [
          if (file != null) context.fileWords(file.mime, file.bytes),
          if (record != null) context.recordWords(record.until),
        ],
        context.say.time(m.sentAt),
        mine ? (m.readAt == null ? w.doctorsSent : w.doctorsRead) : null,
      ),
    );
  }
}

/// What the person wrote and the server does not list yet. One that did not get through stays, with a way to send it again.
class Waiting extends StatelessWidget {
  const Waiting(this.messages, {super.key, required this.last, required this.onAgain, required this.onRemove});
  final List<OutMessage> messages;

  /// The day of the last message above.
  final Day? last;
  final ValueChanged<OutMessage> onAgain, onRemove;

  @override
  Widget build(BuildContext context) {
    var day = last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in messages) ...[
          if (m.at.indiaDay != day) ...[EmdWhen(context.say.onDay(day = m.at.indiaDay)), const Gap()],
          _bubble(context, m),
          if (m.problem != null) _problem(context, m) else const Gap(),
        ],
      ],
    );
  }

  Widget _bubble(BuildContext context, OutMessage m) {
    final w = context.words, file = m.file, record = m.record;
    return EmdBubble(
      m.text ?? file?.name ?? record!.title,
      mine: true,
      icon: m.text == null ? EmdIcons.paperclip : null,
      say: w.doctorsYou,
      note: _note(
        [
          if (file != null) context.fileWords(file.mime, file.bytes.length),
          if (record != null) context.recordWords(record.until),
        ],
        context.say.time(m.at),
        m.problem == null ? (m.sentAs == null ? w.doctorsSending : w.doctorsSent) : null,
      ),
    );
  }

  /// No answer is not the same as not sent. A refused one can only be taken away.
  Widget _problem(BuildContext context, OutMessage m) {
    final w = context.words, problem = m.problem;
    return EmdStateLine(
      switch (problem) {
        TooSlow() => w.doctorsNotConfirmed,
        Refused(:final code) => context.refusalWords(code, m.file?.mime),
        _ => w.doctorsNotSent,
      },
      icon: problem is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
      tone: Tone.warn,
      action: problem is Refused ? w.doctorsRemove : w.tryAgain,
      onAction: () => problem is Refused ? onRemove(m) : onAgain(m),
    );
  }
}
