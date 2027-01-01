import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// Where an operation stands.
enum TheatreStage { ward, theatre, recovery, back }

/// What the team says to one line of a stop. "No" stops the team, "not needed" does not.
enum StopAnswer { yes, no, notNeeded }

@immutable
class Operation {
  const Operation(
    this.bed,
    this.name,
    this.what,
    this.at,
    this.room,
    this.stage, {
    this.ready = const {},
    this.by = nair,
    this.minutes = 90,
    this.agreed = false,
    this.note,
    this.said = const {},
    this.closed = 0,
  });
  static const nair = 'Dr. Meera Nair';
  static const surgeons = [nair, 'Dr. Vivek Rao', 'Dr. Neha Sheikh'];
  final String bed, name, what;

  /// The surgeon.
  final String by;

  /// Minutes since midnight, and how long it takes.
  final int at, minutes;
  final int room;
  final TheatreStage stage;

  /// What the ward has ticked off before the patient leaves it.
  final Set<String> ready;

  /// The surgeon has talked with the patient, and the patient has signed. For a lawyer to confirm.
  final bool agreed;

  /// Written after the operation. Null: not written yet.
  final OperationNote? note;

  /// What the team has said so far, by line of [theatreStops], and how many of the three stops are closed.
  final Map<String, StopAnswer> said;
  final int closed;

  bool get isOver => stage == TheatreStage.recovery || stage == TheatreStage.back;

  Operation copyWith({
    String? bed,
    int? at,
    int? room,
    TheatreStage? stage,
    Set<String>? ready,
    bool? agreed,
    OperationNote? note,
    Map<String, StopAnswer>? said,
    int? closed,
  }) => Operation(
    bed ?? this.bed,
    name,
    what,
    at ?? this.at,
    room ?? this.room,
    stage ?? this.stage,
    ready: ready ?? this.ready,
    by: by,
    minutes: minutes,
    agreed: agreed ?? this.agreed,
    note: note ?? this.note,
    said: said ?? this.said,
    closed: closed ?? this.closed,
  );
}

/// What the surgeon writes down after an operation.
typedef OperationNote = ({String did, String found, String blood, String plan, DateTime at});

/// The three stops of the surgical checklist of the World Health Organization, shortened. A hospital sets its own lines. For a clinician to
/// confirm.
const theatreStops = {
  'sleep': ['person', 'consent', 'mark', 'allergy', 'airway'],
  'cut': ['names', 'side', 'antibiotic', 'scans', 'blood'],
  'out': ['count', 'label', 'machine', 'plan'],
};

/// Lines that do not fit every operation: no side, no antibiotic, no scans, no sample. The first three may be "not applicable" in the manual
/// of the World Health Organization, the last one is ours. For a clinician to confirm.
const mayBeNotNeeded = {'mark', 'antibiotic', 'scans', 'label'};

/// What the ward checks before the porter comes.
const wardChecks = ['fasting', 'consent', 'band', 'rings', 'line'];

final theatreProvider = AsyncNotifierProvider<TheatreKeeper, List<Operation>>(TheatreKeeper.new);

class TheatreKeeper extends SampleDesk<List<Operation>> {
  @override
  List<Operation> filled() => const [
    Operation(
      '322',
      'Tarun Vaidya',
      'Hernia',
      12 * 60 + 15,
      1,
      TheatreStage.theatre,
      by: 'Dr. Vivek Rao',
      agreed: true,
    ),
    Operation('310', 'Lata Mane', 'Gall bladder, keyhole', 14 * 60 + 30, 1, TheatreStage.ward, ready: {'band'}),
    Operation(
      '315',
      'Vinod Hegde',
      'Cataract, left eye',
      16 * 60,
      2,
      TheatreStage.ward,
      by: 'Dr. Neha Sheikh',
      minutes: 60,
      agreed: true,
    ),
    Operation('301', 'Deepa Sawant', 'Appendix', 9 * 60 + 30, 1, TheatreStage.back, agreed: true),
  ];
  @override
  List<Operation> empty() => const [];

  Future<void> _set(String bed, Operation Function(Operation now) next) =>
      change((all) => all.withOne((o) => o.bed == bed, next));

  Future<void> tick(String bed, String check) => _set(
    bed,
    (o) => o.copyWith(ready: o.ready.contains(check) ? ({...o.ready}..remove(check)) : {...o.ready, check}),
  );

  Future<void> move(String bed, TheatreStage stage) => _set(bed, (o) => o.copyWith(stage: stage));

  Future<void> answer(String bed, String line, StopAnswer said) =>
      _set(bed, (o) => o.copyWith(said: {...o.said, line: said}));

  /// One of the three stops is over. After the last one the patient wakes up.
  Future<void> closeStop(String bed) => _set(bed, (o) {
    final last = o.closed + 1 == theatreStops.length;
    return o.copyWith(closed: o.closed + 1, stage: last ? TheatreStage.recovery : null);
  });

  Future<void> add(Operation o) => change((all) => [...all, o]);

  /// Another time or another room.
  Future<void> plan(String bed, {required int at, required int room}) =>
      _set(bed, (o) => o.copyWith(at: at, room: room));

  Future<void> cancel(String bed) => change(
    (all) => [
      for (final o in all)
        if (o.bed != bed) o,
    ],
  );

  /// The patient has signed after the talk with the surgeon. The ward sees it ticked.
  Future<void> agree(String bed) => _set(bed, (o) => o.copyWith(agreed: true, ready: {...o.ready, 'consent'}));

  Future<void> write(String bed, OperationNote note) => _set(bed, (o) => o.copyWith(note: note));
}

/// The first operation that is in the way of a new one. The room is cleaned for 15 minutes in between, a sample.
Operation? inTheWay(Iterable<Operation> all, {required int at, required int minutes, required int room, String? but}) =>
    all
        .where((o) => o.bed != but && o.room == room && at < o.at + o.minutes + 15 && o.at < at + minutes + 15)
        .firstOrNull;
