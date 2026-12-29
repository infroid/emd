import 'package:emd_provider/shared/role.dart';

import 'every.dart';

void main() => testApps(
  const [StaffRole.hospitalDesk, StaffRole.hospitalOwner],
  again: const {
    StaffRole.hospitalDesk: {'fdToday'},
    StaffRole.hospitalOwner: {'owDay', 'mgHome', 'mgBeds', 'mgTheatre', 'skStock'},
  },
);
