import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The answers of a check-in while the patient gives them. Nothing is chosen beforehand.
@immutable
class CheckInAnswers {
  const CheckInAnswers({this.step = 0, this.feeling, this.symptoms = const {}, this.none = false, this.note = ''});
  final int step;
  final CheckInFeeling? feeling;
  final Set<CheckInSymptom> symptoms;

  /// "None of these". An empty list alone is no answer.
  final bool none;
  final String note;

  static const steps = 3;
  bool get isLast => step == steps - 1;
  bool get wasSent => step == steps;
  bool get canGoOn => switch (step) {
    0 => feeling != null,
    1 => none || symptoms.isNotEmpty,
    _ => true,
  };

  CheckInAnswers copyWith({
    int? step,
    CheckInFeeling? feeling,
    Set<CheckInSymptom>? symptoms,
    bool? none,
    String? note,
  }) => CheckInAnswers(
    step: step ?? this.step,
    feeling: feeling ?? this.feeling,
    symptoms: symptoms ?? this.symptoms,
    none: none ?? this.none,
    note: note ?? this.note,
  );
}

final checkInProvider = NotifierProvider.autoDispose.family<CheckIn, CheckInAnswers, String>(CheckIn.new);

class CheckIn extends Notifier<CheckInAnswers> {
  CheckIn(this.visitId);
  final String visitId;

  /// The same for every try with the same answers, so that a lost answer of the server does not make two check-ins.
  String _key = newKey();

  @override
  CheckInAnswers build() => const CheckInAnswers();

  void _change(CheckInAnswers next) {
    _key = newKey();
    state = next;
  }

  void feel(CheckInFeeling feeling) => _change(state.copyWith(feeling: feeling));
  void write(String note) => _change(state.copyWith(note: note));
  void chooseNone() => _change(state.copyWith(symptoms: const {}, none: !state.none));
  void flip(CheckInSymptom s) => _change(
    state.copyWith(
      none: false,
      symptoms: state.symptoms.contains(s) ? state.symptoms.difference({s}) : {...state.symptoms, s},
    ),
  );

  void next() => state = state.copyWith(step: state.step + 1);
  void before() => state = state.copyWith(step: state.step - 1);

  /// Only an answer of the server makes it sent.
  Future<void> send() async {
    final note = state.note.trim();
    await ref
        .read(myVisitsRepository)
        .sendCheckIn(
          visitId,
          SendCheckInRequest(
            feeling: state.feeling!,
            symptoms: state.symptoms.toList(),
            note: note.isEmpty ? null : note,
          ),
          key: _key,
        );
    if (ref.mounted) next();
  }
}
