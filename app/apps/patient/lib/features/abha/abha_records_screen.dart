import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/consent_words.dart';
import '../../shared/older.dart';
import '../../shared/record_words.dart';
import 'consents_controller.dart';
import 'widgets/consent_gone.dart';

/// Everything that came in from linked hospitals and labs.
class AbhaRecordsScreen extends ConsumerWidget {
  const AbhaRecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, busy = ref.watch(fetchLinkedProvider);
    return EmdPage(
      head: EmdHead(
        w.abhaLinkedRecordsTitle,
        leading: const BackKey(),
        trailing: [
          EmdKey(
            EmdIcons.arrowRepeat,
            label: w.abhaLinkedRecordsRefresh,
            onPressed: busy ? null : () => unawaited(_fetch(context, ref)),
          ),
        ],
      ),
      foot: EmdFoot(
        children: [EmdButton.secondary(w.abhaLinkedRecordsLink, onPressed: () => context.open('abhaFacilities'))],
      ),
      children: [
        if (busy) EmdStateLine(w.abhaLinkedRecordsFetching, icon: EmdIcons.arrowRepeat),
        AsyncView(
          ref.watch(abhaRecordsProvider),
          onRetry: () => ref.invalidate(abhaRecordsProvider),
          refused: (code) => noAbhaView(context, code),
          builder: (_, records) => _All(records),
        ),
      ],
    );
  }

  Future<void> _fetch(BuildContext context, WidgetRef ref) async {
    final w = context.words;
    try {
      final asked = await ref.read(fetchLinkedProvider.notifier).run();
      if (asked && context.mounted) context.toast(w.abhaLinkedRecordsDone);
    } on Offline {
      if (context.mounted) context.toast(w.abhaLinkedRecordsOffline, kind: ToastKind.news, icon: EmdIcons.cloudSlash);
    } on Failure catch (e) {
      if (!context.mounted) return;
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'abdm_unreachable' => w.abhaLinkedRecordsAbdm,
          'facility_unreachable' => w.abhaLinkedRecordsFacility,
          'abha_not_linked' => w.abhaLinkedRecordsNotLinked,
          'abha_deactivated' => w.abhaPaused,
          _ => null,
        },
      );
    }
  }
}

class _All extends ConsumerWidget {
  const _All(this.records);
  final Paged<AbhaRecord> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = context.say.now, all = records.items;
    if (all.isEmpty) return EmdEmpty(w.abhaLinkedRecordsNone, obj: Obj.records, words: w.abhaLinkedRecordsNoneSub);
    final fresh = [
      for (final r in all)
        if (cameThisWeek(r, now)) r,
    ];
    final rest = [
      for (final r in all)
        if (!cameThisWeek(r, now)) r,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fresh.isNotEmpty) ...[
          EmdSection(w.abhaLinkedRecordsNew, first: true),
          EmdSlab(children: [for (final r in fresh) _Row(r)]),
        ],
        if (rest.isNotEmpty) ...[
          EmdSection(fresh.isEmpty ? w.abhaLinkedRecordsAll : w.abhaLinkedRecordsEarlier, first: fresh.isEmpty),
          EmdSlab(children: [for (final r in rest) _Row(r)]),
        ],
        if (records.next != null) Older(ref.read(abhaRecordsProvider.notifier).more),
        const Gap(),
        EmdMore(w.abhaLinkedRecordsFrom, children: [Words.small(w.abhaLinkedRecordsFromSub)]),
      ],
    );
  }
}

/// The kind as a picture, the day as a leaf. The hospital is spoken here, and written on the record itself.
class _Row extends StatelessWidget {
  const _Row(this.record);
  final AbhaRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final (title, sub) = _names(context);
    return EmdRow(
      title,
      sub: sub,
      obj: RegExp('x-?ray', caseSensitive: false).hasMatch(r.title) ? Obj.xray : kindObj(r.kind),
      end: context.leafOfDay(r.date),
      say: [title, ?sub, r.facilityName, context.say.date(r.date)].join(', '),
      onPressed: () => context.open('recordDetail', {'id': r.recordId}),
    );
  }

  /// The facility writes its title in English. In Hindi the kind comes first and that title under it.
  (String, String?) _names(BuildContext context) {
    final r = record;
    if (context.say.locale != 'en') return (context.kindOfRecord(r.kind), r.title);
    final parts = r.title.split(', '), sub = parts.skip(1).join(', ');
    return (
      r.kind == RecordKind.opConsultation ? context.words.abhaLinkedRecordsVisit : parts.first,
      sub.isEmpty ? null : sub,
    );
  }
}
