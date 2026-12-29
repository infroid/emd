import '../mock_server.dart';
import 'care/claims.dart';
import 'care/files.dart';
import 'care/held_data.dart';
import 'care/rights.dart';
import 'care/sharing.dart';
import 'care/support.dart';

/// Insurance and claims, help, data rights, complaints, AI assistants and the one page for a doctor.
final Map<String, Handler> careHandlers = {
  ...claimsHandlers,
  ...filesHandlers,
  ...heldDataHandlers,
  ...rightsHandlers,
  ...sharingHandlers,
  ...supportHandlers,
};
