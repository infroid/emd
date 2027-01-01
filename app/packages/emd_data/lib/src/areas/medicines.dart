import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import 'pharmacy.dart';

/// What the prescriptions say. What was taken and how many are left stays on the phone: see `local/doses.dart`.
final medicinesProvider = FutureProvider<List<Medicine>>(
  (ref) => ask(() => ref.watch(keptApiProvider).medicines.listMedicines()),
);

/// Cheaper versions of what is taken now.
final genericOffersProvider = FutureProvider.autoDispose<List<GenericOffer>>(
  (ref) => ask(() => ref.watch(apiProvider).medicines.listGenericOffers()),
);

final prescriptionPapersProvider = FutureProvider.autoDispose<List<PrescriptionPaper>>(
  (ref) => ask(() => ref.watch(keptApiProvider).medicines.listPrescriptionPapers()),
);

/// Exactly what the diet partner would get, before the person agrees.
final dietSharePreviewProvider = FutureProvider.autoDispose<DietSharePreview>(
  (ref) => ask(() => ref.watch(apiProvider).medicines.previewDietShare()),
);

final medicinesRepository = Provider(MedicinesRepository.new);

/// Changes to the medicines. Each one makes the lists above load again.
class MedicinesRepository {
  MedicinesRepository(this._ref);
  final Ref _ref;
  MedicinesClient get _api => _ref.read(apiProvider).medicines;

  Future<Medicine> add(MedicineInput input, {required String key}) =>
      _change(() => _api.addMedicine(body: input, idempotencyKey: key));

  Future<Medicine> change(String id, MedicineInput input) =>
      _change(() => _api.changeMedicine(medicineId: id, body: input));

  Future<Medicine> setStatus(String id, MedicineStatus status) => _change(
    () => _api.setMedicineStatus(
      medicineId: id,
      body: SetMedicineStatusRequest(status: status),
    ),
  );

  Future<void> delete(String id) => _change(() => _api.deleteMedicine(medicineId: id));

  /// Refused with `no_approval_record` or `product_differs` unless the two are proven to be the same.
  Future<GenericOffer> chooseGeneric(String offerId, {required bool use}) => _change(
    () => _api.chooseGeneric(
      offerId: offerId,
      body: ChooseGenericRequest(useGeneric: use),
    ),
  );

  /// Shares exactly what [seen] showed, and nothing if that has changed since.
  Future<DietShare> shareForDiet(DietSharePreview seen, {required String key}) => ask(
    () => _api.shareForDiet(
      idempotencyKey: key,
      body: ShareForDietRequest(
        recipientId: seen.recipient.id,
        conditions: seen.conditions,
        allergies: seen.allergies,
        medicineIds: [for (final m in seen.medicines) m.medicineId],
        agreed: true,
      ),
    ),
  );

  Future<T> _change<T>(Future<T> Function() call) async {
    final done = await ask(call);
    _ref
      ..invalidate(medicinesProvider)
      ..invalidate(genericOffersProvider)
      ..invalidate(refillsProvider);
    return done;
  }
}
