import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';

/// The person, their Medical ID, the contacts, the settings and the devices.
final Map<String, Handler> personHandlers = {
  'getPerson': _person,
  'savePerson': _savePerson,
  'saveMedicalId': _saveMedicalId,
  'setMedicalIdShown': (c) => c.server.live<Json>('getMedicalId')..['shown'] = c.body,
  'addContact': _addContact,
  'changeContact': _changeContact,
  'removeContact': _removeContact,
  'changeSettings': (c) => c.server.live<Json>('getSettings')..addAll(c.body),
  'listDevices': (c) {
    final devices = c.server.list('listDevices');
    for (final d in devices) {
      if (d['thisDevice'] == true) d['lastUsedAt'] = stamp(c.now);
    }
    return devices;
  },
  'signOutOtherDevices': (c) => c.server.list('listDevices')..removeWhere((d) => d['thisDevice'] != true),
};

/// Whether there is an account, and the address and number that were checked for it. After deleting: `eraseOn`.
Json account(MockCall c) => c.server.keep('me.account', () {
  final person = c.server.sample('getPerson') as Json;
  return {'open': false, 'email': person['email'], 'phone': person['phone']};
});

Json livePerson(MockCall c) => c.server.live('getPerson', c.server.switches.empty ? 'new' : '');

/// Makes this the device that is signed in, on top of the others.
void openDevice(MockCall c, Object? name) => c.server.list('listDevices')
  ..removeWhere((d) => d['thisDevice'] == true)
  ..insert(0, {'id': c.server.newId('device'), 'name': name, 'thisDevice': true, 'lastUsedAt': stamp(c.now)});

/// Today in India, as `2026-06-12`.
String today(MockCall c) => c.now.indiaDay.iso;

// ── What is wrong with a field, or null ──

String? emptyFault(Object? text) => '${text ?? ''}'.trim().isEmpty ? 'required' : null;

/// With country code and no spaces: +910000000010.
String? phoneFault(Object? phone) {
  if (emptyFault(phone) case final empty?) return empty;
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch('$phone') ? null : 'invalid';
}

bool isEmail(String text) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]+$').hasMatch(text);

// ── Details and Medical ID ──

/// The rows for ABHA and insurance follow their own areas. The main doctor is written here by `setMainDoctor`.
Object? _person(MockCall c) {
  if (c.server.switches.empty) return livePerson(c);
  final abha = c.server.live<Json>('getAbha')['account'] as Json?;
  final number = abha?['number'] as String?, policy = c.server.list('listInsurancePolicies').firstOrNull;
  return livePerson(c)
    ..remove('abhaNumberEnd')
    ..remove('insurer')
    ..addAll({'abhaNumberEnd': ?number?.substring(number.length - 4), 'insurer': ?policy?['insurer']});
}

Object? _savePerson(MockCall c) {
  final b = c.body, birthDate = b['birthDate'] as String?;
  final fields = {
    'name': ?emptyFault(b['name']),
    'phone': ?phoneFault(b['phone']),
    if (b['email'] case final String email when !isEmail(email)) 'email': 'invalid',
    if (birthDate != null && birthDate.compareTo(today(c)) > 0) 'birthDate': 'in_future',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
  livePerson(c)
    ..removeWhere((field, _) => field != 'id' && field != 'mainDoctor')
    ..addAll(b);
  return _person(c);
}

/// The limits only catch slips of the finger. For a clinician to confirm.
Object? _saveMedicalId(MockCall c) {
  bool outside(String field, num min, num max) {
    final value = c.body[field] as num?;
    return value != null && (value < min || value > max);
  }

  final fields = {
    if (outside('heightCm', 40, 250)) 'heightCm': 'out_of_range',
    if (outside('weightKg', 1, 400)) 'weightKg': 'out_of_range',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
  return c.server.live<Json>('getMedicalId')
    ..removeWhere((field, _) => field != 'shown')
    ..addAll(c.body);
}

// ── Contacts. Exactly one is called first, and stands on top ──

List<Json> _contacts(MockCall c) => c.server.list('listContacts');

void _checkContact(MockCall c) {
  final letters = RegExp(r'[\p{L}\p{M}]', unicode: true).allMatches('${c.body['name'] ?? ''}').length;
  final fields = {if (letters < 2) 'name': 'required', 'phone': ?phoneFault(c.body['phone'])};
  if (fields.isNotEmpty) throw No.fields(fields);
}

Object? _addContact(MockCall c) {
  _checkContact(c);
  final added = {'id': c.server.newId('contact'), ...c.body};
  return _ordered(_contacts(c)..add(added), added);
}

Object? _changeContact(MockCall c) {
  final all = _contacts(c), contact = c.server.find(all, c.path['contactId']);
  _checkContact(c);
  return _ordered(all, contact..addAll(c.body));
}

Object? _removeContact(MockCall c) {
  final all = _contacts(c), contact = c.server.find(all, c.path['contactId']);
  if (all.length == 1) throw const No('last_contact');
  return _ordered(all..remove(contact), contact);
}

/// Puts the one who is called first on top: [changed] if it asks for it, else who had it, else the next one.
List<Json> _ordered(List<Json> all, Json changed) {
  bool asks(Json x) => x['callFirst'] == true;
  final others = all.where((x) => x != changed);
  final first = asks(changed) && all.contains(changed) ? changed : others.where(asks).firstOrNull ?? others.firstOrNull;
  if (first == null) return all..single['callFirst'] = true;
  all
    ..remove(first)
    ..insert(0, first);
  for (final x in all) {
    x['callFirst'] = x == first;
  }
  return all;
}
