import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/role.dart';
import '../../shared/sample_desk.dart';

/// What a kind of work may do. The clinic can take rights away or give some, but never above the line that EMD has drawn: a desk that
/// reads prescriptions cannot be switched on.
enum Right { book, vitals, readRx, signRx, takeFee, refund, dayTotal, invite }

/// [fixed] rights cannot be changed by a clinic.
typedef Grant = ({bool on, bool fixed});

const rightRoles = [StaffRole.doctor, StaffRole.clinicNurse, StaffRole.desk, StaffRole.billing, StaffRole.pharmacy];

final rightsProvider = AsyncNotifierProvider<RightsKeeper, Map<(StaffRole, Right), Grant>>(RightsKeeper.new);

class RightsKeeper extends SampleDesk<Map<(StaffRole, Right), Grant>> {
  /// Yes, yes and fixed, no and fixed, no.
  static const _y = (on: true, fixed: false),
      _yy = (on: true, fixed: true),
      _nn = (on: false, fixed: true),
      _n = (on: false, fixed: false);
  static const _table = <Right, List<Grant>>{
    Right.book: [_y, _y, _yy, _n, _nn],
    Right.vitals: [_yy, _yy, _nn, _nn, _nn],
    Right.readRx: [_yy, _yy, _nn, _nn, _yy],
    Right.signRx: [_yy, _nn, _nn, _nn, _nn],
    Right.takeFee: [_n, _n, _y, _yy, _y],
    Right.refund: [_nn, _nn, _n, _y, _nn],
    Right.dayTotal: [_n, _nn, _n, _y, _nn],
    Right.invite: [_n, _nn, _nn, _nn, _nn],
  };

  @override
  Map<(StaffRole, Right), Grant> filled() => {
    for (final MapEntry(key: right, value: grants) in _table.entries)
      for (final (i, g) in grants.indexed) (rightRoles[i], right): g,
  };
  @override
  Map<(StaffRole, Right), Grant> empty() => filled();

  Future<void> save(Map<(StaffRole, Right), bool> changed) => change(
    (now) => {
      for (final MapEntry(:key, :value) in now.entries) key: (on: changed[key] ?? value.on, fixed: value.fixed),
    },
  );
}
