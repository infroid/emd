import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// Something to do at a bed in this shift.
@immutable
class WardTask {
  const WardTask(this.id, this.bed, this.what, this.at, {this.late = false, this.done = false, this.fluids = false});
  final String id, bed, what;
  final int at;
  final bool late, done;

  /// It is done on the fluid chart, not with a tick.
  final bool fluids;

  WardTask copyWith({String? bed, bool? done}) =>
      WardTask(id, bed ?? this.bed, what, at, late: late, done: done ?? this.done, fluids: fluids);
}

final tasksProvider = AsyncNotifierProvider<TasksKeeper, List<WardTask>>(TasksKeeper.new);

class TasksKeeper extends SampleDesk<List<WardTask>> {
  @override
  List<WardTask> filled() => const [
    WardTask('t1', '307', 'Vitals again', 13 * 60, late: true),
    WardTask('t2', '307', 'Sputum sample', 13 * 60 + 30),
    WardTask('t3', '307', 'Change the IV line', 16 * 60),
    WardTask('t4', '310', 'Ready for theatre', 14 * 60 + 10),
    WardTask('t5', '309', 'Remove the IV line', 14 * 60 + 45),
    WardTask('t6', '306', 'Fluid chart', 14 * 60, fluids: true),
  ];
  @override
  List<WardTask> empty() => const [];

  Future<void> set(String id, {required bool done}) =>
      change((all) => all.withOne((t) => t.id == id, (t) => t.copyWith(done: done)));
}
