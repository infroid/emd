import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/abha_words.dart';
import 'widgets/hand_over_card.dart';
import 'widgets/only_here.dart';
import 'widgets/with_abha.dart';

/// The card, to have it scanned: the code is large at once.
class AbhaCardScreen extends ConsumerWidget {
  const AbhaCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOne = ref.watch(abhaProvider).value?.account != null;
    return ReadInEither((context, languageKey) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(w.abhaCardTitle, leading: const BackKey(), trailing: [languageKey]),
        foot: hasOne
            ? EmdFoot(
                note: w.abhaCardUse,
                children: [
                  BrightScreen(
                    (context, bright, flip) => EmdButtons([
                      EmdButton(bright ? w.abhaDim : w.abhaBrighten, icon: EmdIcons.brightnessHigh, onPressed: flip),
                      EmdKey(EmdIcons.download, label: w.abhaDownload, onPressed: () => handOverCard(context, ref)),
                    ]),
                  ),
                ],
              )
            : null,
        children: [WithAbha((_, account) => _Card(account))],
      );
    });
  }
}

class _Card extends StatelessWidget {
  const _Card(this.account);
  final AbhaAccount account;

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = account;
    return Column(
      children: [
        EmdQr(a.qrContent, label: w.abhaCode, size: 200),
        const Gap(),
        Words.title(a.name, center: true),
        const Gap.s(),
        HiddenNumbers(
          (_, shown, flip) => Column(
            children: [
              Semantics(
                label: shown ? w.abhaNumberSay(a.number) : w.abhaNumberEnds(endOf(a.number)),
                excludeSemantics: true,
                child: Words.code(shown ? a.number : lastFour(a.number), center: true),
              ),
              Words(a.address, center: true),
              ShowNumber(shown: shown, onPressed: flip),
            ],
          ),
        ),
        EmdSigns([
          SignItem(w.abhaBornOn(context.say.date(a.birthDate, year: true)), obj: Obj.calendar),
          SignItem(w.abhaGender(a.gender.name), obj: Obj.user),
          SignItem(
            w.abhaChecked(a.identityCheck?.name ?? 'none'),
            obj: Obj.shield,
            tone: a.identityCheck == null ? Tone.warn : Tone.plain,
          ),
        ]),
        const Gap.slab(),
        EmdSlab(
          children: [EmdRow(w.abhaProfile, obj: Obj.abha, onPressed: () => context.open('abhaProfile'))],
        ),
        const Gap(),
        EmdMore(
          w.abhaDetails,
          children: [
            EmdFactLines([
              FactLine(w.abhaCreated, context.say.date(a.createdOn, year: true)),
              FactLine(w.abhaCreatedWith, w.abhaProof(a.createdWith.name)),
            ]),
          ],
        ),
      ],
    );
  }
}
