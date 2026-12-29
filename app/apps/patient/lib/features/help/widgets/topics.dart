import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';

/// The topics as a list: what it is about, and how many answers wait behind it. One that the server added later has a sign of its own.
class TopicRows extends StatelessWidget {
  const TopicRows(this.topics, {super.key});
  final List<HelpTopic> topics;

  static const _known = {
    'medicines': Obj.pillbottle,
    'records': Obj.records,
    'visits': Obj.stethoscope,
    'account': Obj.shield,
    'sos': Obj.sos,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    if (topics.isEmpty) return EmdEmpty(w.helpNone, obj: Obj.info, words: w.helpNoneWhy);
    return EmdSlab(
      children: [
        for (final t in topics)
          EmdRow(
            _known.containsKey(t.id) ? w.helpTopicName(t.id) : t.title,
            obj: _known[t.id] ?? Obj.info,
            sub: w.helpAnswers(t.questions.length),
            onPressed: () => context.sheet<void>((_) => _TopicSheet(t)),
          ),
      ],
    );
  }
}

/// The answers of one topic. Who does not find theirs goes on to the chat, or for ABHA to the helpline of ABDM.
class _TopicSheet extends ConsumerWidget {
  const _TopicSheet(this.topic);
  final HelpTopic topic;

  /// The free helpline of the Ayushman Bharat Digital Mission. For a lawyer to confirm before each release.
  static const _abdm = '14477';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, phone = ref.read(phoneToolsProvider);
    return EmdSheet(
      title: TopicRows._known.containsKey(topic.id) ? w.helpTopicName(topic.id) : topic.title,
      foot: [
        // nobody watches the chat for emergencies
        if (topic.emergency)
          EmdButton.danger(w.helpCall112, icon: EmdIcons.telephone, onPressed: () => phone.call(EmergencyLine.number))
        else
          EmdButton.secondary(w.helpChat, onPressed: () => _chat(context)),
        EmdButton.quiet(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        if (topic.emergency) ...[EmdNote(w.helpEmergency, tone: Tone.warn), const Gap.s()],
        for (final q in topic.questions) Answer(q),
        if (topic.id == 'records') ...[
          const Gap(),
          EmdSlab(
            children: [
              EmdRow(
                w.helpAbdm,
                obj: Obj.headset,
                sub: w.helpAbdmFree,
                say: w.helpSayAbdm,
                onPressed: () => phone.call(_abdm),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _chat(BuildContext context) {
    // the chat lies on the page, not on the sheet
    final go = Navigator.of(context, rootNavigator: true).context;
    context.closeSheet<void>();
    // the other topics hold more than one thing, so the chat asks which one it is
    go.open('supportChat', {if (topic.id == 'records') 'topic': SupportTopic.records.name});
  }
}

/// A question that opens to its answer.
class Answer extends StatelessWidget {
  const Answer(this.question, {super.key});
  final HelpQuestion question;

  @override
  Widget build(BuildContext context) => EmdMore(question.question, children: [Words(question.answer)]);
}
