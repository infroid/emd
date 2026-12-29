import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide Claim, claimsProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/claims.dart';
import '../../shared/duty.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/queue.dart';

/// One doctor's day in numbers. [wait]: minutes that somebody new would wait now.
typedef DoctorDay = ({String line, String name, int seen, int waiting, int missed, int lateBy, int wait});

/// The day in numbers. All of them are added up from the book and the queue: nothing is written down twice.
@immutable
class OwnerDay {
  const OwnerDay({
    required this.taken,
    required this.parts,
    required this.due,
    required this.owing,
    required this.seen,
    required this.waiting,
    required this.missed,
    required this.week,
    required this.doctors,
    this.claims = 0,
    this.openClaims = 0,
  });

  /// In rupees. [owing]: how many people [due] comes from.
  final int taken, due, owing, seen, waiting, missed;

  /// Where it came from today.
  final Map<Part, int> parts;

  /// What came in on the last seven days, in thousands of rupees.
  final List<double> week;
  final List<DoctorDay> doctors;

  /// What insurers have not paid yet, in rupees, and for how many people.
  final int claims, openClaims;
}

final ownerDayProvider = Provider.family<AsyncValue<OwnerDay>, Firm>((ref, firm) {
  final today = ref.watch(clockProvider).now().indiaDay,
      dues = ref.watch(stillDueProvider(firm)).value ?? const <OpenDue>[];
  final own = firm == Firm.own ? ref.watch(clinicDayProvider).value : null;
  final desk = firm == Firm.own ? null : ref.watch(deskProvider).value;
  final claims = [
    if (firm == Firm.hospital)
      for (final c in ref.watch(claimsProvider).value ?? const <Claim>[])
        if (c.stage != ClaimStage.paid) c,
  ];
  return ref.watch(moneyProvider(firm)).whenData((book) {
    final now = book.on(today);
    return OwnerDay(
      taken: now.rupees,
      parts: {
        for (final p in Part.values)
          if (now.any((t) => t.part == p)) p: now.where((t) => t.part == p).rupees,
      },
      due: dues.fold(0, (n, d) => n + d.rupees),
      owing: dues.length,
      seen: own?.seen ?? desk?.allSeen ?? 0,
      waiting: own?.queue.where((v) => v.here).length ?? desk?.allWaiting ?? 0,
      missed: desk?.allMissed ?? 0,
      week: [for (var i = 6; i >= 0; i--) book.on(today.add(-i)).rupees / 1000],
      claims: claims.fold(0, (n, c) => n + c.rupees),
      openClaims: claims.length,
      doctors: [
        if (desk != null)
          for (final d in desk.doctors)
            (
              line: d.id,
              name: d.name,
              seen: d.seen + desk.of(d).where((t) => t.state == TokenState.done).length,
              waiting: desk.waiting(d),
              missed: d.missed,
              lateBy: d.lateBy,
              wait: desk.waitFor(d),
            ),
      ],
    );
  });
});

/// What waits for a yes of the owner: requests, and days off.
final needsOwnerProvider = Provider.family<int, Firm>((ref, firm) {
  final asks = ref.watch(asksProvider(firm)).value?.open.length ?? 0;
  return asks + (firm == Firm.own ? 0 : ref.watch(openLeavesProvider).length);
});

/// Who asks for free days and has no answer yet.
final openLeavesProvider = Provider<List<LeaveAsk>>(
  (ref) => [
    for (final l in ref.watch(dutyProvider).value?.leaves ?? const <LeaveAsk>[])
      if (l.yes == null) l,
  ],
);
