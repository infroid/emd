import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/phone_number.dart';

/// How somebody comes in: a `SignInWay`, and what proves who they are when that is known already (the token of a link, an ABHA check).
typedef Arrival = ({String via, String? proof});

/// Asks Google or Apple who the person is. Null when they changed their mind. With the pretend server any text is a proof; a real one
/// needs the plugin of each.
final accountProof = Provider<Future<String?> Function(SignInWay way)>(
  (ref) =>
      (way) async => usesMock ? newKey() : null,
);

/// Signs in, once. Someone without an account gets a sign-up to finish.
final signInProvider = FutureProvider.autoDispose.family<SignInResult, Arrival>((ref, arrival) async {
  final way = SignInWay.values.where((w) => w.value == arrival.via).firstOrNull;
  var proof = arrival.proof;
  if (way == SignInWay.google || way == SignInWay.apple) proof ??= await ref.read(accountProof)(way!);
  if (way == null || proof == null) throw const Refused('proof_refused');
  return ref.read(personRepository).signIn(way, proof: proof, deviceName: _deviceName);
});

/// What the list of signed-in devices calls this phone.
String get _deviceName => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 'iPhone',
  TargetPlatform.android => 'Android phone',
  _ => 'This device',
};

/// The privacy notice that holds today. Nobody can agree to one that is not there.
final noticeInForceProvider = FutureProvider.autoDispose<NoticeVersion>((ref) async {
  final all = await ref.watch(noticeVersionsProvider.future), today = ref.read(clockProvider).now().indiaDay;
  bool holds(NoticeVersion n) => n.validFrom.since(today) <= 0 && (n.validUntil?.since(today) ?? 0) >= 0;
  return all.where((n) => n.kind == NoticeKind.privacyNotice && holds(n)).firstOrNull ?? (throw const ServerDown());
});

enum SignUpStep { number, consent, code }

/// What the person wrote and ticked so far. Nothing is ticked beforehand.
@immutable
class SignUpForm {
  const SignUpForm({
    required this.name,
    required this.country,
    required this.typed,
    this.ticked = const {},
    this.step = SignUpStep.number,
    this.code,
    this.busy = false,
  });
  final String name;
  final DialCode country;

  /// The number as it stands in the field, without the code of the country.
  final String typed;
  final Set<SignUpConsent> ticked;
  final SignUpStep step;

  /// The last code that was sent.
  final PhoneCode? code;

  /// The server has not answered yet. Until then nobody goes back, or the answer would open a page they have left.
  final bool busy;

  String get phone => fullNumber(country, typed);

  /// Being of age, and this use of health data. Health tips are not needed.
  bool get agreed => ticked.containsAll(const {SignUpConsent.adult, SignUpConsent.healthData});

  SignUpForm copyWith({
    String? name,
    DialCode? country,
    String? typed,
    Set<SignUpConsent>? ticked,
    SignUpStep? step,
    PhoneCode? code,
    bool? busy,
  }) => SignUpForm(
    name: name ?? this.name,
    country: country ?? this.country,
    typed: typed ?? this.typed,
    ticked: ticked ?? this.ticked,
    step: step ?? this.step,
    code: code ?? this.code,
    busy: busy ?? this.busy,
  );
}

final signUpForm = NotifierProvider.autoDispose.family<SignUpNotifier, SignUpForm, SignUp>(SignUpNotifier.new);

/// Number, consent, code. The number goes to the server only together with the consent, and a code is only sent after that.
class SignUpNotifier extends Notifier<SignUpForm> {
  SignUpNotifier(this.signUp);
  final SignUp signUp;

  PersonRepository get _people => ref.read(personRepository);

  @override
  SignUpForm build() {
    final (country, typed) = partsOfNumber(signUp.phone ?? '');
    return SignUpForm(name: signUp.name ?? '', country: country, typed: typed);
  }

  /// This very number was checked before, by ABHA or for an account that comes back.
  bool get checked => signUp.phoneChecked && state.phone == signUp.phone;

  void write({String? name, DialCode? country, String? typed}) =>
      state = state.copyWith(name: name, country: country, typed: typed);

  void tick(SignUpConsent consent, {required bool on}) =>
      state = state.copyWith(ticked: on ? {...state.ticked, consent} : ({...state.ticked}..remove(consent)));

  void goTo(SignUpStep step) => state = state.copyWith(step: step);

  void back() => state.busy ? null : goTo(SignUpStep.values[state.step.index - 1]);

  /// Keeps what was agreed to, and has the code sent. True: the number was checked before, so the account is open now.
  Future<bool> agree(NoticeVersion notice, {required String language}) => _alone(() async {
    final answer = await _people.agreeToSignUp(
      signUp.id,
      SignUpRequest(
        name: state.name.trim(),
        phone: state.phone,
        consents: [...state.ticked],
        noticeVersion: notice.version,
        noticeLanguage: AppLanguage.fromJson(language),
      ),
    );
    if (!ref.mounted) return false;
    if (answer.phoneChecked) {
      await _people.finishSignUp(signUp.id);
      return true;
    }
    if (!_codeIsNew) await sendCode();
    if (ref.mounted) goTo(SignUpStep.code);
    return false;
  });

  /// Another one for the same number is refused so soon, and the last one still works.
  bool get _codeIsNew =>
      state.code?.phone == state.phone && ref.read(clockProvider).now().isBefore(state.code!.resendAt);

  Future<PhoneCode> sendCode() async {
    final sent = await _people.sendPhoneCode(signUp.id);
    if (ref.mounted) state = state.copyWith(code: sent);
    return sent;
  }

  /// Opens the account and the session. A wrong code costs a try, also for whoever goes back and comes here again.
  Future<void> finish(String code) => _alone(() async {
    try {
      await _people.finishSignUp(signUp.id, code: code);
    } on Refused catch (e) {
      final sent = ref.mounted ? state.code : null;
      if (e.code == 'code_wrong') state = state.copyWith(code: sent?.withTries(sent.triesLeft - 1));
      if (e.code == 'code_locked') state = state.copyWith(code: sent?.withTries(0));
      rethrow;
    }
  });

  Future<T> _alone<T>(Future<T> Function() work) async {
    state = state.copyWith(busy: true);
    try {
      return await work();
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }
}

extension on PhoneCode {
  PhoneCode withTries(int left) => PhoneCode(phone: phone, expiresAt: expiresAt, resendAt: resendAt, triesLeft: left);
}
