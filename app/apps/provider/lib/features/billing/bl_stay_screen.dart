import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/bills.dart';
import '../../shared/care_page.dart';
import 'widgets/stay_view.dart';

class BlStayScreen extends ConsumerWidget {
  const BlStayScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.billingStay(id),
    value: ref.watch(staysProvider),
    retry: () => ref.invalidate(staysProvider),
    panes: (context, _) => [
      Pane([StayView(id)], foot: [StayAsk(id)]),
    ],
  );
}
