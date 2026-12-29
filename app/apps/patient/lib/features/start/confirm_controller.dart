import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/phone_number.dart';

/// How somebody comes in: a `SignInWay`, and what proves who they are when that is known already (a code by email or an ABHA check that was right).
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

enum SignUpStep { number, consent }

/// What the person wrote and ticked so far. Nothing is ticked beforehand.
@immutable
class SignUpForm {
  const SignUpForm({
    required this.name,
    required this.country,
    required this.typed,
    this.ticked = const {},
    this.step = SignUpStep.number,
    this.busy = false,
  });
  final String name;
  final DialCode country;

  /// The number as it stands in the field, without the code of the country.
  final String typed;
  final Set<SignUpConsent> ticked;
  final SignUpStep step;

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
    bool? busy,
  }) => SignUpForm(
    name: name ?? this.name,
    country: country ?? this.country,
    typed: typed ?? this.typed,
    ticked: ticked ?? this.ticked,
    step: step ?? this.step,
    busy: busy ?? this.busy,
  );
}

final signUpForm = NotifierProvider.autoDispose.family<SignUpNotifier, SignUpForm, SignUp>(SignUpNotifier.new);

/// Number, then consent. The number goes to the server only together with the consent. It is a way to reach the person and proves nothing.
class SignUpNotifier extends Notifier<SignUpForm> {
  SignUpNotifier(this.signUp);
  final SignUp signUp;

  PersonRepository get _people => ref.read(personRepository);

  @override
  SignUpForm build() {
    final (country, typed) = partsOfNumber(signUp.phone ?? '');
    return SignUpForm(name: signUp.name ?? '', country: country, typed: typed);
  }

  /// ABHA checked this very number.
  bool get checked => signUp.phoneChecked && state.phone == signUp.phone;

  void write({String? name, DialCode? country, String? typed}) =>
      state = state.copyWith(name: name, country: country, typed: typed);

  void tick(SignUpConsent consent, {required bool on}) =>
      state = state.copyWith(ticked: on ? {...state.ticked, consent} : ({...state.ticked}..remove(consent)));

  void goTo(SignUpStep step) => state = state.copyWith(step: step);

  void back() => state.busy ? null : goTo(SignUpStep.values[state.step.index - 1]);

  /// Keeps what was agreed to, and opens the account and the session.
  Future<void> agree(NoticeVersion notice, {required String language}) => _alone(() async {
    await _people.agreeToSignUp(
      signUp.id,
      SignUpRequest(
        name: state.name.trim(),
        phone: state.phone,
        consents: [...state.ticked],
        noticeVersion: notice.version,
        noticeLanguage: AppLanguage.fromJson(language),
      ),
    );
    if (ref.mounted) await _people.finishSignUp(signUp.id);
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
