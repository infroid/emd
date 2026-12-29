import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';

/// The complaints of the person and how far they are. Nothing where there is none.
class Complaints extends ConsumerWidget {
  const Complaints({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return AsyncView(
      ref.watch(complaintsProvider),
      onRetry: () => ref.invalidate(complaintsProvider),
      part: true,
      rows: 1,
      builder: (context, all) => all.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmdSection(w.privacyComplaints),
                EmdSlab(
                  children: [
                    for (final c in all)
                      EmdRow(
                        w.privacyComplainTopic(c.topic.name),
                        obj: complaintObj(c.topic),
                        sub: _state(context, c),
                        onPressed: () => context.sheet<void>((_) => _ComplaintSheet(c)),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

String _state(BuildContext context, Complaint c) =>
    context.words.privacyComplaintState(c.state.name, context.say.day(c.answerBy.at(0)));

Obj complaintObj(ComplaintTopic topic) => switch (topic) {
  ComplaintTopic.dataUse => Obj.shield,
  ComplaintTopic.abha => Obj.abha,
  ComplaintTopic.doctor => Obj.stethoscope,
  ComplaintTopic.pharmacy => Obj.shop,
  ComplaintTopic.insuranceClaim => Obj.insurance,
  ComplaintTopic.payment => Obj.cash,
  ComplaintTopic.other => Obj.letter,
};

class _ComplaintSheet extends StatelessWidget {
  const _ComplaintSheet(this.complaint);
  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = complaint, file = c.file, answer = c.answer;
    return EmdSheet(
      title: w.privacyComplainTopic(c.topic.name),
      sub: w.privacyComplaintSent(c.reference, context.say.day(c.sentAt)),
      foot: [EmdButton.quiet(w.close, onPressed: context.closeSheet<void>)],
      children: [
        Words(c.text),
        if (file != null) ...[const Gap.s(), SentFile(file)],
        const Gap(),
        if (answer != null) ...[
          EmdSection(w.privacyComplaintAnswer),
          Words(answer),
        ] else
          EmdStatus(
            c.state == ComplaintState.sent
                ? w.privacyComplaintConfirmBy(context.say.dayTime(c.confirmBy))
                : _state(context, c),
          ),
      ],
    );
  }
}
