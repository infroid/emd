import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How a symptom and a feeling are written and drawn, for the doctor and for the patient.
extension SymptomWords on BuildContext {
  String symptomOf(CheckInSymptom s) => words.symptom(s.name);
  String feelingOf(CheckInFeeling f) => words.feeling(f.name);
}

extension SymptomPicture on CheckInSymptom {
  Obj get obj => switch (this) {
    CheckInSymptom.dizzy => Obj.dizzy,
    CheckInSymptom.shakyOrSweaty => Obj.sweat,
    CheckInSymptom.nausea || CheckInSymptom.vomiting => Obj.queasy,
    CheckInSymptom.skippedDose => Obj.pillbottle,
    CheckInSymptom.fever => Obj.thermometer,
  };
}

extension FeelingPicture on CheckInFeeling {
  Obj get obj => switch (this) {
    CheckInFeeling.better => Obj.smile,
    CheckInFeeling.same => Obj.neutral,
    CheckInFeeling.worse => Obj.sad,
  };
}
