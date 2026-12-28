import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import 'sources_controller.dart';
import 'widgets/source_sheets.dart';
import 'widgets/source_words.dart';

/// Where do the numbers come from, and does each device still answer?
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, sources = ref.watch(dataSourcesProvider), reports = ref.watch(labReportsProvider);
    final twice = ref.watch(countedTwiceProvider);
    return EmdPage(
      head: EmdHead(w.trackSources, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton.secondary(
            w.trackAddSource,
            icon: EmdIcons.plusLg,
            onPressed: () => addSource(context, ref.read(phoneToolsProvider)),
          ),
        ],
      ),
      children: [
        if (sources.isEmpty && reports == 0)
          EmdEmpty(w.trackNoSource, obj: Obj.watch)
        else
          EmdSlab(
            children: [
              for (final s in sources) _source(context, s),
              if (reports > 0)
                EmdRow(
                  w.trackLabReports,
                  obj: sourceObj(Source.lab),
                  sub: w.trackReports(reports),
                  onPressed: () => context.open('catDetail', {'id': RecordCategoryId.labReports.value}),
                ),
            ],
          ),
        if (twice.isNotEmpty) ...[
          EmdSection(w.trackTwice),
          EmdSlab(children: [for (final t in twice) _twice(context, ref, t)]),
        ],
      ],
    );
  }

  Widget _source(BuildContext context, DataSource source) => EmdRow(
    context.sourceOf(source.kind),
    obj: sourceObj(source.kind),
    sub: seenWords(context, source),
    subTone: source.silentAt(context.say.now) ? Tone.warn : Tone.muted,
    onPressed: () async {
      final m = await context.sheet<Measure>((_) => SourceSheet(source));
      if (m != null && context.mounted) context.open('measure', {'id': m.id});
    },
  );

  /// "Watch first, then this phone".
  String _order(BuildContext context, List<Source> order) =>
      context.words.trackFirst(context.sourceOf(order[0]), context.sourceOf(order[1]).toLowerCase());

  Widget _twice(BuildContext context, WidgetRef ref, CountedTwice t) {
    final name = context.nameOf(t.measure);
    return EmdRow(
      name,
      obj: measureObj(t.measure),
      sub: _order(context, t.order),
      onPressed: () async {
        final first = await context.askOne(
          context.words.trackWhoFirst(name),
          t.order,
          say: context.sourceOf,
          chosen: t.order.first,
        );
        if (first != null) ref.read(sourceOrderProvider.notifier).putFirst(first);
      },
    );
  }
}
