import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';

/// What the person can hide from the people who answer an SOS. What hiding one means for them is for a clinician to confirm.
enum MedicalPart { allergies, conditions, medicines, contacts }

extension ShownParts on MedicalIdShown {
  bool shows(MedicalPart part) => switch (part) {
    MedicalPart.allergies => allergies,
    MedicalPart.conditions => conditions,
    MedicalPart.medicines => medicines,
    MedicalPart.contacts => contacts,
  };

  MedicalIdShown but(MedicalPart part, {required bool shown}) => MedicalIdShown(
    allergies: part == MedicalPart.allergies ? shown : allergies,
    conditions: part == MedicalPart.conditions ? shown : conditions,
    medicines: part == MedicalPart.medicines ? shown : medicines,
    contacts: part == MedicalPart.contacts ? shown : contacts,
  );
}

/// The Medical ID while it is changed. Height and weight stay as typed until it is saved.
@immutable
class MedicalDraft {
  const MedicalDraft({
    this.blood,
    this.allergies = const [],
    this.conditions = const [],
    this.height = '',
    this.weight = '',
  });
  MedicalDraft.of(MedicalId id)
    : this(
        blood: id.bloodGroup,
        allergies: id.allergies,
        conditions: id.conditions,
        height: plain(id.heightCm),
        weight: plain(id.weightKg),
      );
  final BloodGroup? blood;
  final List<String> allergies, conditions;
  final String height, weight;

  /// These limits only catch slips of the finger. For a clinician to confirm.
  static const heights = (40, 250), weights = (1, 400);

  static String plain(num? n) => n == null ? '' : '$n'.replaceFirst(RegExp(r'\.0$'), '');
  static num? _number(String text) => num.tryParse(text.trim().replaceAll(',', '.'));

  bool get heightFine => _fits(height, heights);
  bool get weightFine => _fits(weight, weights);
  static bool _fits(String text, (int, int) limits) {
    final n = _number(text);
    return text.trim().isEmpty || (n != null && n >= limits.$1 && n <= limits.$2);
  }

  /// The one that is pressed again is taken back: no blood group is better than a wrong one.
  MedicalDraft withBlood(BloodGroup group) => _but(blood: () => blood == group ? null : group);
  MedicalDraft withHeight(String text) => _but(height: text);
  MedicalDraft withWeight(String text) => _but(weight: text);

  List<String> listOf(MedicalPart part) => part == MedicalPart.allergies ? allergies : conditions;
  MedicalDraft add(MedicalPart part, String name) {
    final list = listOf(part), known = list.any((x) => x.toLowerCase() == name.toLowerCase());
    return known ? this : _withList(part, [...list, name]);
  }

  MedicalDraft remove(MedicalPart part, String name) => _withList(part, [...listOf(part)]..remove(name));
  MedicalDraft _withList(MedicalPart part, List<String> list) =>
      part == MedicalPart.allergies ? _but(allergies: list) : _but(conditions: list);

  MedicalDraft _but({
    BloodGroup? Function()? blood,
    List<String>? allergies,
    List<String>? conditions,
    String? height,
    String? weight,
  }) => MedicalDraft(
    blood: blood == null ? this.blood : blood(),
    allergies: allergies ?? this.allergies,
    conditions: conditions ?? this.conditions,
    height: height ?? this.height,
    weight: weight ?? this.weight,
  );

  bool sameAs(MedicalDraft other) =>
      blood == other.blood &&
      listEquals(allergies, other.allergies) &&
      listEquals(conditions, other.conditions) &&
      height.trim() == other.height &&
      weight.trim() == other.weight;

  MedicalIdRequest get request => MedicalIdRequest(
    bloodGroup: blood,
    allergies: allergies,
    conditions: conditions,
    heightCm: _number(height),
    weightKg: _number(weight),
  );
}
