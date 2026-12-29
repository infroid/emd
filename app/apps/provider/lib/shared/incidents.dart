import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

enum IncidentKind { fall, medicine, needle, device, other }

/// How badly somebody was hurt.
enum Hurt { no, little, badly }

/// Something went wrong, written down by whoever saw it. The one who answers for quality reads it and writes what changes.
@immutable
class Incident {
  const Incident(
    this.id,
    this.kind,
    this.what,
    this.where, {
    required this.hurt,
    required this.by,
    required this.at,
    this.answer = '',
  });
  final String id, what, where, by;
  final IncidentKind kind;
  final Hurt hurt;
  final DateTime at;

  /// What changes, so that it does not happen again. Empty: still open.
  final String answer;
  bool get open => answer.isEmpty;
}

final incidentsProvider = AsyncNotifierProvider<IncidentsKeeper, List<Incident>>(IncidentsKeeper.new);

class IncidentsKeeper extends SampleDesk<List<Incident>> {
  @override
  List<Incident> filled() => [
    Incident(
      'i1',
      IncidentKind.fall,
      'Fell on the way to the toilet at night.',
      'Ward 3',
      hurt: Hurt.little,
      by: 'Rita Dsouza',
      at: DateTime.utc(2026, 6, 11, 20, 40),
    ),
    Incident(
      'i2',
      IncidentKind.medicine,
      'Evening tablet given in the morning.',
      'General',
      hurt: Hurt.no,
      by: 'Joel Mathew',
      at: DateTime.utc(2026, 6, 9, 3, 30),
      answer: 'Evening strips stand on a tray of their own.',
    ),
    Incident(
      'i3',
      IncidentKind.needle,
      'Needle injury while the bin was full.',
      'Emergency',
      hurt: Hurt.little,
      by: 'Nikhil Jadhav',
      at: DateTime.utc(2026, 6, 4, 9, 15),
      answer: 'Bins are changed at three quarters.',
    ),
  ];
  @override
  List<Incident> empty() => const [];

  Future<void> add(IncidentKind kind, String what, String where, {required Hurt hurt, required String by}) {
    final now = ref.read(clockProvider).now();
    return change((all) => [Incident('i${all.length + 1}', kind, what, where, hurt: hurt, by: by, at: now), ...all]);
  }

  Future<void> close(String id, String answer) => change(
    (all) => all.withOne(
      (i) => i.id == id,
      (i) => Incident(i.id, i.kind, i.what, i.where, hurt: i.hurt, by: i.by, at: i.at, answer: answer),
    ),
  );
}
