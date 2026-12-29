import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A measure that more than one source counts. [order] says which one is believed. The two are never added up.
class CountedTwice {
  const CountedTwice(this.measure, this.order);
  final Measure measure;
  final List<Source> order;
}

final countedTwiceProvider = Provider.autoDispose<List<CountedTwice>>((ref) {
  final sources = ref.watch(dataSourcesProvider), order = ref.watch(sourceOrderProvider);
  return [
    for (final m in catalogue)
      if ([
            for (final s in sources)
              if (s.measures.contains(m.id)) s.kind,
          ]
          case final who when who.length > 1)
        CountedTwice(m, [...order.where(who.contains), ...who.where((s) => !order.contains(s))]),
  ];
});

/// How many lab reports in the records gave a value.
final labReportsProvider = Provider.autoDispose<int>(
  (ref) => {
    for (final r in ref.watch(readingsProvider))
      if (r.source == Source.lab) ?r.recordId,
  }.length,
);
