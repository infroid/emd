import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import '../../shared/record_row.dart';
import '../../shared/record_words.dart';
import 'widgets/look_dial.dart';
import 'widgets/vitals_page.dart';

/// All records of one category, and which of them need a look.
class CatDetailScreen extends ConsumerStatefulWidget {
  const CatDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<CatDetailScreen> createState() => _CatDetailScreenState();
}

class _CatDetailScreenState extends ConsumerState<CatDetailScreen> {
  var _sort = RecordSort.newest;
  late final _category = RecordCategoryId.fromJson(widget.id);

  @override
  Widget build(BuildContext context) {
    // readings are typed in or measured on the phone: no paper, and nothing to load
    if (_category == RecordCategoryId.vitals) return const VitalsPage();
    final w = context.words, provider = recordsProvider((category: _category, sort: _sort));
    final all = ref.watch(provider), some = all.value?.items.isNotEmpty ?? false;
    return EmdPage(
      head: EmdHead(
        context.categoryName(_category),
        leading: const BackKey(),
        trailing: [
          if (some)
            Builder(
              builder: (key) => EmdKey(EmdIcons.threeDots, label: w.recordsMenu, onPressed: () => _menu(key)),
            ),
        ],
      ),
      foot: some
          ? EmdFoot(
              children: [
                EmdButton.secondary(w.recordsAdd, icon: EmdIcons.plusLg, onPressed: () => context.open('upload')),
              ],
            )
          : null,
      children: [
        AsyncView(
          all,
          rows: 5,
          onRetry: () => ref.invalidate(provider),
          builder: (_, page) =>
              page.items.isEmpty ? _empty(context) : _list(context, page, ref.read(provider.notifier)),
        ),
      ],
    );
  }

  Widget _empty(BuildContext context) => EmdEmpty(
    context.words.recordsNone,
    obj: Obj.records,
    words: context.words.recordsNoneWords,
    action: context.words.recordsAdd,
    actionIcon: EmdIcons.plusLg,
    onAction: () => context.open('upload'),
  );

  Widget _list(BuildContext context, Paged<HealthRecord> page, RecordsNotifier list) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LookDial(page.items, obj: categoryObj(_category), all: page.next == null),
      EmdSlab(children: [for (final r in page.items) RecordRow(r, key: ValueKey(r.id), from: false)]),
      if (page.next != null) Older(list.more),
    ],
  );

  void _menu(BuildContext key) {
    final w = context.words, newest = _sort == RecordSort.newest;
    showEmdMenu(
      key,
      close: FrameWords.of(context).close,
      items: [
        MenuItem(
          newest ? w.recordsSortAz : w.recordsSortNew,
          icon: newest ? EmdIcons.sortAlphaDown : EmdIcons.sortDown,
          onPressed: () => setState(() => _sort = newest ? RecordSort.title : RecordSort.newest),
        ),
        MenuItem(
          w.recordsShareAll,
          icon: EmdIcons.share,
          onPressed: () => context.open('share', {'category': widget.id, 'what': context.categoryName(_category)}),
        ),
      ],
    );
  }
}
