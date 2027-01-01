import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'visits_controller.dart';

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
