import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';

/// What can be taken along.
enum DataPart { patients, papers, money, log }

/// What a place has with EMD. Nothing is charged here: the way to pay is only remembered until a payment service is connected.
@immutable
class Plan {
  const Plan(this.doctors, this.each, {this.branch = 0, this.daysLeft = 13, this.way, this.yearly = false, this.files});
  final int doctors, each, branch, daysLeft;
  final PayWay? way;
  final bool yearly;

  /// What was asked for, and when. The files are made in the night and are gone after seven days.
  final ({Set<DataPart> parts, DateTime at})? files;

  int get sum => doctors * each + branch;
  int get tax => (sum * 18 / 100).round();

  Plan copyWith({PayWay? way, bool? yearly, ({Set<DataPart> parts, DateTime at})? files}) => Plan(
    doctors,
    each,
    branch: branch,
    daysLeft: daysLeft,
    way: way ?? this.way,
    yearly: yearly ?? this.yearly,
    files: files ?? this.files,
  );
}

final planProvider = AsyncNotifierProvider.family<PlanKeeper, Plan, Firm>(PlanKeeper.new);

class PlanKeeper extends SampleDesk<Plan> {
  PlanKeeper(this.firm);
  final Firm firm;

  /// Assumed prices, `docs/PRD.md`. A hospital has none yet.
  @override
  Plan filled() => switch (firm) {
    Firm.own => const Plan(1, 2499),
    Firm.clinic => const Plan(3, 1799, branch: 1999),
    Firm.hospital => const Plan(0, 0),
  };
  @override
  Plan empty() => filled();

  Future<void> payBy(PayWay way, {required bool yearly}) => change((p) => p.copyWith(way: way, yearly: yearly));
  Future<void> ask(Set<DataPart> parts) =>
      change((p) => p.copyWith(files: (parts: parts, at: ref.read(clockProvider).now())));
}
