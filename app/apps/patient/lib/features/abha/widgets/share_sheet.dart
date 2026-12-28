import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/phone_number.dart';
import 'scan_views.dart';

/// The consent before a counter gets the profile. It lists exactly what the counter asked for, nothing else is sent. True: share it.
///
/// For a lawyer to confirm: the words of this consent.
class ShareSheet extends ConsumerWidget {
  const ShareSheet(this.counter, {super.key});
  final AbhaCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = ref.watch(abhaProvider).value?.account, where = counter.facilityName;
    return EmdSheet(
      title: w.abhaScanShare,
      sub: w.abhaScanWhy(w.speciality(counter.department).toLowerCase()),
      foot: [
        EmdButton(w.abhaScanYes, onPressed: me == null ? null : () => context.closeSheet(true)),
        EmdButton.quiet(FrameWords.of(context).cancel, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        ProfileWay(where, at: 0, label: w.abhaScanSayBefore(where)),
        const Gap(),
        if (me != null)
          EmdFactLines([
            for (final part in counter.shares) FactLine(w.abhaScanPart(part.name), _value(context, me, part)),
          ]),
      ],
    );
  }

  static String _value(BuildContext context, AbhaAccount me, AbhaProfilePart part) => switch (part) {
    AbhaProfilePart.abhaNumber => me.number,
    AbhaProfilePart.abhaAddress => me.address,
    AbhaProfilePart.gender => context.words.abhaGender(me.gender.name),
    AbhaProfilePart.birthDate => context.say.date(me.birthDate, year: true),
    AbhaProfilePart.mobile => sayNumber(me.mobile),
    _ => me.name,
  };
}
