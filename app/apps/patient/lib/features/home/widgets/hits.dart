import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/things.dart';
import '../../../shared/warning_words.dart';

/// What was found, a few of each kind. "All 12" narrows the search to one kind, "Search everywhere" widens it again.
class Hits extends ConsumerWidget {
  const Hits(this.found, {super.key, required this.text, required this.kind, required this.onKind});
  final SearchResults found;
  final String text;
  final SearchKind? kind;
  final ValueChanged<SearchKind?> onKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, inApp = kind == null ? _inApp(context) : const <EmdRow>[];
    if (found.groups.isEmpty && inApp.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // who types danger reads what to do above, not that there is nothing
          if (warningIn(text) == null)
            EmdEmpty(
              w.homeNothingFor(text),
              icon: EmdIcons.search,
              action: kind == null ? null : w.homeSearchEverywhere,
              onAction: () => onKind(null),
            ),
          const Gap.group(),
          const Browse(),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, g) in found.groups.indexed) ...[_head(context, g, first: i == 0), _group(context, ref, g)],
        if (inApp.isNotEmpty) ...[EmdSection(w.homeInApp), EmdSlab(children: inApp)],
      ],
    );
  }

  Widget _head(BuildContext context, SearchGroup g, {required bool first}) {
    final w = context.words, narrow = kind != null, more = !narrow && g.total > g.hits.length;
    return EmdSection(
      w.homeKind(g.kind.name),
      action: more ? w.homeAllOf(g.total) : (narrow && first ? w.homeSearchEverywhere : null),
      onAction: () => onKind(narrow ? null : g.kind),
    );
  }

  Widget _group(BuildContext context, WidgetRef ref, SearchGroup g) => EmdSlab(
    children: [
      for (final hit in g.hits)
        _HitRow(
          hit,
          onPressed: () {
            ref.read(phoneSettingsProvider.notifier).searchedFor(text);
            context.openThing(hit.thing);
          },
        ),
    ],
  );

  /// The pages people ask for by name, with other words for the same thing.
  static List<(String, Obj, String, String)> _pages(AppWords w) => [
    (w.homeHealth, Obj.heartmonitor, 'track', ''),
    (w.visitsAppointments, Obj.calendar, 'appointments', w.homeAlsoVisits),
    (w.visitsCheckIn, Obj.scan, 'abhaScan', ''),
    (w.visitsClinicCode, Obj.prescription, 'code', ''),
    (w.medicinesTitle, Obj.pillbottle, 'rx', ''),
    (w.pharmacyTitle, Obj.shop, 'pharmacy', w.homeAlsoPharmacy),
    (w.remindersTitle, Obj.clock, 'reminders', w.homeAlsoReminders),
    (w.homeMealPlan, Obj.calorie, 'dietSheet', ''),
    (w.trackWeek, Obj.calendar, 'weekly', ''),
    (w.homeBodyMap, Obj.mannequin, 'anatomy', ''),
    (w.recordsAdd, Obj.camera, 'upload', w.homeAlsoAdd),
    (w.emergencyTitle, Obj.ambulance, 'sos', 'SOS'),
    (w.emergencyContactsTitle, Obj.phone, 'contacts', ''),
    (w.profileMedicalId, Obj.idcard, 'medical', ''),
    (w.profileAbha, Obj.abha, 'abhaHub', ''),
    (w.insuranceTitle, Obj.insurance, 'insurance', w.homeAlsoInsurance),
    (w.familyTitle, Obj.people, 'family', ''),
    (w.privacyTitle, Obj.lock, 'privacy', w.homeAlsoPrivacy),
    (w.profileLanguage, Obj.letter, 'language', ''),
    (w.helpTitle, Obj.info, 'helpCenter', ''),
  ];

  /// Pages and readings are on the phone, so the server does not find them.
  List<EmdRow> _inApp(BuildContext context) {
    final w = context.words, asked = text.toLowerCase();
    bool fits(String name) => name.toLowerCase().contains(asked);
    return [
      for (final (name, obj, page, also) in _pages(w))
        if (fits(name) || (asked.length > 2 && fits(also))) EmdRow(name, obj: obj, onPressed: () => context.open(page)),
      for (final m in catalogue)
        if (fits(m.name.en) || fits(m.name.hi))
          EmdRow(context.nameOf(m), obj: topicObj(m.topic), onPressed: () => context.open('measure', {'id': m.id})),
    ].take(4).toList();
  }
}

/// A second line only where it helps to tell things apart: who, when, or why it is here.
class _HitRow extends ConsumerWidget {
  const _HitRow(this.hit, {required this.onPressed});
  final SearchHit hit;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, name = hit.thing.name ?? '', id = hit.thing.id;
    return switch (hit.thing.kind) {
      ThingKind.doctor => EmdRow(
        name,
        sub: hit.speciality == null ? hit.who : w.specialityPlain(hit.speciality!),
        lead: EmdAvatar(initialsOf(name), pic: pictureOf(name)),
        onPressed: onPressed,
      ),
      ThingKind.speciality => EmdRow(
        w.speciality(id),
        sub: w.specialityPlain(id) == w.speciality(id) ? null : w.specialityPlain(id),
        obj: specialityObj(id),
        onPressed: onPressed,
      ),
      ThingKind.bodyPart => EmdRow(
        w.bodyPart(BodyPartId.fromJson(id).name),
        obj: bodyPartObj(BodyPartId.fromJson(id)),
        onPressed: onPressed,
      ),
      ThingKind.medicine => EmdRow(
        name,
        obj: hit.form == null ? Obj.pillbottle : medicineObj(MedicineForm.fromJson(hit.form)),
        sub: _inUse(ref) ? null : w.homeNotTaking,
        onPressed: onPressed,
      ),
      _ => EmdRow(
        name,
        sub: hit.who ?? (hit.date == null ? null : context.say.date(hit.date!)),
        obj: hit.recordKind == RecordKind.prescription ? Obj.pillbottle : Obj.lab,
        onPressed: onPressed,
      ),
    };
  }

  bool _inUse(WidgetRef ref) =>
      ref.watch(medicinesProvider).value?.any((m) => m.id == hit.thing.id && m.status == MedicineStatus.active) ?? true;
}

/// The ways in without words: six things people look for most.
class Browse extends StatelessWidget {
  const Browse({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdKeys.big([
      KeyItem(w.homeDoctors, obj: Obj.stethoscope, onPressed: () => context.open('specialties')),
      KeyItem(w.homeMedicines, obj: Obj.pillbottle, onPressed: () => context.open('rx')),
      KeyItem(w.homeHealth, obj: Obj.heartmonitor, onPressed: () => context.open('track')),
      KeyItem(w.homeBodyMap, obj: Obj.mannequin, onPressed: () => context.open('anatomy')),
      KeyItem(w.homeAddRecord, say: w.homeSayAddRecord, obj: Obj.camera, onPressed: () => context.open('upload')),
      KeyItem(w.homeCheckIn, say: w.homeSayCheckIn, obj: Obj.scan, onPressed: () => context.open('abhaScan')),
    ]);
  }
}
