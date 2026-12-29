import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// Time in which the doctor takes nobody. Whoever has a visit then is told and picks a new time.
@immutable
class Block {
  const Block(this.day, {this.last, this.from, this.to, required this.people});
  final Day day;

  /// The last of several whole days.
  final Day? last;

  /// Minutes after midnight. Null: the whole day.
  final int? from, to;

  /// How many had a visit then.
  final int people;
}

final blocksProvider = AsyncNotifierProvider<BlocksKeeper, List<Block>>(BlocksKeeper.new);

class BlocksKeeper extends SampleDesk<List<Block>> {
  @override
  List<Block> filled() => const [];
  @override
  List<Block> empty() => const [];
  Future<void> add(Block b) => change((all) => [...all, b]);
  Future<void> remove(Block b) => change(
    (all) => [
      for (final o in all)
        if (o != b) o,
    ],
  );
}

/// How many visits lie in that time. A sample: one each half hour in the mornings and none on a Sunday.
int bookedIn(Day day, {int? from, int? to}) {
  if (DateTime(day.year, day.month, day.day).weekday == DateTime.sunday) return 0;
  final start = (from ?? 0).clamp(10 * 60, 14 * 60), end = (to ?? 24 * 60).clamp(10 * 60, 14 * 60);
  return start >= end ? 0 : ((end - start) / 30).ceil();
}
