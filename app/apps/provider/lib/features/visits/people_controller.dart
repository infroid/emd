import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'visits_model.dart';

/// A visit that has been, as the next one who comes reads it.
@immutable
class PastVisit {
  const PastVisit(this.day, this.work, {this.note, this.picture = false});
  final Day day;
  final HomeWork work;
  final String? note;

  /// A picture of the wound was taken.
  final bool picture;
}

/// Somebody whom a nurse on their own looks after.
@immutable
class HomePatient {
  const HomePatient(
    this.id,
    this.name,
    this.age, {
    required this.phone,
    required this.area,
    required this.address,
    required this.why,
    this.km = 0,
    this.allergy,
    this.helper = '',
    this.past = const [],
    this.next,
  });
  final String id, name, phone, area, address, why, helper;
  final int age;
  final double km;
  final String? allergy;

  /// The latest first.
  final List<PastVisit> past;

  /// The day, and the minutes since midnight.
  final (Day, int)? next;

  HomePatient copyWith({List<PastVisit>? past, (Day, int)? next}) => HomePatient(
    id,
    name,
    age,
    phone: phone,
    area: area,
    address: address,
    why: why,
    km: km,
    allergy: allergy,
    helper: helper,
    past: past ?? this.past,
    next: next ?? this.next,
  );

  /// The visit of [at], for the day page.
  HomeVisit visitAt(int at, {required int fee}) => HomeVisit(
    'own-$id-$at',
    name,
    age,
    at: at,
    area: area,
    address: address,
    km: km,
    why: why,
    // what else is done there needs an order of a doctor
    tasks: const [HomeTask(HomeWork.vitals), HomeTask(HomeWork.dressing)],
    allergy: allergy,
    helper: helper,
    fee: fee,
    last: past.firstOrNull?.note,
  );
}

final homePeopleProvider = AsyncNotifierProvider<HomePeople, List<HomePatient>>(HomePeople.new);

class HomePeople extends SampleDesk<List<HomePatient>> {
  @override
  List<HomePatient> empty() => const [];

  @override
  List<HomePatient> filled() => [
    HomePatient(
      'sunita',
      'Sunita Deshmukh',
      52,
      phone: '+91 90000 04417',
      area: 'Erandwane',
      address: 'Flat 3, Gulmohar, Erandwane',
      why: 'Wound on the foot',
      km: 2.4,
      allergy: 'Penicillin',
      helper: 'Nikhil, son',
      past: [
        PastVisit(Day(2026, 6, 10), HomeWork.dressing, note: 'Wound smaller, dry and clean.', picture: true),
        PastVisit(Day(2026, 6, 7), HomeWork.dressing, note: 'Wound the same, a little wet.', picture: true),
      ],
    ),
    HomePatient(
      'vimal',
      'Vimal Shah',
      79,
      phone: '+91 90000 05561',
      area: 'Aundh',
      address: '4 Parihar Chowk, Aundh',
      why: 'Weak, eats little',
      km: 6.1,
      helper: 'Jaya, daughter',
      past: [PastVisit(Day(2026, 6, 9), HomeWork.vitals, note: 'Drank 4 glasses. Asked for a drip.')],
    ),
    HomePatient(
      'shanta',
      'Shanta Kale',
      74,
      phone: '+91 90000 06628',
      area: 'Kothrud',
      address: '12 Mayur Colony, Kothrud',
      why: 'Dressing',
      km: 1.8,
      past: [PastVisit(Day(2026, 6, 5), HomeWork.dressing, note: 'Dry and clean.')],
    ),
  ];

  Future<void> add(HomePatient person) => change((all) => [person, ...all]);

  Future<void> plan(String id, Day day, int at) =>
      change((all) => all.withOne((p) => p.id == id, (p) => p.copyWith(next: (day, at))));

  /// What was done at a home, with the [notes] in words, goes to the person's own page. Nobody there yet: they came by request, and stand here from now on.
  Future<void> wrote(HomeVisit visit, Day day, {required Map<HomeWork, String?> notes}) async {
    await future;
    final done = [
      for (final t in visit.tasks)
        if (t.done) PastVisit(day, t.work, note: notes[t.work], picture: t.picture),
    ];
    await change((all) {
      if (all.any((p) => p.name == visit.name)) {
        return all.withOne((p) => p.name == visit.name, (p) => p.copyWith(past: [...done, ...p.past]));
      }
      return [
        HomePatient(
          visit.id,
          visit.name,
          visit.age,
          phone: '+91 90000 00000',
          area: visit.area,
          address: visit.address,
          why: visit.why,
          km: visit.km,
          allergy: visit.allergy,
          helper: visit.helper,
          past: done,
        ),
        ...all,
      ];
    });
  }
}
