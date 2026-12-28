import 'package:emd_core/emd_core.dart';

/// The measure of the app behind a key of the API. Null for one the app does not know: then its value still shows, under its key.
Measure? measureBehind(String key) {
  final id = switch (key) {
    'fasting_glucose' => 'glucose',
    'blood_pressure' => 'bp',
    _ => key,
  };
  return catalogue.where((m) => m.id == id).firstOrNull;
}
