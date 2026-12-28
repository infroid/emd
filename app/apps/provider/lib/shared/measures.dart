import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

/// The measure of the app behind a key of the API. Null for one the app does not know: then its value still shows, under its key.
Measure? measureBehind(String key) {
  final id = switch (key) {
    'fasting_glucose' => 'glucose',
    'blood_pressure' => 'bp',
    'dizziness' => 'dizzy',
    _ => key,
  };
  return catalogue.where((m) => m.id == id).firstOrNull;
}

extension MeasuredWords on BuildContext {
  String measureNameOf(String key) => measureBehind(key)?.name.of(say.locale) ?? key;

  /// "7.4" or "138/86".
  String measured(String key, num value, [num? second]) =>
      [value, ?second].map((v) => say.number(v, decimals: measureBehind(key)?.decimals ?? 1)).join('/');
}
