import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Somebody the technician goes to with the box.
@immutable
class Collection {
  const Collection(this.id, this.name, this.age, this.place, this.at, this.tubes, {this.note, this.done = 0});

  /// The bed, or `h1` for a home.
  final String id, name, place;
  final int age, at, done;
  final List<(String colour, String test)> tubes;
  final String? note;

  bool get isDone => done == tubes.length;
}

final roundProvider = AsyncNotifierProvider<RoundKeeper, List<Collection>>(RoundKeeper.new);

class RoundKeeper extends SampleDesk<List<Collection>> {
  static const _yellow = ('yellow', 'Kidney panel'), _purple = ('purple', 'Blood count'), _grey = ('grey', 'Sugar');

  @override
  List<Collection> filled() => const [
    Collection('301', 'Deepa Sawant', 44, 'Ward 3', 780, [_purple], done: 1),
    Collection('314', 'Sara Fernandes', 31, 'Ward 3', 790, [_yellow, _purple], note: 'bleeds'),
    Collection('320', 'Salim Qazi', 55, 'Ward 3', 800, [_grey]),
    Collection('h1', 'Shanta Bapat', 74, 'Kothrud, 1.8 km', 870, [_yellow, _purple]),
    Collection('h2', 'Mohan Rane', 66, 'Karve Nagar, 3.1 km', 900, [_grey]),
  ];
  @override
  List<Collection> empty() => const [];

  Future<void> took(String id) => change(
    (all) => all.withOne(
      (c) => c.id == id,
      (c) => Collection(c.id, c.name, c.age, c.place, c.at, c.tubes, note: c.note, done: c.done + 1),
    ),
  );
}
