import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/research_fit.dart';
import '../research_words.dart';
import 'notices.dart';
import 'topics_sheet.dart';

/// Before the first read: may the phone look at the conditions of the Medical ID to pick it? Nothing is ticked beforehand, and "Not now"
/// counts as an answer. For a lawyer to confirm: the words.
class AskTopics extends ConsumerWidget {
  const AskTopics({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, keeper = ref.read(readTopicsProvider.notifier);
    return EmdPage(
      head: EmdHead(w.researchTitle, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(w.researchUseId, onPressed: keeper.useMedicalId),
          EmdButton.secondary(
            w.researchPickOwn,
            onPressed: () {
              keeper.pick(const {});
              context.sheet<void>((_) => const TopicsSheet()).ignore();
            },
          ),
          EmdButton.quiet(
            w.researchNotNow,
            onPressed: () {
              keeper.pick(const {});
              context.backTo('home');
            },
          ),
        ],
      ),
      children: [
        EmdMoment(w.researchOffer, obj: Obj.report, small: true),
        const Gap(),
        EmdSigns([
          SignItem(w.researchSignId, obj: Obj.idcard),
          SignItem(w.researchSignPhone, obj: Obj.mobile),
          SignItem(w.researchSignStop, obj: Obj.key),
        ]),
        if (ref.watch(myNoticesProvider(context.say.locale)).value?.isNotEmpty ?? false) const Notices(),
      ],
    );
  }
}
