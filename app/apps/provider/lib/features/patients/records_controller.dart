import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/person_fields.dart';
import '../../shared/reports.dart';
import '../../shared/sample_desk.dart';

/// One number that is followed over time, with the values of the last visits.
typedef Followed = ({String name, String value, String unit, List<double> values, double? lo, double? hi, bool high});

/// Something that happened: a visit, a report, a stay. It opens the signed prescription [rx], the values [results] or the words [note].
@immutable
class RecordLine {
  const RecordLine(this.obj, this.title, this.sub, this.when, {this.rx, this.results = const [], this.note});
  final Obj obj;
  final String title, sub, when;
  final String? rx, note;
  final List<LabResult> results;
}

/// A patient of this doctor, as the clinic knows them.
@immutable
class PatientRecord {
  const PatientRecord(
    this.id,
    this.name,
    this.age,
    this.sex, {
    required this.phone,
    required this.last,
    this.about = const [],
    this.allergies = _none,
    this.medicines = const [],
    this.followed = const [],
    this.lines = const [],
    this.back,
    this.lateBack = false,
    this.shares = false,
  });
  final String id, name, sex, phone;

  /// Null: never here before.
  final String? last;
  final int age;

  /// Written down by a doctor, never guessed.
  final List<String> about;

  final PatientAllergies allergies;
  final List<(String name, String how)> medicines;
  final List<Followed> followed;
  final List<RecordLine> lines;

  /// When they should come back, and whether that day has passed.
  final String? back;
  final bool lateBack;

  /// Shares the page they track themselves.
  final bool shares;
  bool get isChild => age < 18;

  /// By name, by any part of the phone number, or by illness.
  bool answersTo(String typed) {
    final text = typed.trim().toLowerCase(), digits = text.replaceAll(RegExp(r'[\s+-]'), '');
    if (text.isEmpty) return true;
    if (RegExp(r'^\d+$').hasMatch(digits)) return phone.replaceAll(' ', '').contains(digits);
    return [name, ...about].any((t) => t.toLowerCase().contains(text));
  }

  PatientRecord withAllergies(PatientAllergies now) => PatientRecord(
    id,
    name,
    age,
    sex,
    phone: phone,
    last: last,
    about: about,
    allergies: now,
    medicines: medicines,
    followed: followed,
    lines: lines,
    back: back,
    lateBack: lateBack,
    shares: shares,
  );
}

const _none = PatientAllergies(status: AllergyStatus.noneKnown, names: []);
const _notAsked = PatientAllergies(status: AllergyStatus.notAsked, names: []);

final recordsProvider = AsyncNotifierProvider<RecordsKeeper, List<PatientRecord>>(RecordsKeeper.new);

class RecordsKeeper extends SampleDesk<List<PatientRecord>> {
  @override
  List<PatientRecord> filled() => const [
    PatientRecord(
      'sunita',
      'Sunita Deshmukh',
      52,
      'female',
      phone: '90000 02214',
      last: '22 May',
      about: ['Diabetes', 'High BP'],
      allergies: PatientAllergies(status: AllergyStatus.known, names: ['penicillin']),
      back: '12 Jun',
      shares: true,
      medicines: [('Telmisartan 40 mg', '1 in the morning'), ('Metformin 500 mg', '1 after breakfast')],
      followed: [
        (
          name: 'BP',
          value: '142/88',
          unit: 'mmHg',
          values: [148, 151, 146, 139, 138, 142],
          lo: 90,
          hi: 140,
          high: true,
        ),
        (name: 'HbA1c', value: '8.1', unit: '%', values: [7.2, 7.3, 7.4, 8.1], lo: 4, hi: 7, high: true),
        (
          name: 'Weight',
          value: '68.4',
          unit: 'kg',
          values: [70, 69.5, 69, 68.7, 68.4],
          lo: null,
          hi: null,
          high: false,
        ),
      ],
      lines: [
        RecordLine(Obj.stethoscope, 'Visit, BP check', 'Dr. Meera Nair', '22 May', rx: 'rx-sunita'),
        RecordLine(
          Obj.lab,
          'HbA1c, sugar',
          '2 above the range',
          '14 Mar',
          results: [LabResult('HbA1c', 7.4, '%', 4, 5.6), LabResult('Fasting sugar', 148, 'mg/dL', 70, 100)],
        ),
        RecordLine(
          Obj.stethoscope,
          'Visit, eyes blurred',
          'Dr. Meera Nair',
          '2 Mar',
          note: 'Sent to an eye doctor. No change of medicine.',
        ),
        RecordLine(Obj.xray, 'ECG', 'No change', '14 Jan', note: 'Same as the year before. Signed by Dr. Nair.'),
      ],
    ),
    PatientRecord(
      'arjun',
      'Arjun Mehta',
      34,
      'male',
      phone: '90000 04417',
      last: '3 Jun',
      about: ['Asthma'],
      allergies: _notAsked,
      back: '1 Jun',
      lateBack: true,
      medicines: [('Budesonide inhaler', '2 puffs, morning and night')],
      followed: [
        (name: 'Peak flow', value: '410', unit: 'L/min', values: [380, 390, 405, 410], lo: 400, hi: 600, high: false),
      ],
      lines: [RecordLine(Obj.stethoscope, 'Visit, cough at night', 'Dr. Meera Nair', '3 Jun', rx: 'rx-arjun')],
    ),
    PatientRecord(
      'kavya',
      'Kavya Rao',
      8,
      'female',
      phone: '90000 03318',
      last: '8 May',
      lines: [
        RecordLine(
          Obj.stethoscope,
          'Visit, cold',
          'Dr. Meera Nair',
          '8 May',
          note: 'Rest and fluids. No medicine was given.',
        ),
      ],
    ),
    PatientRecord(
      'rohit',
      'Rohit Joshi',
      61,
      'male',
      phone: '90000 05561',
      last: '20 May',
      about: ['Heart failure', 'High BP'],
      back: '5 Jun',
      lateBack: true,
      medicines: [('Furosemide 40 mg', '1 in the morning'), ('Ramipril 5 mg', '1 at night')],
      followed: [
        (name: 'Weight', value: '81.6', unit: 'kg', values: [79.8, 80.1, 80.0, 81.6], lo: null, hi: 80.5, high: true),
      ],
      lines: [
        RecordLine(
          Obj.stethoscope,
          'Visit, swollen feet',
          'Dr. Meera Nair',
          '20 May',
          note: 'Water tablet raised to 40 mg. Weigh every morning.',
        ),
      ],
    ),
    PatientRecord(
      'meena',
      'Meena Joshi',
      45,
      'female',
      phone: '90000 01180',
      last: '5 Jun',
      about: ['Thyroid'],
      medicines: [('Levothyroxine 50 mcg', '1 before breakfast')],
      lines: [
        RecordLine(
          Obj.stethoscope,
          'Visit, thyroid check',
          'Dr. Meera Nair',
          '5 Jun',
          note: 'Same dose. A blood test was asked for.',
        ),
      ],
    ),
  ];
  @override
  List<PatientRecord> empty() => const [];

  /// Somebody who was never here. Nothing was asked yet, and the file says so.
  Future<void> add(NewPerson p) => change(
    (all) => [
      PatientRecord(
        'new-${p.digits}',
        p.name.trim(),
        p.years!,
        p.sex!,
        phone: p.phone.trim(),
        last: null,
        allergies: _notAsked,
      ),
      ...all,
    ],
  );

  Future<void> setAllergies(String id, PatientAllergies now) =>
      change((all) => all.withOne((p) => p.id == id, (p) => p.withAllergies(now)));
}
