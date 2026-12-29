import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/news_words.dart';
import '../../../shared/research_fit.dart';
import '../../../shared/things.dart';
import '../../../shared/visit_words.dart';
import '../brief_controller.dart';

/// One line of the brief: a picture and a few words. It opens the page where the person can do something about it.
class BriefRow extends ConsumerWidget {
  const BriefRow(this.line, {super.key});
  final BriefLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (line) {
    OffTarget(:final first, :final more) => _off(context, first, more),
    final DueLine due => _due(context, due),
    FromClinic(:final news) => _news(context, ref, news),
    LateSteps(:final steps) => _late(context, steps),
    TodaysRead(:final read) => EmdRow(
      read.title,
      obj: read.obj,
      sub: context.words.briefRead,
      onPressed: () => context.open('researchDetail', {'id': read.id}),
    ),
  };

  Widget _off(BuildContext context, MeasureNow m, int more) => EmdRow(
    context.nameOf(m.measure),
    obj: measureObj(m.measure),
    sub: [?context.remarkOn(m), if (more > 0) context.words.briefMore(more)].join(', '),
    subTone: Tone.warn,
    onPressed: () => more > 0 ? context.open('track') : context.open('measure', {'id': m.measure.id}),
  );

  /// A dose whose time is over says "Not marked" and nothing more: the phone does not know if it was taken.
  Widget _due(BuildContext context, DueLine due) {
    final w = context.words, over = due.at.isBefore(context.say.now);
    final (String title, Obj obj, String? sub, VoidCallback open) = switch (due) {
      VisitDue(:final visit) => (
        shortName(visit.doctor.name),
        Obj.calendar,
        context.howOf(visit.kind),
        () => context.open('apptDetail', {'id': visit.id}),
      ),
      DosesDue(:final medicines) when medicines.length == 1 => (
        medicines.single.name,
        medicines.single.obj,
        over ? w.briefNotMarked : null,
        () => context.open('rxDetail', {'id': medicines.single.id}),
      ),
      DosesDue(:final medicines) => (
        w.briefMedicines(medicines.length),
        Obj.pillbottle,
        over ? w.briefNotMarked : null,
        () => context.open('rx'),
      ),
      ToMeasure(:final measures) when measures.length == 1 => (
        context.nameOf(measures.single),
        measureObj(measures.single),
        over ? w.notMeasured : null,
        () => context.open('measure', {'id': measures.single.id}),
      ),
      ToMeasure(:final measures) => (
        w.briefToMeasure(measures.length),
        Obj.heartmonitor,
        over ? w.notMeasured : null,
        () => context.open('track'),
      ),
    };
    return EmdRow(title, obj: obj, sub: sub, value: context.say.time(due.at), onPressed: open);
  }

  Widget _news(BuildContext context, WidgetRef ref, List<Notification> news) {
    if (news.length > 1) {
      return EmdRow(
        context.words.briefMessages(news.length),
        obj: Obj.bell,
        onPressed: () => context.open('notifications'),
      );
    }
    final one = news.single;
    return EmdRow(
      context.newsOf(one),
      obj: one.obj,
      onPressed: () {
        // the page opens in any case: a message that stays "new" does no harm
        ref.read(inboxRepository).read(one.id).ignore();
        one.about == null ? context.open('notifications') : context.openThing(one.about!);
      },
    );
  }

  Widget _late(BuildContext context, List<Step> steps) {
    final w = context.words, first = steps.first, by = first.by!, today = context.say.now.indiaDay;
    final days = today.since(by), since = (today.year - by.year) * 12 + today.month - by.month;
    final m = first.measure == null ? null : measureOf(first.measure!), checkUp = m?.shape == Shape.event;
    return EmdRow(
      // a check-up of our own list has a name in both languages, what a doctor wrote stays as it is
      first.from == null && checkUp ? context.nameOf(m!) : first.title,
      obj: m == null ? Obj.flag : measureObj(m),
      sub: [
        days < 62 ? w.briefDaysLate(days) : w.briefMonthsLate(today.day < by.day ? since - 1 : since),
        if (steps.length > 1) w.briefMore(steps.length - 1),
      ].join(', '),
      subTone: Tone.warn,
      onPressed: () => context.open('todo'),
    );
  }
}
