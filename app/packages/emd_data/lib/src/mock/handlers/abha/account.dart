import 'dart:convert';

import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'checks.dart';
import 'consents.dart';
import 'link.dart';

/// The account, its card and its address.
final Map<String, Handler> abhaAccountHandlers = {
  'getAbha': _counted,
  'createAbha': _create,
  'updateAbha': ifActive(_update),
  'unlinkAbha': ifLinked((c) {
    atAbdm(c)['account'] = overview(c).remove('account');
    return _counted(c);
  }),
  'getAbhaCard': ifLinked((c) => c.server.live<Json>('getAbhaCard')),
  'getAbhaAddressOptions': _addressOptions,
};

/// The addresses of other people.
const _taken = {'aarav@abdm', 'aarav.p@abdm', 'patel@abdm'};

/// The code on the card holds the address and the mobile too.
void changeAbha(Json account, Json fields) {
  account.addAll(fields);
  final mobile = account['mobile'] as String;
  account['qrContent'] = jsonEncode({
    ...jsonDecode(account['qrContent'] as String) as Json,
    'hid': account['address'],
    'mobile': mobile.substring(mobile.length - 10),
  });
}

/// The counts follow the lists. Without an ABHA there is nothing to count.
Json _counted(MockCall c) {
  final hasLists = linkedAbha(c) != null && !c.server.switches.empty;
  List<Json> list(String operation) => hasLists ? c.server.list(operation) : const [];
  return overview(c)
    ..['waitingRequestCount'] = hasLists ? waitingRequests(c).length : 0
    ..['facilityCount'] = list('listAbhaFacilities').where((f) => f['link'] == 'linked').length
    ..['recordCount'] = list('listAbhaRecords').length;
}

/// With a mobile alone nobody has looked at who the person is, so there is no `identityCheck`.
Object? _create(MockCall c) {
  final check = provenCheck(c, c.body['checkId']), address = _freeAddress(c, c.body['address']);
  check.used = true;
  final account = c.server.sample('createAbha') as Json;
  changeAbha(account..remove('identityCheck'), {
    'address': address,
    'mobile': check.mobile,
    'createdOn': c.now.indiaDay.iso,
    'createdWith': check.method,
    if (check.method != 'mobile') 'identityCheck': check.method,
  });
  linkAbha(c, account);
  return account;
}

Object? _update(MockCall c) {
  final account = activeAbha(c), address = c.body['address'];
  changeAbha(account, {
    'linkNewRecords': ?c.body['linkNewRecords'],
    if (address != null) 'address': _freeAddress(c, address),
  });
  return account;
}

/// Signing up has no ABHA yet, only the check that proves who asks.
Object? _addressOptions(MockCall c) {
  final checkId = c.ask('checkId'), wanted = c.ask('wanted');
  if (linkedAbha(c) == null && (checkId != null || !c.server.switches.empty)) provenCheck(c, checkId);
  final options = c.server.sample('getAbhaAddressOptions') as Json;
  return {
    'suggestions': [
      for (final address in options['suggestions'] as List)
        if (_isFree(c, address)) address,
    ],
    if (wanted != null) 'wantedIsFree': _isFree(c, _address(wanted)),
  };
}

String _address(Object? typed) {
  final address = '$typed'.trim().toLowerCase();
  if (!RegExp(r'^[a-z0-9.]{3,}@abdm$').hasMatch(address)) throw const No('address_invalid', status: 422);
  return address;
}

bool _isFree(MockCall c, Object? address) => !_taken.contains(address) && address != linkedAbha(c)?['address'];

String _freeAddress(MockCall c, Object? typed) {
  final address = _address(typed);
  return _isFree(c, address) ? address : throw const No('address_taken');
}
