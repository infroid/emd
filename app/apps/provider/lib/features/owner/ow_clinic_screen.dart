import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';

/// Everything about the clinic that is not the day itself. A doctor alone finds it all here, a clinic with a team has some of it as tabs.
class OwClinicScreen extends StatelessWidget {
  const OwClinicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words, solo = RoleScope.of(context) == StaffRole.doctor;
    return EmdPage(
      head: solo ? EmdHead(w.ownerClinic, leading: const BackKey()) : EmdBigHead(w.ownerClinic),
      children: [
        EmdKeys.big([
          _key(context, w.ownerHours, Obj.clock, 'suHours'),
          _key(context, w.ownerFees, Obj.cash, 'suFee'),
          _key(context, w.ownerPrices, Obj.pricetag, 'owPrices'),
          _key(context, w.ownerSite, Obj.website, 'owSite'),
          _key(context, w.ownerPoster, Obj.poster, 'suPoster'),
          _key(context, w.ownerPeople, Obj.people, 'owStaff'),
        ]),
        const Gap.group(),
        EmdSlab(
          children: [
            if (solo) EmdRow(w.ownerYesOrNo, icon: EmdIcons.checkCircle, onPressed: () => context.open('owApprove')),
            EmdRow(w.ownerLog, icon: EmdIcons.clockHistory, onPressed: () => context.open('owLog')),
            EmdRow(w.ownerPlan, icon: EmdIcons.creditCard, onPressed: () => context.open('owPlan')),
            EmdRow(w.ownerImport, icon: EmdIcons.upload, onPressed: () => context.open('suImport')),
            EmdRow(w.ownerCheck, icon: EmdIcons.patchCheck, onPressed: () => context.open('suCheck')),
          ],
        ),
      ],
    );
  }

  static KeyItem _key(BuildContext context, String name, Obj obj, String page) =>
      KeyItem(name, obj: obj, onPressed: () => context.goTo(page));
}
