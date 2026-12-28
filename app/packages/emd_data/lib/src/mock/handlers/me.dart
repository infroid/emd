import '../mock_server.dart';
import 'me/inbox.dart';
import 'me/person.dart';
import 'me/sharing.dart';
import 'me/sign_in.dart';

final Map<String, Handler> meHandlers = {...signInHandlers, ...personHandlers, ...sharingHandlers, ...inboxHandlers};
