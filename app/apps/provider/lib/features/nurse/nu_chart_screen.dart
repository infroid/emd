import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/chart.dart';
import '../../shared/chart_view.dart';
import '../../shared/ward.dart';

/// Fluids, results, notes and what was given at one bed.
class NuChartScreen extends ConsumerWidget {
  const NuChartScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    ref.watch(wardProvider).value?.where((b) => b.no == id).firstOrNull?.name ?? context.words.chart,
    sub: context.words.nurseBed(id),
    value: ref.watch(fluidsProvider),
    retry: () => ref.invalidate(fluidsProvider),
    panes: (context, _) => [
      Pane([ChartView(id, start: ChartPart.fluids)]),
    ],
  );
}
