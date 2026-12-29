import '../../mock_server.dart';
import '../me/person.dart' as me;
import 'account.dart';
import 'consents.dart';
import 'facilities.dart';
import 'link.dart';

/// One-time codes. The right one is always 123456.
final Map<String, Handler> abhaCheckHandlers = {
  'startAbhaCheck': _start,
  'resendAbhaCode': (c) {
    final check = _check(c);
    if (check.isFresh(c)) throw const No('too_soon');
    return _send(c, check);
  },
  'verifyAbhaCode': _verify,
};

/// One check. [who] is enough to know the same number again, the number itself is not kept.
class AbhaCheckState {
  AbhaCheckState({required this.who, required this.goal, required this.method, required this.mobile});
  final int who;
  final String goal, method, mobile;

  /// What the app sees of it.
  final Json shown = {};
  int codesSent = 0;

  /// An ABHA came out of it, so it proves nothing any more.
  bool used = false;

  bool get verified => shown['verified'] == true;

  /// The last code went out less than 30 seconds ago.
  bool isFresh(MockCall c) => c.now.isBefore(DateTime.parse(shown['resendAt'] as String));
}

/// The check behind a new ABHA.
AbhaCheckState provenCheck(MockCall c, Object? id) {
  final check = _checks(c)[id];
  if (check == null || check.goal != 'create' || !check.verified || check.used) throw const No('check_not_verified');
  return check;
}

const _methods = {
  'create': {'aadhaar', 'mobile', 'driving_licence', 'pan'},
  'link': {'abha_number', 'abha_address'},
  'change_mobile': {'mobile'},
  'deactivate': {'abha_number'},
  'delete': {'abha_number'},
};

/// What each looks like in capitals, without spaces and dashes.
const _forms = {
  'aadhaar': r'^\d{12}$',
  'mobile': r'^(\+[1-9]\d{9,14}|\d{10})$',
  'driving_licence': r'^[A-Z]{2}\d{13}$',
  'pan': r'^[A-Z]{5}\d{4}[A-Z]$',
  'abha_number': r'^\d{14}$',
  'abha_address': r'^[A-Z0-9.]{3,}@ABDM$',
};

Map<String, AbhaCheckState> _checks(MockCall c) => c.server.keep('abha.checks', () => <String, AbhaCheckState>{});
AbhaCheckState _check(MockCall c) => _checks(c)[c.path['checkId']] ?? (throw const No.notFound('code_ended'));
String _plain(Object? id) => '$id'.replaceAll(RegExp(r'[\s\-()]'), '').toUpperCase();

/// The ABHA of the person, also when it is only on ABDM.
Json? _known(MockCall c) => (linkedAbha(c) ?? atAbdm(c)['account']) as Json?;

Object? _start(MockCall c) {
  final goal = c.body['goal'] as String, method = c.body['method'] as String, id = _plain(c.body['idValue']);
  if (c.body['consented'] != true) throw const No('consent_missing', status: 422);
  if (!_methods[goal]!.contains(method) || !RegExp(_forms[method]!).hasMatch(id)) {
    throw const No('id_invalid', status: 422);
  }
  _allow(c, goal, id);
  final who = Object.hash(goal, id), checks = _checks(c);
  final running = checks.values.where((k) => k.who == who && !k.verified).firstOrNull;
  if (running != null) return running.isFresh(c) ? running.shown : _send(c, running);
  final known = (_known(c) ?? c.server.sample('createAbha')) as Json;
  final typed = id.startsWith('+') ? id : '+91$id', mobile = method == 'mobile' ? typed : known['mobile'] as String;
  final check = AbhaCheckState(who: who, goal: goal, method: method, mobile: mobile), checkId = c.server.newId('check');
  check.shown.addAll({
    'id': checkId,
    'goal': goal,
    'mobileEnding': mobile.substring(mobile.length - 4),
    'verified': false,
  });
  checks[checkId] = check;
  return _send(c, check);
}

void _allow(MockCall c, String goal, String id) {
  if (goal == 'create' || goal == 'link') {
    if (_signedIn(c) && linkedAbha(c)?['status'] == 'active') throw const No('already_linked');
    if (goal == 'link' && atAbdm(c)['deleted'] == true) throw const No.notFound('id_not_found');
    return;
  }
  // A deactivated ABHA can still be deleted.
  final account = goal == 'delete' ? linkedAbha(c) ?? (throw const No('abha_not_linked')) : activeAbha(c);
  if (goal != 'change_mobile' && _plain(account['number']) != id) throw const No('not_your_abha');
}

/// Who signs in with an ABHA has no session yet, and may use the one that is linked. The call does not say if there is
/// a session, but the area me knows.
bool _signedIn(MockCall c) =>
    me.account(c)['open'] == true && c.server.list('listDevices').any((d) => d['thisDevice'] == true);

/// Sends a code. The one before it no longer works.
Json _send(MockCall c, AbhaCheckState check) {
  if (check.codesSent == 5) throw const No('too_many_codes');
  check.codesSent++;
  return check.shown
    ..['expiresAt'] = stamp(c.now.add(const Duration(minutes: 10)))
    ..['resendAt'] = stamp(c.now.add(const Duration(seconds: 30)))
    ..['triesLeft'] = 3;
}

/// Entering the right code again gives the same answer, for an app that lost the first one.
Object? _verify(MockCall c) {
  final check = _check(c), shown = check.shown, left = shown['triesLeft'] as int;
  if (left == 0) throw const No('code_locked');
  if (!check.verified && !c.now.isBefore(DateTime.parse(shown['expiresAt'] as String))) throw const No('code_ended');
  if (c.body['code'] != '123456') {
    shown['triesLeft'] = left - 1;
    throw No(left == 1 ? 'code_locked' : 'wrong_code');
  }
  if (!check.verified) _finish(c, check);
  shown['verified'] = true;
  return {...shown, 'account': ?linkedAbha(c)};
}

void _finish(MockCall c, AbhaCheckState check) {
  final known = _known(c);
  switch (check.goal) {
    case 'create':
      // A person has only one ABHA, so the one they have is linked and there is no address to choose.
      check.used = known != null;
      if (known != null) linkAbha(c, known);
    case 'link':
      linkAbha(c, known ?? c.server.sample('verifyAbhaCode', 'link')['account'] as Json);
    case 'change_mobile':
      changeAbha(activeAbha(c), {'mobile': check.mobile});
    case 'deactivate':
      activeAbha(c)['status'] = 'deactivated';
    case 'delete':
      _delete(c);
  }
}

/// Gone from ABDM for good, and with it every consent and every link to a hospital or lab.
void _delete(MockCall c) {
  overview(c).remove('account');
  atAbdm(c)
    ..clear()
    ..['deleted'] = true;
  for (final consent in [...consentsNow(c)]) {
    endConsent(c, consent, 'stopped');
  }
  for (final facility in [...c.server.list('listAbhaFacilities')]) {
    dropFacility(c, facility);
  }
  c.server.list('listConsentRequests').clear();
  c.server.list('listAbhaRecords').clear();
}
