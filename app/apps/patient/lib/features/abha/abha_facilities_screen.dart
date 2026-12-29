import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/abha_words.dart';
import 'widgets/facility_sheets.dart';
import 'widgets/with_abha.dart';

/// The hospitals and labs whose records come to this ABHA.
class AbhaFacilitiesScreen extends ConsumerWidget {
  const AbhaFacilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, hasOne = ref.watch(abhaProvider).value?.account != null;
    return EmdPage(
      head: EmdHead(w.abhaFacilitiesTitle, leading: const BackKey()),
      foot: hasOne
          ? EmdFoot(
              children: [
                EmdButton.secondary(
                  w.abhaLinkedRecordsLink,
                  icon: EmdIcons.plusLg,
                  onPressed: () => context.sheet<void>((_) => const LinkFacilitySheet()),
                ),
              ],
            )
          : null,
      children: [
        WithAbha(
          (_, _) => AsyncView(
            ref.watch(abhaFacilitiesProvider),
            onRetry: () => ref.invalidate(abhaFacilitiesProvider),
            builder: (context, all) => all.isEmpty
                ? EmdEmpty(w.abhaFacilitiesNone, obj: Obj.hospital, words: w.abhaFacilitiesNoneSub)
                : _Linked(all),
          ),
        ),
      ],
    );
  }
}

class _Linked extends ConsumerWidget {
  const _Linked(this.all);
  final List<AbhaFacility> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words,
        linked = [
          for (final f in all)
            if (f.link == AbhaFacilityLink.linked) f,
        ];
    final total = linked.fold(0, (n, f) => n + (f.recordCount ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (linked.isNotEmpty) ...[
          EmdDial.parts(
            [for (final _ in linked) RingPart.done],
            size: 200,
            label: w.abhaFacilitiesSay(total, linked.length),
            children: [DiscNumber('$total'), DiscSmall(w.abhaFacilitiesRecords(total))],
          ),
          const Gap.slab(),
        ],
        EmdSlab(children: [for (final f in all) _row(context, ref, f, total)]),
      ],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, AbhaFacility f, int total) {
    final w = context.words, count = f.recordCount ?? 0, at = f.updatedAt;
    if (f.link != AbhaFacilityLink.linked) return EmdRow(f.name, obj: placeObj(f), sub: w.abhaFacilitiesWaiting);
    return EmdRow(
      f.name,
      obj: placeObj(f),
      value: '$count',
      say: [
        f.name,
        '$count ${w.abhaFacilitiesRecords(count)}',
        if (at != null) '${w.abhaFacilitiesUpdated} ${context.say.day(at)}',
      ].join(', '),
      onPressed: () => showFacility(context, ref, f, total: total),
    );
  }
}
