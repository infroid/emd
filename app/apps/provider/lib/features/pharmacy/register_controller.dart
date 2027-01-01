import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Why a medicine is in the register. Calming and strong pain medicines fall under a second law with a stricter register of its own. For
/// a lawyer to confirm: which medicine belongs where.
enum H1Kind { antibiotic, controlled }

/// Where the doctors of the house work. Made up.
const houseAddress = 'Asha Hospital, Lakshmi Road, Pune';

/// What was given, for the register. [address]: of the doctor. Empty while nobody knows it.
typedef H1Entry = ({String patient, String medicine, int count, String doctor, String address});

/// A line of the register for medicines of Schedule H1: name and address of the doctor, name of the patient, medicine and amount, kept for
/// three years (Drugs Rules 1945, rule 65 (3) (h)). For a lawyer to confirm.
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

  /// Of the doctor. Empty: it is missing, and the line has a gap.
  final String address;
  final H1Kind kind;

  /// Who added the address later, and when. The line says so for good.
  final String? addedBy;
  final DateTime? addedAt;
  bool get whole => address.isNotEmpty;
}

final registerProvider = AsyncNotifierProvider<RegisterKeeper, List<H1Line>>(RegisterKeeper.new);

class RegisterKeeper extends SampleDesk<List<H1Line>> {
  static const _controlled = ['Tramadol', 'Alprazolam', 'Zolpidem', 'Pregabalin', 'Midazolam'];
  static H1Kind _kindOf(String medicine) =>
      _controlled.any(medicine.startsWith) ? H1Kind.controlled : H1Kind.antibiotic;

  static H1Line _line(
    int no,
    int day,
    String patient,
    String medicine,
    int count,
    String doctor, {
    String address = houseAddress,
  }) => H1Line(no, Day(2026, 6, day), patient, medicine, count, doctor, address: address, kind: _kindOf(medicine));

  static const _arjun = 'Dr. Arjun Kulkarni', _neha = 'Dr. Neha Sheikh';

  @override
  List<H1Line> filled() => [
    _line(412, 12, 'Imran Shaikh', 'Tramadol 50 mg', 10, _arjun),
    // a paper from outside, and nobody has written down where that doctor works
    _line(411, 12, 'Hema Dixit', 'Cefixime 200 mg', 10, 'Dr. Nitin Rege, 12345', address: ''),
    _line(410, 11, 'Javed Ansari', 'Alprazolam 0.25 mg', 15, _neha),
    _line(409, 11, 'Usha Gore', 'Zolpidem 5 mg', 10, _arjun),
    _line(408, 10, 'Vinod Hegde', 'Cefpodoxime 200 mg', 14, _arjun),
    for (var no = 407; no > 337; no--) _older(no),
  ];

  /// The weeks before: made up from the number of the line, seven on a day.
  static H1Line _older(int no) {
    const given = [
      'Asha',
      'Vikram',
      'Farida',
      'Nikhil',
      'Pooja',
      'Salim',
      'Rekha',
      'Joseph',
      'Meena',
      'Harish',
      'Zoya',
    ];
    const family = ['Kale', 'More', 'Sayyed', 'Rao', 'Bhosale', 'Dsouza', 'Joshi', 'Patil', 'Mehta'];
    const medicines = [
      ('Cefixime 200 mg', 10),
      ('Levofloxacin 500 mg', 5),
      ('Cefpodoxime 200 mg', 10),
      ('Cefdinir 300 mg', 10),
      ('Tramadol 50 mg', 6),
    ];
    final (medicine, count) = medicines[no % medicines.length];
    return H1Line(
      no,
      Day(2026, 6, 10).add((no - 408) ~/ 7),
      '${given[no % given.length]} ${family[no % family.length]}',
      medicine,
      count,
      no.isEven ? _arjun : _neha,
      address: houseAddress,
      kind: _kindOf(medicine),
    );
  }

  @override
  List<H1Line> empty() => const [];

  /// What was given just now, over the counter or to a ward.
  Future<void> write(List<H1Entry> given) => given.isEmpty
      ? Future.value()
      : change((all) {
          var no = all.isEmpty ? 0 : all.first.no;
          final today = ref.read(clockProvider).now().indiaDay;
          return [
            ...[
              for (final g in given)
                H1Line(
                  ++no,
                  today,
                  g.patient,
                  g.medicine,
                  g.count,
                  g.doctor,
                  address: g.address,
                  kind: _kindOf(g.medicine),
                ),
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
