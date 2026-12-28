import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/switch_sheet.dart';

/// Asks about the switch, and says so when it happened.
Future<void> switchTo(BuildContext context, GenericOffer offer) async {
  if (await askSwitch(context, offer) && context.mounted) context.toast(context.words.pharmacySwitched(offer.name));
}

/// Cheaper versions of what is in the cart. A switch only happens behind its own sheet, going back to what was prescribed is at once.
class GenericsSheet extends ConsumerWidget {
  const GenericsSheet({super.key, required this.medicineIds});
  final Set<String> medicineIds;

  Future<void> _back(BuildContext context, WidgetRef ref, GenericOffer offer, String medicine) async {
    try {
      await ref.read(medicinesRepository).chooseGeneric(offer.id, use: false);
      if (context.mounted) context.toast(context.words.pharmacySwitched(medicine));
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.pharmacyGenerics,
      sub: w.pharmacyGenericsNote,
      foot: [EmdButton.quiet(FrameWords.of(context).close, onPressed: () => context.closeSheet<void>())],
      children: [
        AsyncView(
          ref.watch(genericOffersProvider),
          onRetry: () => ref.invalidate(genericOffersProvider),
          builder: (context, all) {
            final offers = all.where((o) => medicineIds.contains(o.medicineId)).toList();
            if (offers.isEmpty) return EmdEmpty(w.pharmacyNoGenerics, obj: Obj.pillbottle);
            return EmdSlab(children: [for (final offer in offers) _row(context, ref, offer)]);
          },
        ),
        EmdMore(
          w.pharmacyHowSwitch,
          children: [
            // For a clinician to confirm.
            for (final (icon, words) in [
              (EmdIcons.pill, w.pharmacyHowSame),
              (EmdIcons.patchCheck, w.pharmacyHowRecord),
              (EmdIcons.personCheck, w.pharmacyHowCheck),
              (EmdIcons.bell, w.pharmacyHowDoctor),
            ])
              EmdNote(words, icon: icon),
          ],
        ),
      ],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, GenericOffer offer) {
    final w = context.words, money = context.say.money, form = offer.form;
    final mine = (ref.watch(medicinesProvider).value ?? const []).where((m) => m.id == offer.medicineId).firstOrNull;
    final name = mine?.name ?? '', before = money(offer.prescribedPricePaise);
    final obj = mine?.obj ?? (form == null ? Obj.pillbottle : medicineObj(form));
    if (offer.inUse) {
      return EmdRow(
        w.pharmacyBackTo(name),
        obj: obj,
        sub: w.pharmacyAsPrescribed,
        value: before,
        acts: true,
        onPressed: () => _back(context, ref, offer, name),
      );
    }
    final likeIt = offer.kind == GenericKind.biosimilar ? w.pharmacyBiosimilarFor : w.pharmacyGenericFor;
    return EmdRow(
      offer.name,
      obj: obj,
      sub: likeIt(name, before),
      value: money(offer.pricePaise),
      onPressed: () => switchTo(context, offer),
    );
  }
}
