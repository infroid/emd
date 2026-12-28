import '../mock_server.dart';
import 'abha/account.dart';
import 'abha/checks.dart';
import 'abha/children.dart';
import 'abha/consents.dart';
import 'abha/facilities.dart';

/// The ABHA of the person, what came in through it, and every consent to read their records.
final Map<String, Handler> abhaHandlers = {
  ...abhaAccountHandlers,
  ...abhaCheckHandlers,
  ...abhaChildrenHandlers,
  ...abhaConsentHandlers,
  ...abhaFacilityHandlers,
};
