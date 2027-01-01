import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/older.dart';
import '../../shared/visit_words.dart';
import 'visit_controller.dart';
import 'widgets/visit_foot.dart';

/// Which visit is next, and how do I get into it? Under it what is needed at the clinic. The others stand below, the past ones a tap away.
class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  var _when = VisitWhen.upcoming;

  @override
  Widget build(BuildContext context) {
    final w = context.words, provider = visitsProvider(_when), visits = ref.watch(provider);
    final coming = _when == VisitWhen.upcoming, next = coming ? visits.value?.items.firstOrNull : null;
    ref.listen(nowProvider, (_, now) {
      if (next?.oldAt(now) ?? false) ref.invalidate(visitsProvider);
    });
    return EmdPage(
      head: EmdHead(w.visitsAppointments, leading: const BackKey()),
      onRefresh: () => ref.refresh(provider.future),
      foot: next == null ? null : VisitFoot(next),
      children: [
        EmdSeg(
          label: w.visitsShow,
          options: [(VisitWhen.upcoming, w.visitsUpcoming), (VisitWhen.past, w.visitsPast)],
          chosen: _when,
          onChanged: (when) => setState(() => _when = when),
        ),
        const Gap(),
        AsyncView(
          visits,
          rows: 4,
          onRetry: () => ref.invalidate(provider),
          builder: (_, page) => page.items.isEmpty ? _empty(context, coming: coming) : _list(page, next),
        ),
      ],
    );
  }

  Widget _list(Paged<Visit> page, Visit? next) {
    final others = [
      for (final visit in page.items)
        if (visit != next) visit,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (next != null) ...[_Next(next), const Gap(), const _AtTheClinic(), const Gap.group()],
        if (others.isNotEmpty) EmdSlab(children: [for (final visit in others) VisitRow.large(visit)]),
        if (page.next != null) ...[const Gap(), Older(ref.read(visitsProvider(_when).notifier).more)],
      ],
    );
  }

  Widget _empty(BuildContext context, {required bool coming}) {
    final w = context.words;
    if (!coming) return EmdEmpty(w.visitsNoPast, obj: Obj.calendar);
    return Column(
      children: [
        EmdEmpty(
          w.visitsNoneComing,
          obj: Obj.calendar,
          action: w.visitsFindDoctor,
          onAction: () => context.start('doctors'),
        ),
        const Gap.group(),
        const _AtTheClinic(),
      ],
    );
  }
}

/// Coming in and going out: the check-in at the counter, also without a booking, and the code that brings a visit home.
class _AtTheClinic extends StatelessWidget {
  const _AtTheClinic();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdKeys.big(columns: 2, [
      KeyItem(w.visitsCheckIn, obj: Obj.scan, say: w.visitsSayCheckIn, onPressed: () => context.open('abhaScan')),
      KeyItem(w.visitsClinicCode, obj: Obj.prescription, onPressed: () => context.open('code')),
    ]);
  }
}

/// The visit that comes first, large.
class _Next extends StatelessWidget {
  const _Next(this.visit);
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final at = visit.startsAt, who = visit.doctor.name;
    return Column(
      children: [
        EmdAvatar(initialsOf(who), pic: pictureOf(who), size: 88),
        const Gap.s(),
        if (at == null)
          Words.title(context.words.visitsNoFixedTime, center: true)
        else
          EmdBig(context.say.time(at), over: context.say.longDay(at), center: true),
        EmdUnder('$who, ${context.howOf(visit.kind)}', onPressed: () => context.open('apptDetail', {'id': visit.id})),
      ],
    );
  }
}
