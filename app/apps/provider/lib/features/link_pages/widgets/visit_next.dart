import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import 'advice.dart';
import 'log_sheet.dart';

/// The next visit, booked with the signature.
class VisitNext extends ConsumerWidget {
  const VisitNext(this.visit, {super.key});
  final MyVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, at = visit.nextVisitAt;
    if (at == null) return const SizedBox.shrink();
    final day = at.indiaDay, weekday = context.say.longDay(at).split(',').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.linkPagesNext),
        EmdSlab(
          children: [
            EmdRow(
              '$weekday, ${context.say.time(at)}',
              lead: EmdLeaf(day: '${day.day}', month: context.say.month(day.month)),
              onPressed: () => context.sheet<void>((sheet) => _sheet(sheet, ref, at)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sheet(BuildContext context, WidgetRef ref, DateTime at) {
    final w = context.words, tools = ref.read(phoneToolsProvider), doctor = visit.doctor;
    final title = context.say.dayTime(at);
    return EmdSheet(
      title: title,
      sub: w.linkPagesBooked,
      foot: [
        EmdButton(
          w.linkPagesToCalendar,
          onPressed: () => tools.addToCalendar(
            w.linkPagesVisitWith(doctor.name),
            start: at,
            end: at.add(const Duration(minutes: 15)),
            place: doctor.hospital,
          ),
        ),
        if (visit.clinicPhone case final phone?)
          EmdButton.quiet(w.linkPagesCallToChange, onPressed: () => tools.call(phone)),
      ],
      children: [
        EmdRow(
          doctor.name,
          lead: EmdAvatar(initialsOf(doctor.name), pic: pictureOf(doctor.name)),
          sub: doctor.hospital,
        ),
      ],
    );
  }
}

/// What the patient can do between two visits.
class VisitKeys extends StatelessWidget {
  const VisitKeys(this.visit, {super.key});
  final MyVisit visit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, measure = measureToLog(visit), checkIn = visit.checkIn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap.group(),
        EmdKeys([
          KeyItem(
            w.linkPagesCheckIn,
            obj: Obj.smile,
            sub: checkIn.answer == null ? w.dayNumber(checkIn.dueOn.since(visit.visitedOn)) : w.linkPagesSent,
            onPressed: () => context.open('pxCheckin', {'id': visit.id}),
          ),
          if (measure != null)
            KeyItem(
              w.linkPagesLog(measure.id),
              obj: measure.id == 'glucose' ? Obj.glucose : Obj.report,
              onPressed: () => context.sheet<void>((_) => LogSheet(measure, visit)),
            ),
          if (visit.tests.isNotEmpty)
            KeyItem(w.linkPagesTests, obj: Obj.lab, sub: _due(context), onPressed: () => context.sheet<void>(_tests)),
          KeyItem(
            w.linkPagesMyRecord,
            obj: Obj.key,
            sub: w.linkPagesWhoSees,
            onPressed: () => context.open('pxConsent', {'id': visit.id}),
          ),
        ]),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.linkPagesGetApp,
              obj: Obj.mobile,
              sub: w.linkPagesGetAppWhy,
              onPressed: () => context.toast(w.linkPagesNoStoreYet, kind: ToastKind.news),
            ),
          ],
        ),
        const Gap(),
        Words.small(w.linkPagesDoctorGets(shortName(visit.doctor.name)), center: true),
        if (visit.advice != null) ...[const Gap.group(), AdviceNote(visit.advice!.words)],
      ],
    );
  }

  /// "In 3 months", or the day when it is less than a month away.
  String? _due(BuildContext context) {
    final due = visit.testsDueOn, from = visit.visitedOn;
    if (due == null) return null;
    final months = (due.year - from.year) * 12 + due.month - from.month;
    return months > 0 && due.day == from.day ? context.words.linkPagesInMonths(months) : context.say.date(due);
  }

  Widget _tests(BuildContext context) {
    final w = context.words, due = visit.testsDueOn;
    return EmdSheet(
      title: due == null ? w.linkPagesTests : w.linkPagesTestsBy(context.say.date(due)),
      sub: w.linkPagesAnyLab,
      foot: [EmdButton.secondary(w.linkPagesClose, onPressed: context.closeSheet<void>)],
      children: [for (final t in visit.tests) EmdRow(t, obj: Obj.lab)],
    );
  }
}

/// Who signed, and when.
class VisitSigned extends StatelessWidget {
  const VisitSigned(this.visit, {super.key});
  final MyVisit visit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Gap(),
      EmdRow(
        context.words.linkPagesSignedBy(visit.doctor.name),
        lead: EmdAvatar(initialsOf(visit.doctor.name), pic: pictureOf(visit.doctor.name)),
        sub: context.say.date(visit.visitedOn),
      ),
    ],
  );
}
