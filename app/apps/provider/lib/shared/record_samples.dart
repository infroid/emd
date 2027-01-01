import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';

import 'patient_record.dart';
import 'reports.dart';

PrescribedMedicine _tablet(String name, String strength, PrescribedTime time, [PrescribedFood? food]) =>
    PrescribedMedicine(
      name: name,
      strength: strength,
      amount: 1,
      unit: PrescribedUnit.tablet,
      times: [time],
      food: food,
      ongoing: true,
    );

const _nair = 'Dr. Meera Nair';

/// The patients of the sample. Their signed prescriptions are in `signed_rx.dart`, their allergies in `allergies.dart`, the reports of today
/// in `reports.dart`. Every illness, value and medicine is made up, for a clinician to confirm.
final List<PatientRecord> sampleRecords = [
  PatientRecord(
    'sunita',
    'Sunita Deshmukh',
    52,
    'female',
    phone: '90000 02214',
    about: const ['Diabetes', 'High BP'],
    shares: true,
    followed: const [
      (name: 'BP', value: '142/88', unit: 'mmHg', values: [148, 151, 146, 139, 138, 142], lo: 90, hi: 140, high: true),
      (name: 'HbA1c', value: '7.4', unit: '%', values: [7.2, 7.3, 7.4], lo: 4, hi: 7, high: true),
      (name: 'Weight', value: '68.4', unit: 'kg', values: [70, 69.5, 69, 68.7, 68.4], lo: null, hi: null, high: false),
    ],
    lines: [
      RecordLine(
        Obj.lab,
        'HbA1c, sugar',
        '2 above the range',
        DateTime.utc(2026, 3, 14),
        results: const [LabResult('HbA1c', 7.4, '%', 4, 5.6), LabResult('Fasting sugar', 148, 'mg/dL', 70, 100)],
      ),
      RecordLine(
        Obj.stethoscope,
        'Visit, eyes blurred',
        _nair,
        DateTime.utc(2026, 3, 2),
        note: 'Sent to an eye doctor. No change of medicine.',
      ),
      RecordLine(
        Obj.xray,
        'ECG',
        'No change',
        DateTime.utc(2026, 1, 14),
        note: 'Same as the year before. Signed by Dr. Nair.',
      ),
    ],
  ),
  const PatientRecord(
    'arjun',
    'Arjun Mehta',
    34,
    'male',
    phone: '90000 04417',
    about: ['Asthma'],
    followed: [
      (name: 'Peak flow', value: '410', unit: 'L/min', values: [380, 390, 405, 410], lo: 400, hi: 600, high: false),
    ],
  ),
  PatientRecord(
    'kavya',
    'Kavya Rao',
    8,
    'female',
    phone: '90000 03318',
    last: Day(2026, 5, 8),
    lines: [
      RecordLine(
        Obj.stethoscope,
        'Visit, cold',
        _nair,
        DateTime.utc(2026, 5, 8),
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
    last: Day(2026, 5, 20),
    about: const ['Heart failure', 'High BP'],
    back: Day(2026, 6, 5),
    medicines: [
      _tablet('Furosemide', '40 mg', PrescribedTime.morning),
      _tablet('Ramipril', '5 mg', PrescribedTime.night),
    ],
    followed: const [
      (name: 'Weight', value: '81.6', unit: 'kg', values: [79.8, 80.1, 80.0, 81.6], lo: null, hi: 80.5, high: true),
    ],
    lines: [
      RecordLine(
        Obj.stethoscope,
        'Visit, swollen feet',
        _nair,
        DateTime.utc(2026, 5, 20),
        note: 'Water tablet raised to 40 mg. Weigh every morning.',
      ),
    ],
  ),
  PatientRecord(
    'meena',
    'Meena Joshi',
    45,
    'female',
    phone: '90000 01288',
    last: Day(2026, 6, 5),
    about: const ['Thyroid'],
    medicines: [_tablet('Levothyroxine', '50 mcg', PrescribedTime.morning, PrescribedFood.beforeFood)],
    lines: [
      RecordLine(
        Obj.stethoscope,
        'Visit, thyroid check',
        _nair,
        DateTime.utc(2026, 6, 5),
        note: 'Same dose. A blood test was asked for.',
      ),
    ],
  ),
  // the six who were seen this morning
  for (final (id, name, age, sex, phone, about) in const [
    ('girish', 'Girish Pillai', 58, 'male', '90000 06110', 'High BP'),
    ('noor', 'Noor Siddiqui', 27, 'female', '90000 06121', ''),
    ('peter', 'Peter Lobo', 44, 'male', '90000 06132', ''),
    ('shobha', 'Shobha Kelkar', 63, 'female', '90000 06143', 'High BP'),
    ('dev', 'Dev Malhotra', 31, 'male', '90000 06154', ''),
    ('ila', 'Ila Bose', 49, 'female', '90000 06165', 'Thyroid'),
  ])
    PatientRecord(id, name, age, sex, phone: phone, about: [if (about.isNotEmpty) about]),
];
