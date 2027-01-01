/// The only way for a screen to reach the API, the mock, or what is kept on the phone.
///
/// `areas/` reads and changes what the server knows, one file per area of the contract. `local/` is what never leaves the phone unless
/// the person shares it: readings, doses, reminders, the answers of the morning brief. `mock/` plays the server.
library;

export 'package:emd_api/emd_api.dart' hide EmdApi;

export 'src/areas/abha.dart';
export 'src/areas/care.dart';
export 'src/areas/clinic.dart';
export 'src/areas/clinic_code.dart';
export 'src/areas/clinic_page.dart';
export 'src/areas/consents.dart';
export 'src/areas/doctors.dart';
export 'src/areas/emergency.dart';
export 'src/areas/family.dart';
export 'src/areas/inbox.dart';
export 'src/areas/medicines.dart';
export 'src/areas/my_visits.dart';
export 'src/areas/person.dart';
export 'src/areas/pharmacy.dart';
export 'src/areas/record_shares.dart';
export 'src/areas/records.dart';
export 'src/areas/rights.dart';
export 'src/areas/visits.dart';
export 'src/clock.dart';
export 'src/local/care_day.dart';
export 'src/local/computer_files.dart';
export 'src/local/doses.dart';
export 'src/local/phone.dart';
export 'src/local/phone_tools.dart';
export 'src/local/plan.dart';
export 'src/local/readings.dart';
export 'src/mock/dose_check.dart';
export 'src/mock/medicine_check.dart' show allergyHits, allergyIsOnList, medicineIsKnown, sameMedicine;
export 'src/mock/mock_switches.dart';
export 'src/net/again.dart';
export 'src/net/api.dart' show SessionKeeper, mockServerProvider, newKey, sessionProvider, usesMock;
export 'src/net/connection.dart';
export 'src/net/failure.dart';
export 'src/net/paged.dart';
