import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/bills.dart';
import '../../shared/care_page.dart';
import 'widgets/bill_view.dart';

class BlBillScreen extends ConsumerWidget {
  const BlBillScreen({super.key, required this.id});

  /// The number of the bill.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.billingBill(id),
    value: ref.watch(billsProvider),
    retry: () => ref.invalidate(billsProvider),
    panes: (context, _) => [
      Pane([BillView(id)], foot: [BillPay(id)]),
    ],
  );
}
