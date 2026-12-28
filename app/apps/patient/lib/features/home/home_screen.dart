import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import '../../shared/visit_words.dart';
import 'home_controller.dart';
import 'widgets/dose_dial.dart';

/// What should I do now? The dial is the day's doses and its disc is the button.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, visit = ref.watch(nextVisitProvider), minute = ref.watch(nowProvider).minuteOfDay;
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    return EmdPage(
      head: EmdBigHead(
        ref.watch(personProvider).value?.name.split(' ').first ?? '',
        over: minute < 720 ? w.homeMorning : (minute < 1020 ? w.homeAfternoon : w.homeEvening),
        trailing: EmdKey(
          EmdIcons.bell,
          label: unread == 0 ? w.homeNotifications : w.homeNewNotifications(unread),
          news: unread > 0,
          onPressed: () => context.open('notifications'),
        ),
      ),
      children: [
        AsyncView(
          ref.watch(doseDayProvider),
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (_, day) => DoseDial(day),
        ),
        if (visit != null) ...[
          EmdSlab(children: [VisitRow(visit)]),
          const Gap.group(),
        ],
        EmdRings([
          for (final m in ref.watch(homeReadingsProvider))
            context.measureRing(m, onPressed: () => context.open('measure', {'id': m.measure.id})),
          RingItem(w.homeMyHealth, obj: Obj.heartmonitor, onPressed: () => context.open('track')),
        ]),
      ],
    );
  }
}
