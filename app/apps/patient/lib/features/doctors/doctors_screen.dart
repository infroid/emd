import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/next_visit.dart';
import '../../shared/visit_words.dart';
import 'doctors_controller.dart';

/// When is my next visit? And which doctor fits: by a part of the body, by who can be seen first, or by what is due in the person's own records.
class DoctorsScreen extends ConsumerWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: EmdBigHead(w.doctorsTitle),
      children: [
        const _YourVisits(),
        EmdSearch(w.doctorsSearch, onOpen: () => context.open('search', {'scope': SearchKind.doctor.name})),
        const Gap.group(),
        EmdKeys([
          for (final id in const ['cardiology', 'dentistry', 'ophthalmology'])
            KeyItem(
              w.specialityShort(id),
              obj: specialityObj(id),
              say: w.doctorsSayBoth(w.specialityShort(id), w.speciality(id)),
              onPressed: () => context.open('docResults', {'speciality': id}),
            ),
          KeyItem(
            w.doctorsAll,
            obj: Obj.stethoscope,
            say: w.doctorsAllSpecialities,
            onPressed: () => context.open('specialties'),
          ),
        ]),
        AsyncView(
          ref.watch(soonestProvider),
          onRetry: () => askSoonestAgain(ref),
          part: true,
          builder: (_, soonest) => _Soonest(soonest.doctors, all: soonest.all),
        ),
        const _FromRecords(),
      ],
    );
  }
}

/// The next visit, and the way to all of them. Without one the row says what the page of the visits is good for at a clinic.
class _YourVisits extends ConsumerWidget {
  const _YourVisits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, next = ref.watch(nextVisitProvider);
    void all() => context.open('appointments');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.doctorsYourVisits, first: true, action: w.doctorsAll, say: w.doctorsSayAllVisits, onAction: all),
        EmdSlab(
          children: [if (next == null) EmdRow(w.doctorsAtClinic, obj: Obj.scan, onPressed: all) else VisitRow(next)],
        ),
        EmdSection(w.doctorsFind),
      ],
    );
  }
}

/// Three people who can be seen first, each of another speciality.
class _Soonest extends StatelessWidget {
  const _Soonest(this.doctors, {required this.all});
  final List<Doctor> doctors;
  final int all;

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = context.say.now.indiaDay;
    final today = doctors.isNotEmpty && doctors.every((d) => d.nextFreeAt!.indiaDay == now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          today ? w.doctorsAvailableToday : w.doctorsSoonest,
          action: w.doctorsAll,
          say: w.doctorsSayAllOf(all),
          onAction: () => context.open('docResults'),
        ),
        if (doctors.isEmpty)
          EmdNote(w.doctorsNoneSoon, icon: EmdIcons.clock)
        else
          EmdRings(doctors.map((d) => _ring(context, d, today: today)).toList(), size: 90),
      ],
    );
  }

  /// With [today] the heading says the day.
  RingItem _ring(BuildContext context, Doctor d, {required bool today}) {
    final w = context.words, say = context.say, at = d.nextFreeAt!, what = w.specialityShort(d.speciality);
    final fee = say.money(d.fees.first.feePaise);
    return RingItem(
      shortName(d.name),
      obj: pictureOf(d.name) ?? Obj.doctor,
      sub: '$what, $fee\n${today ? say.time(at) : say.dayTime(at)}',
      say: w.doctorsSayRing(d.name, what, fee, say.dayTime(at)),
      onPressed: () => context.open('docProfile', {'id': d.id}),
    );
  }
}

/// Where to look first. A hint to book and no diagnosis. For a clinician to confirm. The page does not stop when it can not be loaded.
class _FromRecords extends ConsumerWidget {
  const _FromRecords();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, hints = ref.watch(specialitySuggestionsProvider).value ?? const [];
    if (hints.isEmpty) return const SizedBox();
    String why(SpecialitySuggestion hint) => switch (hint.reason) {
      SuggestionReason.testDue => w.doctorsTestDue(hint.subject),
      SuggestionReason.followUpDue => w.doctorsFollowUpDue(hint.subject),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.doctorsFromRecords),
        EmdSlab(
          children: [
            for (final hint in hints)
              EmdRow(
                why(hint),
                obj: _picture(hint),
                sub: w.specialityShort(hint.speciality),
                say: w.doctorsSaySuggestion(why(hint), w.speciality(hint.speciality)),
                onPressed: () => context.open('docResults', {'speciality': hint.speciality}),
              ),
          ],
        ),
      ],
    );
  }

  /// A test has the picture of what it measures: HbA1c that of glucose.
  static Obj _picture(SpecialitySuggestion hint) {
    if (hint.reason == SuggestionReason.followUpDue) return specialityObj(hint.speciality);
    final measure = catalogue.where((m) => m.name.en == hint.subject).firstOrNull;
    return measure == null ? Obj.lab : topicObj(measure.topic);
  }
}
