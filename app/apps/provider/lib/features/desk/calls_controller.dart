import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Why the desk calls somebody: people without the app hear by phone what the others get as a message.
enum CallKind {
  late(Obj.clock),
  tomorrow(Obj.calendar),
  followUp(Obj.chat),
  missed(Obj.people);

  const CallKind(this.obj);
  final Obj obj;
}

enum CallEnd { open, reached, noAnswer }

@immutable
class DeskCall {
  const DeskCall(this.id, this.name, this.phone, this.kind, this.about, {this.end = CallEnd.open, this.tries = 0});
  final String id, name, phone;
  final CallKind kind;

  /// The time or the day it is about.
  final String about;
  final CallEnd end;
  final int tries;

  DeskCall ended(CallEnd end) =>
      DeskCall(id, name, phone, kind, about, end: end, tries: end == CallEnd.noAnswer ? tries + 1 : tries);
}

final callsProvider = AsyncNotifierProvider<CallsKeeper, List<DeskCall>>(CallsKeeper.new);

class CallsKeeper extends SampleDesk<List<DeskCall>> {
  @override
  List<DeskCall> filled() => const [
    DeskCall('1', 'Pooja Deshpande', '90000 03310', CallKind.late, '1:10 PM'),
    DeskCall('2', 'Ramesh Thorat', '90000 02275', CallKind.tomorrow, '10:30 AM'),
    DeskCall('3', 'Usha Naik', '90000 05561', CallKind.tomorrow, '11:00 AM'),
    DeskCall('4', 'Tara Mane', '90000 08842', CallKind.missed, '11:50 AM'),
    DeskCall('5', 'Dinesh Lokhande', '90000 07718', CallKind.followUp, '3'),
  ];
  @override
  List<DeskCall> empty() => const [];

  Future<void> end(String id, CallEnd end) => change((all) => all.withOne((c) => c.id == id, (c) => c.ended(end)));
}
