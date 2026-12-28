import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../abha_controller.dart';
import 'abha_step.dart';
import 'address_form.dart';
import 'id_card.dart';
import 'only_here.dart';

/// The last question for a new ABHA: its address.
class AbhaAddressStep extends ConsumerWidget {
  const AbhaAddressStep(this.arrival, {super.key, required this.languageKey});
  final AbhaArrival arrival;
  final Widget languageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = abhaForm(arrival.linksOnly), form = ref.read(provider.notifier);
    // nobody is signed in while they sign up with it
    final name = arrival.guest ? null : ref.watch(personProvider).value?.name;
    return AddressForm(
      checkId: ref.read(provider).check?.id,
      action: w.abhaCreate,
      save: form.create,
      builder: (context, fields, button, address) => AbhaStepPage(
        arrival,
        languageKey: languageKey,
        foot: EmdFoot(children: [button]),
        children: [
          IdCard.coming(name: name, address: address),
          const Gap.slab(),
          Words.title(w.abhaChooseAddress),
          Words(w.abhaChooseAddressWhy, tone: Tone.muted),
          const Gap(),
          fields,
        ],
      ),
    );
  }
}

/// It is there. A guest goes on to sign in or to sign up with it.
class AbhaDoneStep extends ConsumerWidget {
  const AbhaDoneStep(this.arrival, {super.key, required this.languageKey});
  final AbhaArrival arrival;
  final Widget languageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, form = ref.watch(abhaForm(arrival.linksOnly));
    // the only account that was there before the address: ABDM found it
    final linked = form.check?.account != null;
    return AbhaStepPage(
      arrival,
      languageKey: languageKey,
      foot: EmdFoot(children: arrival.guest ? _guestWays(context, form) : _ways(context)),
      children: [
        EmdMoment(
          linked ? w.abhaIsLinked : w.abhaIsCreated,
          obj: Obj.tick,
          words: linked && !form.linking ? w.abhaFoundYours : w.abhaNowLinks,
          small: true,
        ),
        const Gap(),
        HiddenNumbers(
          (_, shown, flip) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IdCard(form.account!, shown: shown),
              const Gap(),
              ShowNumber(shown: shown, onPressed: flip),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _guestWays(BuildContext context, AbhaForm form) => [
    EmdButton(
      context.words.abhaConfirmDetails,
      onPressed: () => context.swap('confirm', {'via': 'abha', 'proof': form.check!.id}),
    ),
  ];

  List<Widget> _ways(BuildContext context) => [
    EmdButton(context.words.abhaSeeCard, onPressed: () => context.swap('abhaCard')),
    EmdButton.quiet(
      context.words.abhaGoToHub,
      onPressed: () => context.backTo('abhaHub') ? null : context.swap('abhaHub'),
    ),
  ];
}
