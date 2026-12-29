import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'visits_model.dart';

/// Where and when somebody on their own comes to a home, and for how much. Kept in memory until there is a server.
@immutable
class HomeArea {
  const HomeArea({
    this.taking = true,
    this.days = const {1, 2, 3, 4, 5, 6},
    this.km = 6,
    this.from = 9 * 60,
    this.to = 19 * 60,
    this.fee = 500,
  });
  final bool taking;

  /// 1 is Monday.
  final Set<int> days;
  final int km, from, to, fee;

  HomeArea copyWith({bool? taking, Set<int>? days, int? km, int? from, int? to, int? fee}) => HomeArea(
    taking: taking ?? this.taking,
    days: days ?? this.days,
    km: km ?? this.km,
    from: from ?? this.from,
    to: to ?? this.to,
    fee: fee ?? this.fee,
  );
}

final homeAreaProvider = NotifierProvider<HomeAreaKeeper, HomeArea>(HomeAreaKeeper.new);

class HomeAreaKeeper extends Notifier<HomeArea> {
  @override
  HomeArea build() => const HomeArea();
  void set(HomeArea to) => state = to;
}

/// What somebody on their own earned, and who still owes.
@immutable
class HomeMoney {
  const HomeMoney({required this.weeks, required this.due});

  /// In rupees, the last one is this week.
  final List<int> weeks;
  final List<HomeDue> due;

  int get month => weeks.fold(0, (a, b) => a + b);
}

@immutable
class HomeDue {
  const HomeDue(this.name, this.day, this.sum, {this.asked = false});
  final String name;

  /// How many days ago the visit was.
  final int day, sum;
  final bool asked;
}

final homeMoneyProvider = AsyncNotifierProvider.family<HomeMoneyDesk, HomeMoney, HomeCarer>(HomeMoneyDesk.new);

class HomeMoneyDesk extends SampleDesk<HomeMoney> {
  HomeMoneyDesk(this.carer);
  final HomeCarer carer;

  @override
  HomeMoney empty() => const HomeMoney(weeks: [0, 0, 0, 0], due: []);

  @override
  HomeMoney filled() => carer == HomeCarer.doctor
      ? const HomeMoney(weeks: [9600, 11200, 8800, 5600], due: [HomeDue('Rohit Joshi', 5, 800)])
      : const HomeMoney(
          weeks: [6200, 7400, 5900, 4300],
          due: [HomeDue('Vimal Shah', 3, 900), HomeDue('Shanta Kale', 7, 500)],
        );

  Future<void> remind(HomeDue due) => change(
    (m) => HomeMoney(
      weeks: m.weeks,
      due: m.due.withOne((d) => d == due, (d) => HomeDue(d.name, d.day, d.sum, asked: true)),
    ),
  );

  /// They paid what was open.
  Future<void> paid(HomeDue due) =>
      change((m) => HomeMoney(weeks: _more(m.weeks, due.sum), due: [...m.due]..remove(due)));

  /// The fee at the end of a visit: taken, or still to come.
  Future<void> fee(String name, int sum, {required bool later}) async {
    await future;
    await change(
      (m) => later
          ? HomeMoney(weeks: m.weeks, due: [HomeDue(name, 0, sum), ...m.due])
          : HomeMoney(weeks: _more(m.weeks, sum), due: m.due),
    );
  }

  static List<int> _more(List<int> weeks, int sum) => [...weeks.take(weeks.length - 1), weeks.last + sum];
}

/// Somebody who goes to homes for this clinic, and what they do now.
@immutable
class OnRoad {
  const OnRoad(this.name, {required this.doctor, required this.done, required this.all, required this.step});
  final String name;
  final bool doctor;
  final int done, all;
  final HomeStep step;

  OnRoad get oneMore => OnRoad(name, doctor: doctor, done: done, all: all + 1, step: step);
}

/// A visit at home that nobody has yet. The desk sees who, where and when, never a record.
@immutable
class HomeOpen {
  const HomeOpen(this.name, this.area, this.at, this.work, {this.phone = '', this.orderedBy});
  final String name, area, phone;

  /// The doctor who ordered an injection, a drip or a blood sample. Null: this work needs no order.
  final String? orderedBy;
  final int at;
  final HomeWork work;
}

@immutable
class HomeBoard {
  const HomeBoard(this.open, this.team);
  final List<HomeOpen> open;
  final List<OnRoad> team;
}

final homeBoardProvider = AsyncNotifierProvider<HomeBoardDesk, HomeBoard>(HomeBoardDesk.new);

class HomeBoardDesk extends SampleDesk<HomeBoard> {
  static const _team = [
    OnRoad('Reshma Pawar', doctor: false, done: 1, all: 3, step: HomeStep.onWay),
    OnRoad('Joel Fernandes', doctor: false, done: 2, all: 4, step: HomeStep.there),
    OnRoad('Dr. Meera Nair', doctor: true, done: 1, all: 3, step: HomeStep.onWay),
  ];

  @override
  HomeBoard empty() => const HomeBoard([], _team);

  @override
  HomeBoard filled() => const HomeBoard([
    HomeOpen('Leela Bhat', 'Kothrud', 16 * 60, HomeWork.dressing),
    HomeOpen('Harish Naik', 'Baner', 17 * 60 + 30, HomeWork.check),
  ], _team);

  /// A check by a doctor goes to a doctor, the rest to a nurse.
  static bool fits(OnRoad who, HomeOpen visit) => who.doctor == (visit.work == HomeWork.check);

  /// Somebody called and wants a visit today.
  Future<void> add(HomeOpen visit) =>
      change((b) => HomeBoard([...b.open, visit]..sort((x, y) => x.at.compareTo(y.at)), b.team));

  Future<void> give(HomeOpen visit, OnRoad who) =>
      change((b) => HomeBoard([...b.open]..remove(visit), b.team.withOne((t) => t.name == who.name, (t) => t.oneMore)));
}
