import 'package:emd_data/emd_data.dart';

import 'allergies.dart';
import 'signed_rx.dart';
import 'vitals.dart';

const _nair = 'Dr. Meera Nair', _number = 'MMC-2011/XXXX', _clinic = 'Nair Family Clinic';

/// What was signed before this moment of the sample day. Every diagnosis and medicine is made up, for a clinician to confirm.
final List<SignedRx> signedSamples = [
  SignedRx(
    'rx-sunita',
    'sunita',
    'Sunita Deshmukh',
    age: 52,
    sex: PatientSex.female,
    doctor: _nair,
    registration: _number,
    clinic: _clinic,
    allergies: const PatientAllergies(status: AllergyStatus.known, names: ['penicillin']),
    vitals: const {Vital.upper: 142, Vital.lower: 88, Vital.weight: 68.4},
    complaint: 'BP check',
    openedByPharmacy: DateTime.utc(2026, 5, 22, 12, 35),
    versions: [
      RxVersion(
        1,
        DateTime.utc(2026, 5, 22, 7, 42),
        medicines: const [
          PrescribedMedicine(
            name: 'Metformin',
            strength: '500 mg',
            amount: 1,
            unit: PrescribedUnit.tablet,
            times: [PrescribedTime.morning],
            food: PrescribedFood.afterFood,
            ongoing: true,
          ),
          PrescribedMedicine(
            name: 'Telmisartan',
            strength: '40 mg',
            amount: 1,
            unit: PrescribedUnit.tablet,
            times: [PrescribedTime.morning],
            ongoing: true,
          ),
        ],
        diagnoses: const [
          VisitDiagnosis(name: 'Type 2 diabetes', suspected: false),
          VisitDiagnosis(name: 'Hypertension', suspected: false),
        ],
        nextVisitInDays: 21,
      ),
    ],
  ),
  SignedRx(
    'rx-arjun',
    'arjun',
    'Arjun Mehta',
    age: 34,
    sex: PatientSex.male,
    doctor: _nair,
    registration: _number,
    clinic: _clinic,
    allergies: allergiesNotAsked,
    vitals: const {Vital.oxygen: 97, Vital.pulse: 84},
    complaint: 'Cough at night',
    versions: [
      RxVersion(
        1,
        DateTime.utc(2026, 6, 3, 6, 20),
        medicines: const [
          PrescribedMedicine(
            name: 'Budesonide inhaler',
            strength: '200 mcg',
            amount: 2,
            unit: PrescribedUnit.puff,
            times: [PrescribedTime.morning, PrescribedTime.night],
            ongoing: true,
          ),
        ],
        diagnoses: const [VisitDiagnosis(name: 'Asthma', suspected: false)],
        advice: 'Rinse the mouth after the inhaler',
      ),
    ],
  ),
  SignedRx(
    'rx-arjun-fever',
    'arjun',
    'Arjun Mehta',
    age: 34,
    sex: PatientSex.male,
    doctor: _nair,
    registration: _number,
    clinic: _clinic,
    allergies: allergiesNotAsked,
    vitals: const {Vital.heat: 38.9, Vital.oxygen: 98},
    complaint: 'Fever',
    versions: [
      RxVersion(
        1,
        DateTime.utc(2026, 6, 9, 5, 50),
        medicines: const [
          PrescribedMedicine(
            name: 'Paracetamol',
            strength: '650 mg',
            amount: 1,
            unit: PrescribedUnit.tablet,
            times: [PrescribedTime.morning, PrescribedTime.midday, PrescribedTime.night],
            food: PrescribedFood.afterFood,
            days: 5,
            ongoing: false,
          ),
          PrescribedMedicine(
            name: 'ORS',
            strength: '21 g',
            days: 3,
            ongoing: false,
            instructions: 'As written on the packet',
          ),
        ],
        diagnoses: const [VisitDiagnosis(name: 'Fever', suspected: false)],
        nextVisitInDays: 2,
      ),
    ],
  ),
  _today('girish', 'Girish Pillai', 58, PatientSex.male, 210, 'Hypertension', 'Amlodipine', '5 mg'),
  _today('noor', 'Noor Siddiqui', 27, PatientSex.female, 245, 'Hay fever', 'Cetirizine', '10 mg', days: 7),
  _today('peter', 'Peter Lobo', 44, PatientSex.male, 280, 'Acid reflux', 'Pantoprazole', '40 mg', days: 14),
  _today('shobha', 'Shobha Kelkar', 63, PatientSex.female, 320, 'Hypertension', 'Telmisartan', '40 mg'),
  _today('dev', 'Dev Malhotra', 31, PatientSex.male, 355, 'Back pain', 'Paracetamol', '650 mg', days: 3),
  _today('ila', 'Ila Bose', 49, PatientSex.female, 400, 'Hypothyroidism', 'Levothyroxine', '75 mcg'),
];

/// Somebody who was seen this morning, [minute] after midnight in world time.
SignedRx _today(
  String id,
  String name,
  int age,
  PatientSex sex,
  int minute,
  String diagnosis,
  String medicine,
  String strength, {
  int? days,
}) => SignedRx(
  'rx-$id',
  id,
  name,
  age: age,
  sex: sex,
  doctor: _nair,
  registration: _number,
  clinic: _clinic,
  allergies: noAllergyKnown,
  versions: [
    RxVersion(
      1,
      DateTime.utc(2026, 6, 12).add(Duration(minutes: minute)),
      medicines: [
        PrescribedMedicine(
          name: medicine,
          strength: strength,
          amount: 1,
          unit: PrescribedUnit.tablet,
          times: const [PrescribedTime.morning],
          days: days,
          ongoing: days == null,
        ),
      ],
      diagnoses: [VisitDiagnosis(name: diagnosis, suspected: false)],
    ),
  ],
);
