import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/chart.dart';
import '../../shared/chart_view.dart';
import '../../shared/stays.dart';

/// Results, what was given, fluids and notes of one bed.
class DxChartScreen extends ConsumerWidget {
  const DxChartScreen({super.key, required this.id, this.part});

  /// The bed.
  final String id;
  final String? part;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    ref.watch(roundProvider).value?.where((s) => s.bed == id).firstOrNull?.name ?? context.words.chart,
    sub: context.words.patientsBed(id),
    value: ref.watch(bedReportsProvider),
    retry: () => ref.invalidate(bedReportsProvider),
    panes: (context, _) => [
      Pane([ChartView(id, start: ChartPart.values.asNameMap()[part] ?? ChartPart.results)]),
    ],
  );
}
