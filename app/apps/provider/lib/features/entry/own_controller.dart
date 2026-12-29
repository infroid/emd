import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/role.dart';
import '../../shared/sample_desk.dart';

/// What the clinic knows of somebody who works in it, as they correct it themselves.
@immutable
class OwnDetails {
  const OwnDetails(this.name, this.phone, this.email);
  final String name, phone, email;
}

/// By role: every seat of the samples is somebody else.
final ownDetailsProvider = AsyncNotifierProvider<OwnKeeper, Map<StaffRole, OwnDetails>>(OwnKeeper.new);

class OwnKeeper extends SampleDesk<Map<StaffRole, OwnDetails>> {
  @override
  Map<StaffRole, OwnDetails> filled() => {
    for (final r in StaffRole.jobs)
      if (seatOf(r).person case final name when name.isNotEmpty)
        r: OwnDetails(
          name,
          '90000 01123',
          '${name.replaceFirst('Dr. ', '').split(' ').first.toLowerCase()}@example.com',
        ),
  };
  @override
  Map<StaffRole, OwnDetails> empty() => filled();
  Future<void> save(StaffRole role, OwnDetails own) => change((all) => {...all, role: own});
}
