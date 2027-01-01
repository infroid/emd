import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// Somebody needs a doctor now: a nurse of the ward or of the clinic has called.
@immutable
class DoctorCall {
  const DoctorCall(this.id, this.patient, this.what, this.where, this.from, this.at, {this.comingAt});

  /// The bed or the token.
  final String id;
  final String patient, what, where, from;
  final DateTime at;

  /// When the doctor said that they are coming. Null: nobody has answered.
  final DateTime? comingAt;

  DoctorCall inBed(String bed) =>
      DoctorCall(bed, patient, what, where.replaceFirst(id, bed), from, at, comingAt: comingAt);

  /// From a bed. The rest come from the queue of a clinic, and their id is a token.
  bool get onWard => int.tryParse(id) != null;

  /// The patient told the desk by phone that it got worse. The doctor calls back.
  bool get byPhone => id.startsWith('phone');
}

final callsProvider = AsyncNotifierProvider<CallsKeeper, List<DoctorCall>>(CallsKeeper.new);

class CallsKeeper extends SampleDesk<List<DoctorCall>> {
  DateTime get _now => ref.read(clockProvider).now();

  @override
  List<DoctorCall> filled() => [
    DoctorCall(
      '307',
      'Kavita Joshi',
      'Oxygen 91%, pulse 112',
      'Ward 3, bed 307',
      'Reshma Pawar',
      _now.subtract(const Duration(minutes: 4)),
    ),
    // said it when the clinic asked on day 3. It is here at once, also when nobody at the desk has looked.
    DoctorCall(
      'phone 5',
      'Dinesh Lokhande',
      'Feels worse on day 3',
      'By phone, +91 90000 07718',
      'Dinesh Lokhande',
      _now.subtract(const Duration(minutes: 55)),
    ),
  ];
  @override
  List<DoctorCall> empty() => const [];

  /// Calls, or calls again with what is new. Whoever has said "I come" is still on the way.
  Future<void> call(
    String id, {
    required String patient,
    required String what,
    required String where,
    required String from,
  }) => change(
    (all) => [
      DoctorCall(id, patient, what, where, from, _now, comingAt: all.where((c) => c.id == id).firstOrNull?.comingAt),
      for (final c in all)
        if (c.id != id) c,
    ],
  );

  /// A doctor is there. The call is over.
  Future<void> came(String id) => change(
    (all) => [
      for (final c in all)
        if (c.id != id) c,
    ],
  );

  Future<void> coming(String id) => change(
    (all) => all.withOne(
      (c) => c.id == id,
      (c) => DoctorCall(c.id, c.patient, c.what, c.where, c.from, c.at, comingAt: _now),
    ),
  );
}
