import 'package:flutter/foundation.dart';

/// What the desk may know of a patient: who it is and when they came. Never why, and never what was found.
@immutable
class Person {
  const Person(
    this.id,
    this.name,
    this.age,
    this.sex,
    this.phone, {
    required this.file,
    this.last,
    this.visits = const [],
  });
  final String id, name, phone, file;
  final int age;

  /// `female` or `male`.
  final String sex;

  /// "12 Nov".
  final String? last;

  /// Day, doctor and whether it was paid.
  final List<(String day, String doctor, int fee)> visits;
}

const people = [
  Person(
    'sushma',
    'Sushma Kadam',
    52,
    'female',
    '90000 04417',
    file: '0207',
    last: '12 Nov',
    visits: [
      ('12 Nov', 'Dr. Arjun Kulkarni', 500),
      ('30 Aug', 'Dr. Arjun Kulkarni', 500),
      ('2 Aug', 'Dr. Neha Sheikh', 700),
    ],
  ),
  Person(
    'rohan',
    'Rohan Kadam',
    24,
    'male',
    '90000 04417',
    file: '0208',
    last: '3 Aug',
    visits: [('3 Aug', 'Dr. Arjun Kulkarni', 500)],
  ),
  Person(
    'sushama',
    'Sushama Kadam',
    52,
    'female',
    '90000 09120',
    file: '0113',
    last: '6 Feb',
    visits: [('6 Feb', 'Dr. Arjun Kulkarni', 500)],
  ),
  Person(
    'meena',
    'Meena Joshi',
    45,
    'female',
    '90000 01288',
    file: '0166',
    last: '5 Jun',
    visits: [('5 Jun', 'Dr. Arjun Kulkarni', 500)],
  ),
];

/// Everybody on one phone number. One phone is often shared by a family.
List<Person> onPhoneNumber(String typed) {
  final digits = typed.replaceAll(RegExp(r'\D'), '');
  return digits.length < 4
      ? const []
      : [
          for (final p in people)
            if (p.phone.replaceAll(' ', '').contains(digits)) p,
        ];
}

Person personOf(String id) => people.firstWhere((p) => p.id == id, orElse: () => people.first);
