import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';
import 'vitals.dart';

/// What a doctor asks of a patient between two visits: numbers to stay under, and a question from the clinic.
@immutable
class FollowPlan {
  const FollowPlan({this.targets = const {}, this.askOn = 3, this.daily = false});

  /// The highest value that is still fine. Only a doctor sets one.
  final Map<Vital, int> targets;

  /// The day after the visit on which the app asks "How are you?". Null: it does not ask.
  final int? askOn;

  /// The patient writes the values down every morning.
  final bool daily;
}

/// By visit.
final plansProvider = AsyncNotifierProvider<PlansKeeper, Map<String, FollowPlan>>(PlansKeeper.new);

class PlansKeeper extends SampleDesk<Map<String, FollowPlan>> {
  @override
  Map<String, FollowPlan> filled() => const {};
  @override
  Map<String, FollowPlan> empty() => const {};
  Future<void> save(String visit, FollowPlan plan) => change((all) => {...all, visit: plan});
}
