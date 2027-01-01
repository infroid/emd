import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/calls.dart' as doctors;
import '../../shared/money_book.dart';
import '../../shared/people.dart';
import '../../shared/sample_desk.dart';
import '../../shared/without_internet.dart';

/// Why the desk calls somebody: people without the app hear by phone what the others get as a message. [worse] goes before all others: the
/// patient has said so, and the doctor got it in the same moment.
enum CallKind {
  worse(Obj.sad),
  late(Obj.clock),
  tomorrow(Obj.calendar),
  followUp(Obj.chat),
  missed(Obj.people),
  due(Obj.receipt);

  const CallKind(this.obj);
  final Obj obj;

  /// How such a call can end, apart from "no answer".
  List<CallEnd> get ends => switch (this) {
    tomorrow => const [CallEnd.coming, CallEnd.notComing],
    worse || followUp => const [CallEnd.better, CallEnd.same, CallEnd.worse],
    missed => const [CallEnd.newTime, CallEnd.reached],
    late || due => const [CallEnd.reached],
  };
}

enum CallEnd { open, noAnswer, reached, coming, notComing, newTime, better, same, worse }

@immutable
class DeskCall {
  const DeskCall(this.id, this.name, this.phone, this.kind, this.about, {this.end = CallEnd.open, this.tries = 0});
  final String id, name, phone;
  final CallKind kind;

  /// The time, the day or the sum it is about.
  final String about;
  final CallEnd end;
  final int tries;
  bool get isOver => end != CallEnd.open && end != CallEnd.noAnswer;

  DeskCall ended(CallEnd end) =>
      DeskCall(id, name, phone, kind, about, end: end, tries: end == CallEnd.noAnswer ? tries + 1 : tries);
}

final callsProvider = AsyncNotifierProvider<CallsKeeper, List<DeskCall>>(CallsKeeper.new);

/// The calls of today, with those who owe something and are to be reminded.
final openCallsProvider = Provider.family<AsyncValue<List<DeskCall>>, Firm>((ref, firm) {
  final due = ref.watch(moneyProvider(firm)).value?.due ?? const <OpenDue>[];
  final people = ref.watch(peopleProvider).value ?? const <Person>[];
  return ref.watch(callsProvider).whenData((all) {
    final known = {for (final c in all) c.id};
    return [
      ...all.where((c) => c.kind == CallKind.worse),
      ...all.where((c) => c.kind != CallKind.worse),
      for (final d in due)
        if (d.reminded && !known.contains('due ${d.no}'))
          DeskCall('due ${d.no}', d.who, people.named(d.who)?.phone ?? '', CallKind.due, '₹${d.rupees}'),
    ];
  });
});

class CallsKeeper extends SampleDesk<List<DeskCall>> with OnDevice {
  @override
  List<DeskCall> filled() => const [
    DeskCall('1', 'Pooja Deshpande', '90000 03310', CallKind.late, '1:10 PM'),
    DeskCall('2', 'Ramesh Thorat', '90000 02275', CallKind.tomorrow, '10:30 AM'),
    DeskCall('3', 'Usha Naik', '90000 05561', CallKind.tomorrow, '11:00 AM'),
    DeskCall('4', 'Tara Mane', '90000 08842', CallKind.missed, '11:50 AM'),
    DeskCall('5', 'Dinesh Lokhande', '90000 07718', CallKind.worse, '3'),
  ];
  @override
  List<DeskCall> empty() => const [];

  Future<void> end(DeskCall call, CallEnd end) => write(
    waits: 'call ${call.id}',
    (all) => [
      for (final c in all)
        if (c.id != call.id) c,
      call.ended(end),
    ],
  );

  /// Somebody feels worse after the visit. The doctor gets it as a call, in the words of the patient.
  Future<void> worse(DeskCall call, String words, {required String from, required String where}) async {
    await ref.read(doctors.callsProvider.future);
    await ref
        .read(doctors.callsProvider.notifier)
        .call('phone ${call.id}', patient: call.name, what: words, where: where, from: from);
    await end(call, CallEnd.worse);
  }
}
