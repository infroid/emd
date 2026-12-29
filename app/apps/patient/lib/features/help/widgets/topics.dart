import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';

/// The topics as things to look at. One that the server added later has a sign of its own and its full name.
class TopicKeys extends StatelessWidget {
  const TopicKeys(this.topics, {super.key});
  final List<HelpTopic> topics;

  static const _known = {
    'sos': Obj.ambulance,
    'records': Obj.records,
    'visits': Obj.stethoscope,
    'account': Obj.shield,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    if (topics.isEmpty) return EmdEmpty(w.helpNone, obj: Obj.info, words: w.helpNoneWhy);
    return EmdKeys.big([
      for (final t in topics)
        KeyItem(
          _known.containsKey(t.id) ? w.helpTopicName(t.id) : t.title,
          obj: _known[t.id] ?? Obj.info,
          say: t.title,
          onPressed: () => context.sheet<void>((_) => _TopicSheet(t)),
        ),
    ], columns: 2);
  }
}

class _TopicSheet extends ConsumerWidget {
  const _TopicSheet(this.topic);
  final HelpTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: topic.title,
      foot: [
        if (topic.emergency)
          EmdButton.danger(
            w.helpCall112,
            icon: EmdIcons.telephone,
            onPressed: () => ref.read(phoneToolsProvider).call(EmergencyLine.number),
          ),
        EmdButton.secondary(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        if (topic.emergency) ...[EmdNote(w.helpEmergency, tone: Tone.warn), const Gap.s()],
        for (final q in topic.questions) Answer(q),
      ],
    );
  }
}

/// A question that opens to its answer.
class Answer extends StatelessWidget {
  const Answer(this.question, {super.key});
  final HelpQuestion question;

  @override
  Widget build(BuildContext context) => EmdMore(question.question, children: [Words(question.answer)]);
}
