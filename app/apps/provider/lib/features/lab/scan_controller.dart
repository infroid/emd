import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum ScanState { waiting, inside, toReport, signed }

@immutable
class Scan {
  const Scan(this.id, this.name, this.age, this.what, this.obj, this.at, this.state, {this.form, this.report});
  final String id, name, what;
  final int age, at;
  final Obj obj;
  final ScanState state;

  /// Null: no pregnancy, so no form. False: the form must be filled before the scan begins.
  final bool? form;
  final String? report;

  Scan copyWith({ScanState? state, bool? form, String? report}) =>
      Scan(id, name, age, what, obj, at, state ?? this.state, form: form ?? this.form, report: report ?? this.report);
}

final scansProvider = AsyncNotifierProvider<ScansKeeper, List<Scan>>(ScansKeeper.new);

/// An ultrasound in pregnancy needs Form F first, and the sex of the baby is asked and shown nowhere. That is the law on prenatal
/// diagnostics (PCPNDT Act). For a lawyer to confirm: the fields, who signs, how long it is kept.
class ScansKeeper extends SampleDesk<List<Scan>> {
  @override
  List<Scan> filled() => const [
    Scan(
      's1',
      'Pooja Deshpande',
      28,
      'Ultrasound, week 20',
      Obj.heartmonitor,
      13 * 60 + 10,
      ScanState.waiting,
      form: false,
    ),
    Scan('s2', 'Kavita Joshi', 61, 'Chest X-ray', Obj.xray, 12 * 60 + 40, ScanState.toReport),
    Scan('s3', 'Mohan Kale', 57, 'Ultrasound, belly', Obj.heartmonitor, 13 * 60 + 30, ScanState.waiting),
    Scan('s4', 'Farhan Qureshi', 28, 'X-ray, wrist', Obj.bone, 12 * 60 + 55, ScanState.inside),
    Scan('s5', 'Hema Dixit', 49, 'Mammogram', Obj.heartmonitor, 11 * 60 + 30, ScanState.signed, report: 'No change.'),
  ];
  @override
  List<Scan> empty() => const [];

  Future<void> set(String id, {ScanState? state, bool? form, String? report}) =>
      change((all) => all.withOne((s) => s.id == id, (s) => s.copyWith(state: state, form: form, report: report)));
}

/// A line of the register of Form F.
typedef FormLine = ({int no, String name, String day, String week, bool whole});

final formsProvider = AsyncNotifierProvider<FormsKeeper, List<FormLine>>(FormsKeeper.new);

class FormsKeeper extends SampleDesk<List<FormLine>> {
  @override
  List<FormLine> filled() => const [
    (no: 118, name: 'Anjali Sathe', day: '12 Jun', week: '12', whole: true),
    (no: 117, name: 'Ritu Bansal', day: '11 Jun', week: '20', whole: false),
    (no: 116, name: 'Farida Khan', day: '11 Jun', week: '32', whole: true),
    (no: 115, name: 'Sneha Pawar', day: '10 Jun', week: '8', whole: true),
    (no: 114, name: 'Asmita Rao', day: '9 Jun', week: '20', whole: true),
  ];
  @override
  List<FormLine> empty() => const [];

  Future<void> complete(int no) => change(
    (all) => all.withOne((f) => f.no == no, (f) => (no: f.no, name: f.name, day: f.day, week: f.week, whole: true)),
  );
}
