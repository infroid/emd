import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/allergy.dart';
import 'medicine_draft.dart';
import 'medicines_controller.dart';

/// The answers to a new medicine, or with the id of one, the changes to it.
final newMedicineProvider = NotifierProvider.autoDispose.family<NewMedicine, MedicineDraft, String?>(NewMedicine.new);

/// What [NewMedicine.save] did. Without [rings] the phone does not allow notifications.
typedef SavedMedicine = ({Medicine medicine, bool rings});

class NewMedicine extends Notifier<MedicineDraft> {
  NewMedicine(this.id);
  final String? id;

  /// The same answers sent again after a lost connection add the medicine only once.
  String _key = newKey();

  @override
  MedicineDraft build() {
    final had = id == null ? null : ref.read(medicineProvider(id!));
    return had == null ? MedicineDraft(today: ref.read(clockProvider).now().indiaDay) : MedicineDraft.of(had);
  }

  void set(void Function(MedicineDraft draft) change) {
    change(state);
    _key = newKey();
    ref.notifyListeners();
  }

  /// The server first, then what stays on this phone: the count, the alert and the reminders.
  Future<SavedMedicine> save() async {
    final draft = state, server = ref.read(medicinesRepository), actions = ref.read(medicineActions);
    final stock = ref.read(stockProvider.notifier), id = this.id;
    final was = id == null ? null : ref.read(medicineProvider(id));
    final saved = id == null ? await server.add(draft.input, key: _key) : await server.change(id, draft.input);
    if (id == null && draft.left != null) {
      stock
        ..setLeft(saved.id, draft.left!)
        ..setAlert(saved.id, draft.alert);
    }
    return (medicine: saved, rings: await actions.remindOf(saved, was: was));
  }
}

/// The allergies on the medical ID the draft may touch. Null: they could not be read, so nothing was checked.
final clashesProvider = Provider.autoDispose.family<List<String>?, String?>((ref, id) {
  final allergies = ref.watch(medicalIdProvider).value?.allergies;
  final draft = ref.watch(newMedicineProvider(id));
  return allergies == null ? null : clashesOf(draft.name, draft.ingredient, allergies);
});
