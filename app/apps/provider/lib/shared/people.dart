import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';
import 'without_internet.dart';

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
    this.guardian = '',
    this.last,
    this.visits = const [],
  });
  final String id, name, phone, file;
  final int age;

  /// `female`, `male` or `other`.
  final String sex;

  /// Who comes with a child.
  final String guardian;

  /// "12 Nov".
  final String? last;

  /// Day, doctor and whether it was paid.
  final List<(String day, String doctor, int fee)> visits;
  bool get isChild => age < 18;

  Person withPhone(String phone) =>
      Person(id, name, age, sex, phone, file: file, guardian: guardian, last: last, visits: visits);
}

String _digits(String words) => words.replaceAll(RegExp(r'\D'), '');

/// The server writes `pt-` before the id of a person. Everywhere in this app a patient is this one id, never a name or a phone number.
String? personOf(String? patientId) => patientId?.replaceFirst(RegExp('^pt-'), '');
String patientIdOf(String person) => 'pt-$person';

extension FindPeople on List<Person> {
  /// Everybody on one phone number. One phone is often shared by a family.
  List<Person> onNumber(String typed) => _digits(typed).length < 4
      ? const []
      : [
          for (final p in this)
            if (_digits(p.phone).contains(_digits(typed))) p,
        ];

  /// By a part of the name, the phone number or the file.
  List<Person> matching(String typed) {
    final words = typed.trim().toLowerCase();
    if (words.length < 2) return const [];
    return {
      for (final p in this)
        if (p.name.toLowerCase().contains(words) || p.file == words) p,
      ...onNumber(typed),
    }.toList();
  }

  Person? named(String name) => where((p) => p.name == name).firstOrNull;
}

final peopleProvider = AsyncNotifierProvider<PeopleKeeper, List<Person>>(PeopleKeeper.new);

class PeopleKeeper extends SampleDesk<List<Person>> with OnDevice {
  static const _arjun = 'Dr. Arjun Kulkarni', _neha = 'Dr. Neha Sheikh', _priya = 'Dr. Priya Joseph';

  static Person _of(
    String id,
    String name,
    int age,
    String sex,
    String phone,
    String file,
    String last,
    String doctor,
  ) =>
      Person(id, name, age, sex, phone, file: file, last: last, visits: [(last, doctor, doctor == _priya ? 600 : 500)]);

  @override
  List<Person> filled() => [
    const Person(
      'sushma',
      'Sushma Kadam',
      52,
      'female',
      '90000 04417',
      file: '0207',
      last: '12 Nov',
      visits: [('12 Nov', _arjun, 500), ('30 Aug', _arjun, 500), ('2 Aug', _neha, 500)],
    ),
    _of('rohan', 'Rohan Kadam', 24, 'male', '90000 04417', '0208', '3 Aug', _arjun),
    _of('sushama', 'Sushama Kadam', 52, 'female', '90000 09120', '0113', '6 Feb', _arjun),
    _of('meena', 'Meena Joshi', 45, 'female', '90000 01288', '0166', '5 Jun', _arjun),
    _of('vikas', 'Vikas Shinde', 38, 'male', '90000 01175', '0171', '2 Mar', _arjun),
    _of('lata', 'Lata Pawar', 67, 'female', '90000 05520', '0098', '14 May', _arjun),
    const Person('farhan', 'Farhan Qureshi', 29, 'male', '90000 06642', file: '0311'),
    _of('neha', 'Neha Kale', 33, 'female', '90000 02231', '0240', '1 Jun', _neha),
    _of('sameer', 'Sameer Gaikwad', 41, 'male', '90000 07754', '0255', '19 Apr', _neha),
    _of('anita', 'Anita Bhosale', 47, 'female', '90000 03390', '0129', '28 May', _neha),
    _of('ramesh', 'Ramesh Thorat', 58, 'male', '90000 02275', '0087', '9 Jun', _arjun),
    _of('usha', 'Usha Naik', 62, 'female', '90000 05561', '0091', '12 May', _arjun),
    _child('aarohi', 'Aarohi Patil', 6, 'female', '90000 04188', '0301', '20 May', 'Smita Patil'),
    _child('kabir', 'Kabir Sawant', 4, 'male', '90000 04921', '0304', '2 Apr', 'Rohit Sawant'),
    _child('ishaan', 'Ishaan Rao', 9, 'male', '90000 05307', '0309', '11 Jan', 'Divya Rao'),
    _child('tara', 'Tara Mane', 7, 'female', '90000 08842', '0288', '30 May', 'Leela Mane'),
  ];

  static Person _child(
    String id,
    String name,
    int age,
    String sex,
    String phone,
    String file,
    String last,
    String who,
  ) => Person(id, name, age, sex, phone, file: file, guardian: who, last: last, visits: [(last, _priya, 600)]);

  @override
  List<Person> empty() => const [];

  /// Somebody new, or the same one when name, age and number are there already. It answers with the person that is kept.
  Future<Person> add(String name, int age, String sex, String phone, {String guardian = ''}) async {
    final all = await future;
    bool isSame(Person p) => p.name == name && p.age == age && p.sex == sex && _digits(p.phone) == _digits(phone);
    if (all.where(isSame).firstOrNull case final same?) return same;
    final file = '${312 + all.length}'.padLeft(4, '0');
    final who = Person('p$file', name, age, sex, phone, file: file, guardian: guardian);
    await write((all) => [...all, who]);
    return who;
  }

  Future<void> newNumber(String id, String phone) =>
      write(waits: 'number $id', (all) => all.withOne((p) => p.id == id, (p) => p.withPhone(phone)));
}
