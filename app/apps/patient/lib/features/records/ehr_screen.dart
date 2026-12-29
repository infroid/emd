import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/record_words.dart';
import '../../shared/visit_words.dart';
import 'records_controller.dart';
import 'widgets/sync_line.dart';

/// All records by kind, what is new, and who can see them now.
class EhrScreen extends ConsumerWidget {
  const EhrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: EmdBigHead(
        w.records,
        trailing: EmdKey(EmdIcons.plusLg, label: w.recordsAdd, onPressed: () => context.open('upload')),
      ),
      children: [
        AsyncView(
          ref.watch(recordOverviewProvider),
          loading: w.recordsLoading,
          rows: 4,
          onRetry: () => ref.invalidate(recordOverviewProvider),
          builder: (_, all) => _Overview(all),
        ),
      ],
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview(this.all);
  final RecordOverview all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, total = countAll(all), linked = ref.watch(abhaProvider).value?.account != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (total == 0)
          EmdEmpty(
            w.recordsNone,
            obj: Obj.records,
            words: w.recordsNoneWords,
            action: w.recordsAdd,
            actionIcon: EmdIcons.plusLg,
            onAction: () => context.open('upload'),
          )
        else
          EmdSearch(w.recordsSearch(total), onOpen: () => context.open('search', {'scope': 'record'})),
        const Gap.slab(),
        EmdKeys.big([
          if (total > 0) ...[
            for (final g in all.groups)
              if (g.id != RecordGroupId.keptInApp) _group(context, g),
            KeyItem(w.recordsBody, obj: Obj.mannequin, say: w.recordsSayBody, onPressed: () => context.open('anatomy')),
          ],
          if (linked || all.abhaCount > 0)
            KeyItem(
              w.recordsFromAbha,
              obj: Obj.idcard,
              say: '${w.recordsFromAbha}, ${w.recordsCount(all.abhaCount)}',
              onPressed: () => context.open('abhaRecords'),
            )
          else
            KeyItem(
              w.recordsLinkAbha,
              obj: Obj.idcard,
              say: w.recordsSayLinkAbha,
              onPressed: () => context.open('abhaHub'),
            ),
        ]),
        _News(all.newestResult),
        EmdSection(w.recordsMore),
        EmdSlab(
          children: [
            EmdRow(w.recordsClinicCode, obj: Obj.key, onPressed: () => context.open('code')),
            if (linked) EmdRow(w.recordsCounter, obj: Obj.scan, onPressed: () => context.open('abhaScan')),
            EmdRow(
              context.groupName(RecordGroupId.keptInApp),
              obj: groupObj(RecordGroupId.keptInApp),
              onPressed: () => context.open('recGroup', {'id': RecordGroupId.keptInApp.value}),
            ),
          ],
        ),
        if (linked) SyncLine(all.lastSyncedAt),
      ],
    );
  }

  KeyItem _group(BuildContext context, RecordGroup group) {
    final name = context.groupName(group.id), n = countOf(group);
    return KeyItem(
      name,
      obj: groupObj(group.id),
      say: n == null ? null : '$name, ${context.words.recordsCount(n)}',
      onPressed: () =>
          group.id == RecordGroupId.medicines ? context.open('rx') : context.open('recGroup', {'id': group.id.value}),
    );
  }
}

/// The newest result with the lab's own word, and the doctor who can look now.
class _News extends ConsumerWidget {
  const _News(this.newest);
  final HealthRecord? newest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, record = newest, share = ref.watch(recordSharesProvider).value?.firstOrNull;
    if (record == null && share == null) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.recordsNew, action: w.recordsAll, say: w.recordsSayAll, onAction: () => context.open('activity')),
        EmdSlab(children: [if (record != null) _result(context, record), if (share != null) _share(context, share)]),
      ],
    );
  }

  Widget _result(BuildContext context, HealthRecord r) {
    final remark = context.remarkOnRecord(r), day = r.date;
    return EmdRow(
      r.title,
      lead: EmdAvatar('', pic: categoryObj(r.category)),
      sub: remark?.words ?? r.issuer,
      subTone: remark?.tone ?? Tone.muted,
      say: [r.title, ?remark?.words, ?r.issuer, if (day != null) context.say.date(day)].join(', '),
      onPressed: () => context.open('labDetail', {'id': r.id}),
    );
  }

  Widget _share(BuildContext context, RecordShare s) => EmdRow(
    context.words.recordsSharedWith(shortName(s.doctor.name)),
    lead: EmdAvatar(initialsOf(s.doctor.name), pic: pictureOf(s.doctor.name)),
    sub: context.words.recordsEnds(context.say.day(s.endsAt)),
    onPressed: () => context.open('abhaConsent', {'tab': 'active'}),
  );
}
