import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';
import '../visit_texts.dart';

/// A chat has no time. Instead: how long an answer takes, and that it is not for an emergency.
class ChatPart extends StatelessWidget {
  const ChatPart(this.hours, {super.key});

  /// Null when the doctor did not say when they answer.
  final ChatHours? hours;

  @override
  Widget build(BuildContext context) {
    final w = context.words, hours = this.hours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap.group(),
        EmdSigns([
          SignItem(w.visitsWritten, obj: Obj.chat),
          if (hours != null) SignItem(w.visitsReplyAim(hours.replyWithinHours), obj: Obj.clock),
          if (hours != null) SignItem(_days(context, hours), obj: Obj.calendar),
        ]),
        const Gap.group(),
        // for a clinician to confirm: the words that keep an emergency out of the chat
        Center(child: EmdStatus(w.visitsNotUrgent, tone: Tone.warn)),
        const EmergencyLine(),
      ],
    );
  }

  /// "Mon to Sat", or the days one by one when some lie between.
  String _days(BuildContext context, ChatHours hours) {
    final days = [for (final d in hours.days) ChatDay.values.indexOf(d)]..sort(), first = days.first, last = days.last;
    String name(int i) => context.weekdayOf(_monday.add(i), short: true);
    return last - first == days.length - 1 && days.length > 2
        ? context.words.visitsDaysTo(name(first), name(last))
        : days.map(name).join(', ');
  }

  static final _monday = Day(2024, 1, 1);
}
