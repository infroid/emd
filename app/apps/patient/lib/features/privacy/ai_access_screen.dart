import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/assistant_sheet.dart';
import 'widgets/connect_sheet.dart';
import 'widgets/privacy_words.dart';

/// What an AI assistant can read, and until when. It only reads, and it ends by itself. For adults: a lawyer has to confirm the age.
class AiAccessScreen extends ConsumerWidget {
  const AiAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, adult = ref.watch(isAdultProvider), all = ref.watch(aiAssistantsProvider);
    return EmdPage(
      head: EmdHead(w.privacyAssistants, leading: const BackKey()),
      foot: adult.value == true && all.hasValue
          ? EmdFoot(
              children: [
                EmdButton.secondary(
                  w.privacyAiConnect,
                  icon: EmdIcons.plusLg,
                  onPressed: () => context.sheet<void>((_) => const ConnectSheet()),
                ),
              ],
            )
          : null,
      children: [
        switch (adult) {
          AsyncData(value: false) => EmdMoment(w.privacyAiAdults, obj: Obj.shield, words: w.privacyAiAdultsWhy),
          AsyncData(value: null) => EmdEmpty(
            w.privacyAiBorn,
            obj: Obj.calendar,
            words: w.privacyAiBornWhy,
            action: w.privacyAiBornAdd,
            onAction: () => context.open('account'),
          ),
          AsyncData() => AsyncView(
            all,
            onRetry: () => ref.invalidate(aiAssistantsProvider),
            builder: (_, all) => _Access(all),
          ),
          _ => AsyncView(adult, onRetry: () => ref.invalidate(personProvider), builder: (_, _) => const SizedBox()),
        },
      ],
    );
  }
}

class _Access extends StatelessWidget {
  const _Access(this.all);
  final List<AiAssistant> all;

  @override
  Widget build(BuildContext context) {
    final w = context.words, one = all.singleOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _way(context),
        Words.title(
          all.isEmpty
              ? w.privacyAiNone
              : one == null
              ? w.privacyAiManyRead(all.length)
              : context.leftUntil(one.endsAt),
          center: true,
        ),
        const Gap.slab(),
        EmdSigns([
          SignItem(w.privacyAiOnlyReads, icon: EmdIcons.eye),
          SignItem(
            all.isEmpty
                ? w.privacyAiSevenDays
                : one == null
                ? w.privacyAiEndsItself
                : w.privacyEnds(context.say.date(one.endsAt.indiaDay)),
            icon: EmdIcons.clock,
          ),
        ]),
        const Gap.slab(),
        if (all.isNotEmpty)
          EmdSlab(
            children: [
              for (final a in all)
                EmdRow(
                  a.name,
                  icon: EmdIcons.stars,
                  sub: switch (a.lastReadAt) {
                    final at? when at.indiaDay == context.say.now.indiaDay => w.privacyAiReadToday(
                      context.say.time(at),
                    ),
                    final at? => w.privacyAiLastRead(context.say.dayTime(at)),
                    null => w.privacyAiNotRead,
                  },
                  onPressed: () => context.sheet<void>((_) => AssistantSheet(a)),
                ),
              EmdRow(w.privacyAiEvery, icon: EmdIcons.journalText, onPressed: () => context.open('accessLog')),
            ],
          ),
        const Gap(),
        Words.small(w.privacyAiNotBack, center: true),
      ],
    );
  }

  Widget _way(BuildContext context) {
    final w = context.words, kinds = {for (final a in all) ...a.recordKinds}, some = all.isNotEmpty;
    final who = !some
        ? w.privacyAiNobody
        : all.length == 1
        ? w.privacyAiYours
        : w.privacyAiMany(all.length);
    return EmdWay(
      from: some
          ? WayEnd(context.kindsListed(kinds.take(2)), pic: kindObj(kinds.first))
          : WayEnd(w.privacyAiRecord, pic: Obj.records),
      to: WayEnd(who, icon: EmdIcons.stars),
      ride: some ? Obj.key : null,
      at: some ? .5 : 0,
      label: some ? w.privacyAiCanRead(who, context.kindsListed(kinds)) : w.privacyAiNone,
    );
  }
}
