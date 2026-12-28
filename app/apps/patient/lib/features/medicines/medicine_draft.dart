import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart' show DayPart;

import 'medicine_forms.dart';

/// The questions of a new medicine, one page each. How much and by which way is asked by itself: without both a dose can not be logged.
enum NewStep { what, strength, amount, when, check }

/// An answer that is not there, or can not be right.
enum Missing { name, form, strength, amount, route, side, times }

/// When a part of the day starts out. It can be changed at once. For a clinician to confirm.
const usualTimes = {DayPart.morning: 8 * 60, DayPart.midday: 13 * 60, DayPart.evening: 18 * 60, DayPart.night: 21 * 60};

/// All answers so far. Going back and forth keeps every one. Nothing about a dose is filled in for the person.
class MedicineDraft {
  MedicineDraft({required Day today}) : startsOn = today;

  MedicineDraft.of(Medicine m)
    : name = m.name,
      form = m.form,
      strength = m.strength ?? '',
      ingredient = m.ingredient ?? '',
      prescriber = m.prescriber?.name ?? '',
      amount = '${m.amountPerDose?.amount ?? ''}',
      unit = m.amountPerDose?.unit ?? unitsOf(m.form).first,
      unknown = m.amountPerDose == null,
      route = m.route,
      side = m.side,
      device = m.device,
      kind = m.schedule?.kind ?? MedicineScheduleKind.timesOfDay,
      times = [for (final t in m.schedule?.times ?? const <MedicineTime>[]) minutesOf(t.at)],
      inHours = (m.schedule?.intervalMinutes ?? 60) % 60 == 0,
      keepOn = m.schedule?.keepOnMinutes,
      food = m.food,
      courseDays = m.courseDays,
      startsOn = m.startsOn,
      notes = m.notes ?? '' {
    if (m.schedule?.intervalMinutes case final minutes?) every = inHours ? minutes ~/ 60 : minutes;
  }

  String name = '', strength = '', ingredient = '', prescriber = '', notes = '';
  MedicineForm? form;

  /// As typed. [unknown]: the person said they do not know it.
  String amount = '';
  bool unknown = false;
  MedicineUnit? unit;
  MedicineRoute? route;
  MedicineSide? side;
  MedicineDevice? device;

  MedicineScheduleKind kind = MedicineScheduleKind.timesOfDay;

  /// Minutes since midnight, in order.
  List<int> times = const [];
  int every = 6;
  bool inHours = true;
  int? keepOn;

  FoodTiming? food;

  /// Null: ongoing.
  int? courseDays;
  Day? startsOn;

  num left = 30, alertAt = 7;

  /// The amount as a number above 0. Null when it is not one.
  num? get amountValue {
    final n = num.tryParse(amount.trim().replaceAll(',', '.'));
    return n != null && n.isFinite && n > 0 ? n : null;
  }

  MedicineQuantity? get perDose => switch ((amountValue, unit)) {
    (final n?, final unit?) when !unknown => MedicineQuantity(amount: n, unit: unit),
    _ => null,
  };

  int get everyMinutes => inHours ? every * 60 : every;

  /// Another form is measured and taken in another way, so those answers go.
  void pickForm(MedicineForm picked) {
    if (picked == form) return;
    form = picked;
    unit = unitsOf(picked).first;
    device = null;
    pickRoute(routesOf(picked).length == 1 ? routesOf(picked).first : null);
  }

  void pickRoute(MedicineRoute? picked) {
    if (picked != route) side = null;
    route = picked;
  }

  /// Takes a part of the day in or out, with every time in it.
  void togglePart(DayPart part) {
    final rest = [...times.where((t) => DayPart.of(t) != part)];
    times = rest.length < times.length ? rest : ([...times, usualTimes[part]!]..sort());
  }

  void moveTime(int from, int to) => times = {...times.where((t) => t != from), to}.toList()..sort();

  /// What stops [step], in the order of the page.
  List<Missing> missingIn(NewStep step) => switch (step) {
    NewStep.what => [if (name.trim().isEmpty) Missing.name, if (form == null) Missing.form],
    // the same rule as on the server: a number and a unit
    NewStep.strength => [if (!RegExp(r'\d.*[a-zA-Z%]').hasMatch(strength)) Missing.strength],
    NewStep.amount when unknown => const [],
    NewStep.amount => [
      if (amountValue == null) Missing.amount,
      if (route == null) Missing.route,
      if (hasSides(route) && side == null) Missing.side,
    ],
    NewStep.when => [if (kind == MedicineScheduleKind.timesOfDay && times.isEmpty) Missing.times],
    NewStep.check => const [],
  };

  MedicineInput get input => MedicineInput(
    name: name.trim(),
    form: form!,
    strength: strength.trim(),
    ingredient: _orNull(ingredient),
    amountPerDose: perDose,
    route: route,
    side: side,
    device: device,
    schedule: MedicineSchedule(
      kind: kind,
      times: kind != MedicineScheduleKind.timesOfDay
          ? null
          : [
              for (final t in times)
                MedicineTime(partOfDay: MedicinePartOfDay.values.byName(DayPart.of(t).name), at: hhmm(t)),
            ],
      intervalMinutes: kind == MedicineScheduleKind.interval ? everyMinutes : null,
      keepOnMinutes: kind == MedicineScheduleKind.interval ? keepOn : null,
    ),
    food: food,
    startsOn: startsOn,
    courseDays: courseDays,
    prescriber: _orNull(prescriber) == null ? null : MedicinePrescriber(name: prescriber.trim()),
    notes: _orNull(notes),
  );

  static String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();
}

/// The allergies a medicine may touch. Only names can be compared here, so finding none proves nothing. The names that belong together are
/// for a clinician to confirm.
List<String> clashesOf(MedicineDraft draft, List<String> allergies) {
  final typed = '${draft.name} ${draft.ingredient}'.toLowerCase();
  if (typed.trim().isEmpty) return const [];
  return [
    for (final allergy in allergies)
      if (allergy.trim().toLowerCase() case final a when a.isNotEmpty && (typed.contains(a) || _sameFamily(a, typed)))
        allergy.trim(),
  ];
}

final _penicillins = RegExp('cillin|augmentin|amoxyclav|co-amoxiclav');
bool _sameFamily(String allergy, String typed) => allergy.contains('penicillin') && _penicillins.hasMatch(typed);
