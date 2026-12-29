import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import '../abha/account.dart';
import '../abha/consents.dart';
import '../abha/link.dart';
import '../care/sharing.dart' show stopsOfSharing;
import 'person.dart';

/// What others share with the person, ending what the person shares, and closing the account.
final Map<String, Handler> sharingHandlers = {
  'getFamily': (c) => {...c.server.live<Json>('getFamily'), 'shares': _incoming(c).where((s) => _lasts(c, s)).toList()},
  'getSharedRecords': (c) {
    final share = c.server.find(_incoming(c), c.path['shareId']);
    if (!_lasts(c, share)) throw const No('share_ended');
    return {...c.server.live<Json>('getSharedRecords'), 'share': share};
  },
  'stopAllSharing': (c) => {'endedIds': _endSharing(c), 'stoppedAt': stamp(c.now)},
  'deleteAccount': _delete,
};

List<Json> _incoming(MockCall c) => (c.server.live<Json>('getFamily')['shares'] as List).cast<Json>();
bool _lasts(MockCall c, Json share) => DateTime.parse(share['endsAt'] as String).isAfter(c.now);

/// Ends what the person gives to others. A share of records and its consent have the same id, which is answered once.
List<Object?> _endSharing(MockCall c) {
  stopsOfSharing(c).add(c.now);
  final ended = <Object?>{};
  for (final consent in [...consentsNow(c)]) {
    endConsent(c, consent, 'stopped');
    ended.add(consent['id']);
  }
  for (final operation in const ['listRecordShares', 'listDoctorViews', 'listAiAssistants', 'listCarers']) {
    final given = c.server.list(operation), lasting = given.where((x) => _lasts(c, x)).toList();
    ended.addAll(lasting.map((x) => x['id']));
    if (operation == 'listRecordShares') {
      c.server.keep('stoppedShares', () => <Json>[]).addAll([
        for (final share in lasting) share..['stoppedAt'] = stamp(c.now),
      ]);
    }
    given.clear();
  }
  return ended.toList();
}

/// The person can come back until `eraseOn`, but shares, consents and the link to ABHA stay ended.
Object? _delete(MockCall c) {
  _endSharing(c);
  if (linkedAbha(c) != null) abhaAccountHandlers['unlinkAbha']!(c);
  (c.server.live<Json>('getSettings')['privacy'] as Json)['research'] = false;
  c.server.list('listDevices').clear();
  final eraseOn = c.now.indiaDay.add(14).iso, closed = c.server.keep('me.closed', () => <String>[])..add(eraseOn);
  account(c)
    ..['open'] = false
    ..['eraseOn'] = eraseOn;
  return {'reference': 'ER-${4120 + closed.length}', 'closedAt': stamp(c.now), 'eraseOn': eraseOn};
}
