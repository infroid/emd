import '../../mock_server.dart';
import '../abha/checks.dart';
import '../abha/link.dart';
import 'person.dart';

/// Signing up and in. The right code is 123456, and a Google or Apple proof is any text that was not used before.
///
/// The app starts without an account, so the first sign-in leads to a sign-up. Whoever signs out had an account.
/// Google, Apple and ABHA always show that one person, an email link only does with the address of the account.
final Map<String, Handler> signInHandlers = {
  'sendEmailLink': _sendLink,
  'signIn': _signIn,
  'agreeToSignUp': _agree,
  'sendPhoneCode': _sendCode,
  'finishSignUp': _finish,
  'signOut': (c) {
    account(c)['open'] = true;
    c.server.list('listDevices').removeWhere((d) => d['thisDevice'] == true);
    return null;
  },
};

/// The token in the last link, as the mail would bring it.
String? lastMailedToken(MockServer server) => _links(server).lastOrNull?['token'] as String?;

List<Json> _links(MockServer server) => server.keep('me.links', () => <Json>[]);

Json _times(MockCall c) => {
  'expiresAt': stamp(c.now.add(const Duration(minutes: 10))),
  'resendAt': stamp(c.now.add(const Duration(seconds: 30))),
};

bool _before(MockCall c, Object? moment) => c.now.isBefore(DateTime.parse(moment as String));

// ── Showing who you are ──

Object? _sendLink(MockCall c) {
  final email = '${c.body['email']}'.trim().toLowerCase();
  if (!isEmail(email)) throw const No('invalid_email', status: 422);
  final links = _links(c.server), sent = links.where((l) => l['email'] == email).toList();
  if (sent.isNotEmpty && _before(c, sent.last['resendAt'])) throw const No('resend_too_early');
  for (final old in sent) {
    old['ended'] = true;
  }
  final link = {'email': email, ..._times(c)};
  links.add({...link, 'token': c.server.newId('link')});
  return link;
}

Object? _signIn(MockCall c) {
  final way = c.body['way'], email = _prove(c), mine = account(c);
  final known = way != 'email_link' || email == mine['email'];
  if (known && mine['open'] == true) {
    openDevice(c, c.body['deviceName']);
    return c.server.sample('signIn', 'signedIn');
  }
  final eraseOn = mine['eraseOn'] as String?;
  final back = known && eraseOn != null && today(c).compareTo(eraseOn) < 0;
  final sample = back ? 'comingBack' : {'abha': 'abha', 'email_link': 'emailLink'}[way] ?? '';
  final answer = c.server.sample('signIn', sample) as Json, signUp = answer['signUp'] as Json;
  signUp['id'] = c.server.newId('signup');
  if (back) {
    signUp
      ..remove('email')
      ..addAll({'name': livePerson(c)['name'], 'email': ?mine['email'], 'phone': mine['phone']});
  }
  if (email != null) signUp['email'] = email;
  if (linkedAbha(c) case final abha? when way == 'abha') signUp.addAll({'name': abha['name'], 'phone': abha['mobile']});
  // Only one at a time: this is one phone.
  _signUps(c)
    ..clear()
    ..add({...signUp, 'checkedPhone': signUp['phone'], 'back': back, 'deviceName': c.body['deviceName']});
  return answer;
}

/// Refuses a proof that is wrong or was used. An email link also proves an address.
String? _prove(MockCall c) {
  final way = c.body['way'], proof = '${c.body['proof']}'.trim();
  if (way == 'email_link') {
    final link = _links(c.server).where((l) => l['token'] == proof).firstOrNull;
    if (link == null) throw const No('proof_refused');
    if (link['ended'] == true || !_before(c, link['expiresAt'])) throw const No('link_ended');
    link['ended'] = true;
    return link['email'] as String;
  }
  final checks = c.server.keep('abha.checks', () => <String, AbhaCheckState>{});
  final wrong = way == 'abha' ? checks[proof]?.verified != true : proof.isEmpty;
  if (wrong || !c.server.keep('me.usedProofs', () => <String>{}).add(proof)) throw const No('proof_refused');
  return null;
}

// ── Signing up ──

List<Json> _signUps(MockCall c) => c.server.keep('me.signUps', () => <Json>[]);
Json _signUp(MockCall c) =>
    _signUps(c).firstWhere((s) => s['id'] == c.path['signUpId'], orElse: () => throw const No('sign_up_ended'));

Object? _agree(MockCall c) {
  final signUp = _signUp(c), phone = c.body['phone'], ticked = c.body['consents'] as List;
  final fields = {'name': ?emptyFault(c.body['name']), 'phone': ?phoneFault(phone)};
  if (fields.isNotEmpty) throw No.fields(fields);
  if (!ticked.contains('adult') || !ticked.contains('health_data')) throw const No('consent_missing', status: 422);
  if (phone != signUp['phone']) signUp.remove('code');
  signUp.addAll({...c.body, 'phoneChecked': phone == signUp['checkedPhone']});
  const shown = {'id', 'name', 'email', 'phone', 'phoneChecked'};
  return {
    for (final MapEntry(:key, :value) in signUp.entries)
      if (shown.contains(key)) key: value,
  };
}

Object? _sendCode(MockCall c) {
  final signUp = _signUp(c), last = signUp['code'] as Json?;
  if (signUp['consents'] == null) throw const No('consent_missing', status: 422);
  if (last != null && _before(c, last['resendAt'])) throw const No('resend_too_early');
  final sent = c.server.keep('me.codesSent', () => <String, int>{});
  final key = '${signUp['phone']} ${today(c)}', count = sent[key] ?? 0;
  if (count == 5) throw const No('too_many_codes');
  sent[key] = count + 1;
  return signUp['code'] = <String, dynamic>{'phone': signUp['phone'], ..._times(c), 'triesLeft': 3};
}

Object? _finish(MockCall c) {
  final signUp = _signUp(c);
  if (signUp['consents'] == null) throw const No('consent_missing', status: 422);
  if (signUp['phoneChecked'] != true) _checkCode(c, signUp['code'] as Json?);
  _signUps(c).clear();
  _openAccount(c, signUp);
  return c.server.sample('finishSignUp');
}

void _checkCode(MockCall c, Json? sent) {
  final typed = c.body['code'];
  if (sent == null || typed == null) throw const No('code_missing');
  if (!_before(c, sent['expiresAt'])) throw const No('code_expired');
  final left = sent['triesLeft'] as int;
  if (left > 0 && typed == '123456') return;
  if (left > 0) sent['triesLeft'] = left - 1;
  throw No(left > 1 ? 'code_wrong' : 'code_locked');
}

/// A new person has only what they just wrote. One who comes back finds their details as they were.
void _openAccount(MockCall c, Json signUp) {
  final person = livePerson(c), settings = c.server.live<Json>('getSettings');
  if (signUp['back'] != true) person.removeWhere((field, _) => field != 'id');
  person.addAll({'name': signUp['name'], 'email': ?signUp['email'], 'phone': signUp['phone']});
  settings['language'] = signUp['noticeLanguage'];
  (settings['notifications'] as Json)['healthTips'] = (signUp['consents'] as List).contains('health_tips');
  account(c)
    ..clear()
    ..addAll({'open': true, 'email': signUp['email'], 'phone': signUp['phone']});
  c.server.list('listDevices').clear();
  openDevice(c, signUp['deviceName']);
}
