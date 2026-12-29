import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the person decided about a paper that was read. It lives on the phone until it is saved.
@immutable
class Review {
  const Review({
    this.checked = const {},
    this.category,
    this.keepBoth = false,
    this.wrong = const {},
    this.saving = false,
  });

  /// The value as the person confirmed or corrected it, by field. Null: left blank.
  final Map<String, String?> checked;

  /// Null: as suggested.
  final RecordCategoryId? category;
  final bool keepBoth, saving;

  /// What the server found wrong, by field.
  final Map<String, String> wrong;

  Review copyWith({
    Map<String, String?>? checked,
    RecordCategoryId? category,
    bool? keepBoth,
    Map<String, String>? wrong,
    bool? saving,
  }) => Review(
    checked: checked ?? this.checked,
    category: category ?? this.category,
    keepBoth: keepBoth ?? this.keepBoth,
    wrong: wrong ?? this.wrong,
    saving: saving ?? this.saving,
  );

  /// Read without certainty and not looked at by the person. Saved like this it stays a draft.
  bool isOpen(RecordDraftField f) => f.unsure != null && !checked.containsKey(f.id);

  /// What is saved for a field now.
  String? valueOf(RecordDraftField f) => checked.containsKey(f.id) ? checked[f.id] : f.value;
}

final reviewProvider = NotifierProvider.autoDispose.family<ReviewNotifier, Review, String>(ReviewNotifier.new);

class ReviewNotifier extends Notifier<Review> {
  ReviewNotifier(this._draftId);
  final String _draftId;

  @override
  Review build() => const Review();

  /// An empty value means that the person could not read it either.
  void check(String fieldId, String value) => state = state.copyWith(
    checked: {...state.checked, fieldId: value.trim().isEmpty ? null : value.trim()},
    wrong: {...state.wrong}..remove(fieldId),
  );

  void choose(RecordCategoryId category) =>
      state = state.copyWith(category: category, wrong: {...state.wrong}..remove('category'));
  void keepBoth() => state = state.copyWith(keepBoth: true);

  /// The record it became. Null when fields are wrong: they are in [Review.wrong] then.
  Future<HealthRecord?> save(RecordCategoryId category, {bool originalOnly = false}) async {
    state = state.copyWith(saving: true, wrong: const {});
    try {
      return await ref
          .read(recordsRepository)
          .save(
            _draftId,
            SaveRecordDraftRequest(
              category: category,
              originalOnly: originalOnly,
              checks: [
                if (!originalOnly)
                  for (final MapEntry(:key, :value) in state.checked.entries)
                    RecordDraftCheck(fieldId: key, value: value),
              ],
            ),
          );
    } on Refused catch (e) {
      if (e.code != 'invalid_fields') rethrow;
      if (ref.mounted) state = state.copyWith(wrong: e.fields);
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
