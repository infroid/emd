import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import 'cared_day_view.dart';

/// What the other one sees of this person now, made from what is on this phone in the same way as what it sends.
class TheirViewSheet extends ConsumerWidget {
  const TheirViewSheet(this.carer, {super.key});
  final Carer carer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, items = carer.items, now = ref.watch(nowProvider), me = ref.watch(personProvider).value;
    final day = ref.watch(careDayProvider)?.only(items), doses = day?.doses;
    final visits = ref.watch(visitsProvider(VisitWhen.upcoming)).value?.items ?? const [];
    final next = visits.where((v) => v.startsAt != null && v.kind != VisitKind.chat).toList()
      ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
    return EmdSheet(
      title: w.familyTheirPage(callName(carer.name)),
      foot: [EmdButton.quiet(w.close, onPressed: () => context.closeSheet<void>())],
      children: [
        CaredDayView(
          CaredDay(
            person: CaredPerson(
              id: '',
              name: me?.name ?? '',
              state: CaredPersonState.active,
              items: items,
              endsAt: carer.endsAt,
              madeAt: day?.madeAt,
              dosesDue: items.contains(CareItem.doses) ? doses?.length : null,
              dosesTaken: items.contains(CareItem.doses) ? doses?.where((d) => d.takenAt != null).length : null,
              dosesMissed: doses?.where((d) => d.isMissed(now)).length,
            ),
            day: day,
            visit: items.contains(CareItem.visits) && next.isNotEmpty ? _visit(next.first) : null,
          ),
          now: now,
        ),
      ],
    );
  }

  static CareVisit _visit(Visit v) => CareVisit(
    doctorName: v.doctor.name,
    startsAt: v.startsAt!,
    video: v.kind == VisitKind.video,
    place: v.doctor.hospital,
  );
}
