import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/role.dart';
import '../../shared/sample_desk.dart';
import 'visits_model.dart';

export 'visits_model.dart';

extension CarerHere on BuildContext {
  /// Who has this app open.
  HomeCarer get carer => RoleScope.of(this) == StaffRole.homeDoctor ? HomeCarer.doctor : HomeCarer.nurse;

  /// On their own there is a fee to take and nobody who plans the day.
  bool get onOwn => RoleScope.of(this) != StaffRole.homeNurse;
}

/// The homes of today, in the order of the way.
final homeDayProvider = AsyncNotifierProvider.family<HomeDay, List<HomeVisit>, HomeCarer>(HomeDay.new);

class HomeDay extends SampleDesk<List<HomeVisit>> {
  HomeDay(this.carer);
  final HomeCarer carer;

  @override
  List<HomeVisit> empty() => const [];

  @override
  List<HomeVisit> filled() => carer == HomeCarer.doctor ? _doctor : _nurse;

  Future<void> goOn(String id) => change((all) => all.withOne((v) => v.id == id, (v) => v.copyWith(step: v.step.next)));

  /// Nobody at home, or not wanted: the visit ends and says why. Not while nobody knows of a value outside the range.
  Future<void> miss(String id, String why) =>
      change((all) => all.withOne((v) => v.id == id && !v.untold, (v) => v.copyWith(step: HomeStep.done, missed: why)));

  Future<void> _task(String id, bool Function(HomeTask t) isIt, HomeTask Function(HomeTask t) to) =>
      change((all) => all.withOne((v) => v.id == id, (v) => v.copyWith(tasks: v.tasks.withOne(isIt, to))));

  /// A task ends: done, or left out for a reason. Work without the order it needs cannot be done. [off]: what was measured outside the
  /// range. The task stays open until somebody knows of it.
  Future<void> end(
    String id,
    HomeWork work, {
    String? whyNot,
    String? note,
    bool picture = false,
    String? off,
    bool danger = false,
  }) => _task(
    id,
    (t) => t.work == work && (whyNot != null || !t.blocked),
    (t) => t.ended(whyNot: whyNot, note: note, picture: picture, off: off, danger: danger),
  );

  /// What a doctor has said on the phone.
  Future<void> order(String id, HomeWork work, HomeOrder order) =>
      _task(id, (t) => t.work == work && t.blocked, (t) => t.withOrder(order));

  Future<void> told(String id, HomeTold told) => _task(id, (t) => t.untold, (t) => t.withTold(told));

  /// Empty: none known.
  Future<void> allergy(String id, String names) =>
      change((all) => all.withOne((v) => v.id == id, (v) => v.copyWith(allergy: names)));

  /// Finishes a visit. It stays open while a task has neither an end nor a reason.
  Future<void> finish(String id) =>
      change((all) => all.withOne((v) => v.id == id && v.left == 0, (v) => v.copyWith(step: HomeStep.done)));

  Future<void> add(HomeVisit visit) => change((all) => [...all, visit]..sort((a, b) => a.at.compareTo(b.at)));

  static const _doctor = [
    HomeVisit(
      'h-shanta',
      'Shanta Kale',
      74,
      at: 11 * 60,
      area: 'Kothrud',
      address: '12 Mayur Colony, Kothrud',
      km: 1.8,
      why: 'Blood pressure',
      fee: 800,
      step: HomeStep.done,
    ),
    HomeVisit(
      'v-sunita',
      'Sunita Deshmukh',
      52,
      at: 13 * 60 + 30,
      area: 'Erandwane',
      address: 'Flat 3, Gulmohar, Erandwane',
      km: 2.4,
      why: 'Diabetes',
      allergy: 'Penicillin',
      helper: 'Nikhil, son',
      fee: 800,
      last: 'HbA1c 8.1. Feet checked, no wounds.',
    ),
    HomeVisit(
      'v-arjun',
      'Arjun Mehta',
      34,
      at: 15 * 60,
      area: 'Aundh',
      address: '8 Nagras Road, Aundh',
      km: 6.1,
      why: 'Fever',
      helper: 'Rhea, wife',
      fee: 800,
    ),
  ];

  static const _nurse = [
    HomeVisit(
      'h-shanta',
      'Shanta Kale',
      74,
      at: 11 * 60,
      area: 'Kothrud',
      address: '12 Mayur Colony, Kothrud',
      km: 1.8,
      why: 'Dressing',
      tasks: [HomeTask(HomeWork.dressing, done: true)],
      fee: 500,
      step: HomeStep.done,
    ),
    HomeVisit(
      'v-sunita',
      'Sunita Deshmukh',
      52,
      at: 13 * 60 + 30,
      area: 'Erandwane',
      address: 'Flat 3, Gulmohar, Erandwane',
      km: 2.4,
      why: 'Wound on the foot',
      // made up. For a clinician to confirm
      tasks: [
        HomeTask(HomeWork.vitals),
        HomeTask(
          HomeWork.injection,
          order: HomeOrder('Vitamin B12 1000 mcg', 'Into the muscle, once', 'Dr. Meera Nair'),
        ),
        HomeTask(HomeWork.dressing),
      ],
      allergy: 'Penicillin',
      helper: 'Nikhil, son',
      fee: 700,
      last: 'Wound smaller, dry and clean.',
    ),
    HomeVisit(
      'h-vimal',
      'Vimal Shah',
      79,
      at: 15 * 60,
      area: 'Aundh',
      address: '4 Parihar Chowk, Aundh',
      km: 6.1,
      why: 'Weak, eats little',
      tasks: [HomeTask(HomeWork.vitals), HomeTask(HomeWork.drip)],
      helper: 'Jaya, daughter',
      fee: 900,
      last: 'Drank 4 glasses. Asked for a drip.',
    ),
  ];
}
