import '../../mock_server.dart';
import '../abha/checks.dart';
import '../abha/link.dart';
import 'person.dart';

/// Signing up and in. The right code by email is 123456, and a Google or Apple proof is any text that was not used before.
///
/// "Create your account" leads to a sign-up and an account with nothing in it. "I already have an account" opens the one with the samples.
/// Whoever signs out had an account.
/// Google, Apple and ABHA always show that one person, a code by email only does with the address of the account.
final Map<String, Handler> signInHandlers = {
  'sendEmailCode': _sendCode,
  'verifyEmailCode': _verifyCode,
  'signIn': _signIn,
  'agreeToSignUp': _agree,
  'finishSignUp': _finish,
  'signOut': (c) {
    account(c)['open'] = true;
    c.server.list('listDevices').removeWhere((d) => d['thisDevice'] == true);
    return null;
  },
};

/// The last code of each address, by the address.
Map<String, Json> _codes(MockCall c) => c.server.keep('me.codes', () => <String, Json>{});

bool _before(MockCall c, Object? moment) => c.now.isBefore(DateTime.parse(moment as String));

// ── Showing who you are ──

Object? _sendCode(MockCall c) {
  final email = '${c.body['email']}'.trim().toLowerCase(), codes = _codes(c), last = codes[email];
  if (!isEmail(email)) throw const No('invalid_email', status: 422);
  if (last != null && _before(c, last['resendAt'])) throw const No('resend_too_early');
  final sent = c.server.keep('me.codesSent', () => <String, int>{});
  final key = '$email ${today(c)}', count = sent[key] ?? 0;
  if (count == 5) throw const No('too_many_codes');
  sent[key] = count + 1;
  return codes[email] = <String, dynamic>{
    'id': c.server.newId('code'),
    'email': email,
    'expiresAt': stamp(c.now.add(const Duration(minutes: 10))),
    'resendAt': stamp(c.now.add(const Duration(seconds: 30))),
    'triesLeft': 3,
  };
}

Object? _verifyCode(MockCall c) {
  final code = _codes(c).values.where((k) => k['id'] == c.path['codeId']).firstOrNull;
  if (code == null || !_before(c, code['expiresAt'])) throw const No('code_ended');
  final left = code['triesLeft'] as int;
  if (left == 0 || c.body['code'] != '123456') {
    if (left > 0) code['triesLeft'] = left - 1;
    throw No(left > 1 ? 'code_wrong' : 'code_locked');
  }
  // the right one counts once, and only as the proof that signing in takes
  _codes(c).remove(code['email']);
  _verified(c)[code['id'] as String] = code['email'] as String;
  return code;
}

/// The address behind each code that was right and not used yet.
Map<String, String> _verified(MockCall c) => c.server.keep('me.codesVerified', () => <String, String>{});

Object? _signIn(MockCall c) {
  final way = c.body['way'], email = _prove(c), mine = account(c);
  final said = c.server.switches.hasAccount, known = said || way != 'email_code' || email == mine['email'];
  final eraseOn = mine['eraseOn'] as String?;
  if (known && (mine['open'] == true || (said && eraseOn == null))) {
    mine['open'] = true;
    openDevice(c, c.body['deviceName']);
    return c.server.sample('signIn', 'signedIn');
  }
  final back = known && eraseOn != null && today(c).compareTo(eraseOn) < 0;
  final sample = back ? 'comingBack' : {'abha': 'abha', 'email_code': 'emailCode'}[way] ?? '';
  final answer = c.server.sample('signIn', sample) as Json, signUp = answer['signUp'] as Json;
  signUp['id'] = c.server.newId('signup');
  if (back) {
    signUp
      ..remove('email')
      ..addAll({'name': livePerson(c)['name'], 'email': ?mine['email'], 'phone': mine['phone']});
  }
  if (email != null) signUp['email'] = email;
  if (linkedAbha(c) case final abha? when way == 'abha') {
    signUp.addAll({'name': abha['name'], 'phone': abha['mobile'], 'phoneChecked': true});
  }
  // Only one at a time: this is one phone.
  _signUps(c)
    ..clear()
    ..add({
      ...signUp,
      'checkedPhone': signUp['phoneChecked'] == true ? signUp['phone'] : null,
      'back': back,
      'abha': way == 'abha' ? linkedAbha(c) : null,
      'deviceName': c.body['deviceName'],
    });
  return answer;
}

/// Refuses a proof that is wrong or was used. A code by email also proves an address.
String? _prove(MockCall c) {
  final way = c.body['way'], proof = '${c.body['proof']}'.trim();
  if (way == 'email_code') return _verified(c).remove(proof) ?? (throw const No('proof_refused'));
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
  signUp.addAll({...c.body, 'phoneChecked': phone == signUp['checkedPhone']});
  const shown = {'id', 'name', 'email', 'phone', 'phoneChecked'};
  return {
    for (final MapEntry(:key, :value) in signUp.entries)
      if (shown.contains(key)) key: value,
  };
}

Object? _finish(MockCall c) {
  final signUp = _signUp(c);
  if (signUp['consents'] == null) throw const No('consent_missing', status: 422);
  _signUps(c).clear();
  _openAccount(c, signUp);
  return c.server.sample('finishSignUp');
}

/// A new person has only what they just wrote. One who comes back finds their details as they were.
void _openAccount(MockCall c, Json signUp) {
  if (signUp['back'] != true) c.server.startEmpty();
  if (signUp['abha'] case final Json abha) linkAbha(c, abha);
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
