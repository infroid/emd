import 'package:flutter/widgets.dart';

import '../../shared/care_page.dart';
import '../../shared/day_end.dart';

/// The end of the day at the counter of a hospital. Whoever still owes has a bill.
class BlDayScreen extends StatelessWidget {
  const BlDayScreen({super.key});

  @override
  Widget build(BuildContext context) => DayEndPage(toDue: () => context.goTo('blBills'));
}
