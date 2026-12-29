import '../mock_call.dart';
import 'abha.dart';
import 'care.dart';
import 'clinic.dart';
import 'doctors.dart';
import 'emergency.dart';
import 'me.dart';
import 'medicines.dart';
import 'pharmacy.dart';
import 'records.dart';

/// Every operation that does more than answer its sample, one file per area.
final Map<String, Handler> handlers = {
  ...abhaHandlers,
  ...careHandlers,
  ...clinicHandlers,
  ...doctorsHandlers,
  ...emergencyHandlers,
  ...meHandlers,
  ...medicinesHandlers,
  ...pharmacyHandlers,
  ...recordsHandlers,
};
