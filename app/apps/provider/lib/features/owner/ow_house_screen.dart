import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/house.dart';

/// The whole hospital on one page: each department is a picture, and a dot says that something waits there.
class OwHouseScreen extends ConsumerWidget {
  const OwHouseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.ownerHouse,
      root: true,
      sub: 'Asha Hospital, Pune',
      value: ref.watch(houseProvider),
      retry: () => ref.invalidate(houseProvider),
      panes: (context, h) {
        final waits = {for (final n in h.needs) n.kind};
        KeyItem key(String name, Obj obj, String page, [List<NeedKind> kinds = const []]) =>
            KeyItem(name, obj: obj, news: kinds.any(waits.contains), onPressed: () => context.goTo(page));
        return [
          Pane([
            EmdKeys.big([
              key(w.ownerBeds, Obj.bed, 'mgHome', const [NeedKind.bed, NeedKind.clean]),
              key(w.ownerTheatre, Obj.surgeon, 'mgTheatre'),
              key(w.ownerDuty, Obj.people, 'mgDuty', const [NeedKind.nurse]),
              key(w.ownerMachines, Obj.heartmonitor, 'mgMachines', const [NeedKind.machine]),
              key(w.ownerStore, Obj.box, 'skStock'),
              key(w.ownerWaste, Obj.bin, 'mgWaste'),
              key(w.ownerPrices, Obj.receipt, 'owPrices'),
              key(w.ownerSite, Obj.mobile, 'owSite'),
              key(w.ownerRightsShort, Obj.lock, 'owRole'),
            ]),
          ]),
          Pane([
            EmdSlab(
              children: [
                EmdRow(w.ownerOrders, icon: EmdIcons.truckFront, onPressed: () => context.open('skOrders')),
                EmdRow(w.ownerRequests, icon: EmdIcons.inbox, onPressed: () => context.open('skAsks')),
                EmdRow(w.ownerLog, icon: EmdIcons.clockHistory, onPressed: () => context.open('owLog')),
                EmdRow(w.ownerPlan, icon: EmdIcons.creditCard, onPressed: () => context.open('owPlan')),
              ],
            ),
          ]),
        ];
      },
    );
  }
}
