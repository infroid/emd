import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'bills_controller.dart';
import 'widgets/bill_view.dart';

/// One bill for medicines, right after the payment or looked up later.
class PmBillScreen extends ConsumerWidget {
  const PmBillScreen({super.key, required this.id});

  /// Its number.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.pharmacyBills,
    value: ref.watch(medicineBillsProvider),
    retry: () => ref.invalidate(medicineBillsProvider),
    panes: (context, _) => [
      Pane([MedicineBillView(id)], foot: const [MedicineBillActs()]),
    ],
  );
}
