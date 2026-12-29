import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// The parts of Form F that a person has to fill in. The list follows the form under the PCPNDT rules as this project read it. Which
/// version is in force, and how long it is kept, is for a lawyer to confirm.
enum FormGap { relative, address, phone, children, referred, reason, patientSays, doctorSigns }

/// Why the scan is done, as the form lists it. A sample of the list. For a clinician and a lawyer to confirm.
const formReasons = ['dates', 'growth', 'bleeding', 'position', 'water', 'pain'];

/// One Form F. It never holds the sex of the baby, and has no field for it.
@immutable
class FormF {
  const FormF({
    required this.no,
    required this.name,
    required this.age,
    required this.day,
    required this.week,
    required this.doctor,
    this.scanId,
    this.relative = '',
    this.address = '',
    this.phone = '',
    this.sons,
    this.daughters,
    this.referred = '',
    this.reason,
    this.patientSays = false,
    this.signed,
  });
  final int no, age, week;
  final String name, relative, address, phone, referred;
  final Day day;

  /// Who does the scan. Nobody else can sign.
  final String doctor;
  final String? scanId;

  /// Living children. Null: not asked yet.
  final int? sons, daughters;

  /// One of [formReasons].
  final String? reason;

  /// The patient has signed that they do not want to know the sex.
  final bool patientSays;

  /// The day on which the doctor signed. It is never set back to the day of the scan.
  final Day? signed;

  Set<FormGap> get gaps => {
    if (relative.trim().isEmpty) FormGap.relative,
    if (address.trim().isEmpty) FormGap.address,
    if (phone.trim().isEmpty) FormGap.phone,
    if (sons == null || daughters == null) FormGap.children,
    if (referred.trim().isEmpty) FormGap.referred,
    if (reason == null) FormGap.reason,
    if (!patientSays) FormGap.patientSays,
    if (signed == null) FormGap.doctorSigns,
  };
  bool get whole => gaps.isEmpty;

  /// Everything but the signature of the doctor.
  bool get waitsForDoctor => gaps.length == 1 && signed == null;

  FormF copyWith({
    String? relative,
    String? address,
    String? phone,
    int? sons,
    int? daughters,
    String? referred,
    String? reason,
    bool? patientSays,
    Day? signed,
  }) => FormF(
    no: no,
    name: name,
    age: age,
    day: day,
    week: week,
    doctor: doctor,
    scanId: scanId,
    relative: relative ?? this.relative,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    sons: sons ?? this.sons,
    daughters: daughters ?? this.daughters,
    referred: referred ?? this.referred,
    reason: reason ?? this.reason,
    patientSays: patientSays ?? this.patientSays,
    signed: signed ?? this.signed,
  );
}

final formsProvider = AsyncNotifierProvider<FormsKeeper, List<FormF>>(FormsKeeper.new);

class FormsKeeper extends SampleDesk<List<FormF>> {
  static const _me = 'Dr. Mahesh Kadam', _other = 'Dr. Leena Shah';

  static FormF _old(int no, String name, int age, Day day, int week, {String doctor = _me, Day? signed}) => FormF(
    no: no,
    name: name,
    age: age,
    day: day,
    week: week,
    doctor: doctor,
    relative: 'Husband',
    address: 'Pune',
    phone: '+91 90000 00000',
    sons: 0,
    daughters: 0,
    referred: 'Dr. Neha Sheikh',
    reason: 'growth',
    patientSays: true,
    signed: signed,
  );

  @override
  List<FormF> filled() => [
    FormF(
      no: 119,
      name: 'Pooja Deshpande',
      age: 28,
      day: Day(2026, 6, 12),
      week: 20,
      doctor: _me,
      scanId: 's1',
      // from the record: the rest is asked
      address: '5 Shivaji Nagar, Pune',
      phone: '+91 90000 07731',
      referred: 'Dr. Neha Sheikh',
    ),
    _old(118, 'Anjali Sathe', 26, Day(2026, 6, 12), 12, signed: Day(2026, 6, 12)),
    _old(117, 'Ritu Bansal', 31, Day(2026, 6, 11), 20),
    _old(116, 'Farida Khan', 29, Day(2026, 6, 11), 32, doctor: _other),
    _old(115, 'Sneha Pawar', 24, Day(2026, 6, 10), 8, signed: Day(2026, 6, 10)),
    _old(114, 'Asmita Rao', 33, Day(2026, 6, 9), 20, signed: Day(2026, 6, 9)),
  ];
  @override
  List<FormF> empty() => const [];

  Future<void> set(FormF form) => change((all) => all.withOne((f) => f.no == form.no, (_) => form));
}
