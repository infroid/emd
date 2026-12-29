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

  /// Nobody at home, or not wanted: the visit ends and says why.
  Future<void> miss(String id, String why) =>
      change((all) => all.withOne((v) => v.id == id, (v) => v.copyWith(step: HomeStep.done, missed: why)));

  /// A task ends: done, or left out for a reason. Work without the order it needs cannot be done.
  Future<void> end(String id, HomeWork work, {String? whyNot, String? note, bool picture = false}) => change(
    (all) => all.withOne(
      (v) => v.id == id,
      (v) => v.copyWith(
        tasks: v.tasks.withOne(
          (t) => t.work == work && (whyNot != null || !t.blocked),
          (t) => t.ended(whyNot: whyNot, note: note, picture: picture),
        ),
      ),
    ),
  );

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

/// Who asks for a visit today.
final homeAsksProvider = AsyncNotifierProvider.family<HomeAsks, List<HomeAsk>, HomeCarer>(HomeAsks.new);

class HomeAsks extends SampleDesk<List<HomeAsk>> {
  HomeAsks(this.carer);
  final HomeCarer carer;

  @override
  List<HomeAsk> empty() => const [];

  @override
  List<HomeAsk> filled() => carer == HomeCarer.doctor ? _doctor : _nurse;

  /// Yes: the visit stands in the day, now with its name and address.
  Future<void> take(HomeAsk ask) async {
    await ref.read(homeDayProvider(carer).future);
    await ref.read(homeDayProvider(carer).notifier).add(ask.visit);
    state = AsyncData([...state.requireValue]..removeWhere((a) => a.id == ask.id));
  }

  Future<void> pass(HomeAsk ask) => change((all) => [...all]..removeWhere((a) => a.id == ask.id));

  static const _doctor = [
    HomeAsk(
      HomeVisit(
        'v-kavya',
        'Kavya Rao',
        8,
        at: 16 * 60 + 30,
        area: 'Baner',
        address: '21 Pallod Farms, Baner',
        km: 5.2,
        why: 'Cough',
        helper: 'Divya, mother',
        fee: 800,
      ),
      work: HomeWork.check,
      female: true,
    ),
    HomeAsk(
      HomeVisit(
        'v-rohit',
        'Rohit Joshi',
        61,
        at: 18 * 60,
        area: 'Erandwane',
        address: 'Flat 7, Kamal Residency, Erandwane',
        km: 2.4,
        why: 'Blood pressure',
        helper: 'Anil, son',
        fee: 800,
      ),
      work: HomeWork.check,
      female: false,
    ),
  ];

  static const _nurse = [
    HomeAsk(
      HomeVisit(
        'h-rohit',
        'Rohit Joshi',
        61,
        at: 16 * 60 + 30,
        area: 'Erandwane',
        address: 'Flat 7, Kamal Residency, Erandwane',
        km: 2.6,
        why: 'After a knee operation',
        tasks: [HomeTask(HomeWork.vitals), HomeTask(HomeWork.dressing)],
        helper: 'Anil, son',
        fee: 500,
      ),
      work: HomeWork.dressing,
      female: false,
    ),
    HomeAsk(
      HomeVisit(
        'h-arjun',
        'Arjun Mehta',
        34,
        at: 18 * 60,
        area: 'Aundh',
        address: '8 Nagras Road, Aundh',
        km: 6.1,
        why: 'Vitamin injection',
        tasks: [HomeTask(HomeWork.injection)],
        helper: 'Rhea, wife',
        fee: 400,
      ),
      work: HomeWork.injection,
      female: false,
    ),
  ];
}
