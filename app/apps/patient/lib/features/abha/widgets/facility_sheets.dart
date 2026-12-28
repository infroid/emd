import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'abha_words.dart';

/// One linked hospital or lab, and what the person does about it. [total]: the records of all of them together.
Future<void> showFacility(BuildContext context, WidgetRef ref, AbhaFacility f, {required int total}) async {
  final unlink = await context.sheet<bool>((_) => _FacilitySheet(f, total: total));
  if (unlink == null || !context.mounted) return;
  if (!unlink) return context.open('abhaRecords');
  final w = context.words;
  final sure = await context.sure(
    w.abhaFacilitiesUnlinkSure(f.name),
    signs: [
      SignItem(w.abhaUnlinkStops, obj: Obj.lock),
      SignItem(w.abhaFacilitiesStay, obj: Obj.records),
    ],
    action: w.abhaUnlink,
    stay: w.abhaFacilitiesKeep,
  );
  if (!sure) return;
  try {
    await ref.read(abhaRepository).unlinkFacility(f.id);
    if (context.mounted) context.toast(w.abhaFacilitiesUnlinked(f.name));
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e, refused: (code) => code == 'abha_deactivated' ? w.abhaPaused : null);
  }
}

/// How much of the records is from there, and when it last sent something. True: unlink it. False: see the records.
class _FacilitySheet extends StatelessWidget {
  const _FacilitySheet(this.facility, {required this.total});
  final AbhaFacility facility;
  final int total;

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = facility, count = f.recordCount ?? 0, at = f.updatedAt;
    return EmdSheet(
      title: f.name,
      sub: '${w.abhaFacilityKind(f.kind.name)}, ${f.city}',
      foot: [
        EmdButton(w.abhaFacilitiesSee, onPressed: () => context.closeSheet(false)),
        EmdButton.quiet(w.abhaUnlink, red: true, onPressed: () => context.closeSheet(true)),
      ],
      children: [
        EmdRings(columns: 2, [
          RingItem(w.abhaLinkedRecords, number: '$count', fill: total == 0 ? null : RingShare(count / total)),
          RingItem(
            at == null ? w.abhaFacilitiesNever : context.say.day(at),
            obj: Obj.clock,
            sub: at == null ? null : w.abhaFacilitiesUpdated,
          ),
        ]),
      ],
    );
  }
}

/// Hospitals and labs that can be linked. It only sends a request: the facility answers later.
class LinkFacilitySheet extends ConsumerStatefulWidget {
  const LinkFacilitySheet({super.key});

  @override
  ConsumerState<LinkFacilitySheet> createState() => _LinkFacilitySheetState();
}

class _LinkFacilitySheetState extends ConsumerState<LinkFacilitySheet> {
  /// The one that is being asked.
  String? _asked;

  /// Only from a place that is known already: the sheet does not ask for the location.
  Future<void> _ask(AbhaFacility f) async {
    final w = context.words;
    setState(() => _asked = f.id);
    try {
      await ref.read(abhaRepository).linkFacility(f.id);
      if (!mounted) return;
      context.toast(w.abhaFacilitiesAsked(f.name), kind: ToastKind.news, icon: EmdIcons.send);
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _asked = null);
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'already_linked' => w.abhaFacilitiesAlready,
          'abha_deactivated' => w.abhaPaused,
          _ => null,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, near = nearbyAbhaFacilitiesProvider(null);
    return EmdSheet(
      title: w.abhaLinkedRecordsLink,
      sub: w.abhaFacilitiesAddAll,
      foot: [
        EmdButton(
          w.abhaFacilitiesScan,
          icon: EmdIcons.qrCodeScan,
          onPressed: () {
            context.closeSheet<void>();
            context.open('abhaScan');
          },
        ),
      ],
      children: [
        AsyncView(
          ref.watch(near),
          onRetry: () => ref.invalidate(near),
          builder: (_, all) => all.isEmpty
              ? Words.small(w.abhaFacilitiesNoneNear)
              : Column(
                  children: [
                    for (final f in all)
                      EmdRow(
                        f.name,
                        obj: placeObj(f),
                        value: w.abhaFacilitiesLink,
                        valueTone: Tone.act,
                        say: '${w.abhaFacilitiesLink}, ${f.name}, ${w.abhaFacilityKind(f.kind.name)}',
                        onPressed: _asked == null ? () => unawaited(_ask(f)) : null,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
