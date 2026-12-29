import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/record_words.dart';
import 'cat_detail_screen.dart';
import 'records_controller.dart';

/// The categories of one group. A group with a single category shows its records right away: one choice is no choice.
class RecGroupScreen extends ConsumerWidget {
  const RecGroupScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, group = RecordGroupId.fromJson(id), all = ref.watch(recordOverviewProvider);
    final categories = all.value?.groups.where((g) => g.id == group).firstOrNull?.categories ?? const [];
    if (categories.length == 1) return CatDetailScreen(id: categories.single.id.value);
    final total = categories.isEmpty ? null : countOf(RecordGroup(id: group, categories: categories));
    return EmdPage(
      head: EmdHead(
        context.groupName(group),
        sub: total == null ? null : w.recordsCount(total),
        leading: const BackKey(),
      ),
      foot: EmdFoot(
        children: [EmdButton.secondary(w.recordsAdd, icon: EmdIcons.plusLg, onPressed: () => context.open('upload'))],
      ),
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(recordOverviewProvider),
          builder: (_, _) => EmdKeys.big([for (final c in categories) _category(context, c)]),
        ),
        if (categories.isNotEmpty) _Newest(group),
      ],
    );
  }

  KeyItem _category(BuildContext context, RecordCategory c) {
    final short = context.categoryShort(c.id), full = context.categoryName(c.id), n = c.count;
    return KeyItem(
      short,
      obj: categoryObj(c.id),
      sub: n == null ? null : context.say.number(n),
      say: [full, if (n != null) context.words.recordsCount(n)].join(', '),
      onPressed: () => switch (c.id) {
        RecordCategoryId.prescriptions => context.open('rx'),
        RecordCategoryId.insurance => context.open('insurance'),
        RecordCategoryId.emergencyContacts => context.open('contacts'),
        RecordCategoryId.selfTracking => context.open('track'),
        _ => context.open('catDetail', {'id': c.id.value}),
      },
    );
  }
}

/// The last record of each category, and whether ABHA has a part in them.
class _Newest extends ConsumerWidget {
  const _Newest(this.group);
  final RecordGroupId group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, newest = ref.watch(newestOfEachProvider(group)), own = group == RecordGroupId.keptInApp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (newest.isNotEmpty) ...[
          EmdSection(w.recordsNewest),
          EmdSlab(children: [for (final r in newest) _row(context, r)]),
        ],
        const Gap(),
        if (own)
          EmdStateLine(w.recordsOnlyHere, icon: EmdIcons.phone)
        else if (ref.watch(fromAbhaProvider(group)))
          EmdStateLine(w.recordsSomeFromAbha, icon: EmdIcons.link45deg),
      ],
    );
  }

  Widget _row(BuildContext context, HealthRecord r) {
    final day = context.say.date(r.date!);
    return EmdRow(
      r.title,
      obj: categoryObj(r.category),
      end: Words.small(day),
      say: [r.title, ?r.issuer, day].join(', '),
      onPressed: () => context.open(r.labReport == null ? 'recordDetail' : 'labDetail', {'id': r.id}),
    );
  }
}
