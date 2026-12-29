import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';

/// Everything else at the reception of a hospital, by sight.
class FdMoreScreen extends StatelessWidget {
  const FdMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    KeyItem key(String name, Obj obj, String page) => KeyItem(name, obj: obj, onPressed: () => context.goTo(page));
    return EmdPage(
      head: EmdBigHead(w.deskMore, over: 'Asha Hospital'),
      children: [
        EmdKeys.big([
          key(w.deskBookings, Obj.calendar, 'fdWeek'),
          key(w.deskCallList, Obj.phone, 'fdCalls'),
          key(w.deskAdmit, Obj.bed, 'fdAdmit'),
          key(w.deskHomeVisits, Obj.scooter, 'hvBoard'),
          key(w.deskClaims, Obj.insurance, 'blClaims'),
          key(w.deskDayEnd, Obj.cash, 'blDay'),
        ]),
      ],
    );
  }
}
