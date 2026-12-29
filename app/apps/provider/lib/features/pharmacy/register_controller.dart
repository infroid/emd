import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'counter_controller.dart';

/// Why a medicine is in the register. Calming and strong pain medicines fall under a second law with a stricter register of its own. For
/// a lawyer to confirm: which medicine belongs where.
enum H1Kind { antibiotic, controlled }

/// A line of the register for medicines of Schedule H1. Kept for three years. For a lawyer to confirm.
@immutable
class H1Line {
  const H1Line(
    this.no,
    this.day,
    this.patient,
    this.medicine,
    this.count,
    this.doctor, {
    this.address = '',
    this.kind = H1Kind.antibiotic,
    this.addedBy,
    this.addedAt,
  });
  final int no, count;
  final Day day;
  final String patient, medicine, doctor;

  /// Of the patient. Empty: it is missing, and the line has a gap.
  final String address;
  final H1Kind kind;

  /// Who added the address later, and when. The line says so for good.
  final String? addedBy;
  final DateTime? addedAt;
  bool get whole => address.isNotEmpty;
}

final registerProvider = AsyncNotifierProvider<RegisterKeeper, List<H1Line>>(RegisterKeeper.new);

class RegisterKeeper extends SampleDesk<List<H1Line>> {
  static const _controlled = ['Tramadol', 'Alprazolam', 'Zolpidem', 'Pregabalin'];
  static H1Kind _kindOf(String medicine) =>
      _controlled.any(medicine.startsWith) ? H1Kind.controlled : H1Kind.antibiotic;

  static H1Line _line(int no, int day, String patient, String medicine, int count, String doctor, String address) =>
      H1Line(no, Day(2026, 6, day), patient, medicine, count, doctor, address: address, kind: _kindOf(medicine));

  static const _arjun = 'Dr. Arjun Kulkarni', _neha = 'Dr. Neha Sheikh';

  @override
  List<H1Line> filled() => [
    _line(412, 12, 'Imran Shaikh', 'Tramadol 50 mg', 10, _arjun, '14 Karve Road, Pune'),
    _line(411, 12, 'Hema Dixit', 'Cefixime 200 mg', 10, _neha, ''),
    _line(410, 11, 'Javed Ansari', 'Alprazolam 0.25 mg', 15, _neha, '3 Nana Peth, Pune'),
    _line(409, 11, 'Usha Gore', 'Zolpidem 5 mg', 10, _arjun, '22 Baner Road, Pune'),
    _line(408, 10, 'Vinod Hegde', 'Cefpodoxime 200 mg', 14, _arjun, '7 Aundh, Pune'),
  ];
  @override
  List<H1Line> empty() => const [];

  /// What was given over the counter just now.
  Future<void> write(CounterVisit v) => change((all) {
    var no = all.isEmpty ? 0 : all.first.no;
    final today = ref.read(clockProvider).now().indiaDay;
    return [
      ...[
        for (final l in v.lines)
          if (l.h1 && !l.atHome)
            H1Line(++no, today, v.name, l.name, l.scanned, v.doctor, address: v.address, kind: _kindOf(l.name)),
      ].reversed,
      ...all,
    ];
  });

  /// Fills a gap. Nothing else of a line can ever be changed.
  Future<void> address(int no, String address, {required String by}) => change(
    (all) => all.withOne(
      (l) => l.no == no,
      (l) => H1Line(
        l.no,
        l.day,
        l.patient,
        l.medicine,
        l.count,
        l.doctor,
        address: address,
        kind: l.kind,
        addedBy: by,
        addedAt: ref.read(clockProvider).now(),
      ),
    ),
  );
}
