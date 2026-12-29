import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import 'inbox.dart';
import 'medicines.dart';
import 'records.dart';
import 'visits.dart';

/// What the code of a clinic would bring. Refused with `code_ended` or `not_yours`.
final clinicCodeProvider = FutureProvider.autoDispose.family<VisitCodeFound, String>(
  (ref, code) => ask(() => ref.watch(apiProvider).clinic.lookUpVisitCode(code: code)),
);

final clinicCodeRepository = Provider(ClinicCodeRepository.new);

class ClinicCodeRepository {
  ClinicCodeRepository(this._ref);
  final Ref _ref;

  /// Puts the visit into the records. The code ends with it.
  Future<VisitCodeTaken> take(String code, {required String key}) async {
    final taken = await ask(() => _ref.read(apiProvider).clinic.takeVisitCode(code: code, idempotencyKey: key));
    _ref
      ..invalidate(recordsProvider)
      ..invalidate(recordOverviewProvider)
      ..invalidate(visitsProvider)
      ..invalidate(medicinesProvider)
      ..invalidate(activityProvider);
    return taken;
  }
}
