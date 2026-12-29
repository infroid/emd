import 'package:emd_provider/shared/role.dart';

import 'every.dart';

void main() => testApps(
  const [StaffRole.clinicDoctor, StaffRole.homeDoctor, StaffRole.ownNurse, StaffRole.homeNurse],
  again: const {
    StaffRole.ownNurse: {'hvToday', 'hvVisit', 'hvAsk'},
  },
);
