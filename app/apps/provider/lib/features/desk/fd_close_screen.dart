import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../shared/day_end.dart';

/// The end of the day at the desk of a clinic. Whoever still owes stands on a list of their own: many of them have left the queue.
class FdCloseScreen extends StatelessWidget {
  const FdCloseScreen({super.key});

  @override
  Widget build(BuildContext context) => DayEndPage(toDue: () => context.open('fdDue'));
}
