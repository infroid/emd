import '../mock_server.dart';
import 'records/drafts.dart';
import 'records/lists.dart';
import 'records/shares.dart';

/// Papers and results: the lists, one record, adding a paper, sharing with a doctor, who saw what, the body map.
final Map<String, Handler> recordsHandlers = {...recordListHandlers, ...recordDraftHandlers, ...recordShareHandlers};
