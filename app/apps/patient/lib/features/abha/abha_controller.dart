import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/phone_number.dart';

/// The pages of getting an ABHA, in their order.
enum AbhaStep { way, number, code, address, done }

/// What the person wrote and agreed to so far. The consent is never ticked beforehand.
@immutable
class AbhaForm {
  const AbhaForm({
    this.step = AbhaStep.way,
    this.way = AbhaCheckMethod.aadhaar,
    this.typed = const {},
    this.agreed = false,
    this.check,
    this.account,
  });
  final AbhaStep step;
  final AbhaCheckMethod way;
  final Map<AbhaCheckMethod, String> typed;

  /// The National Health Authority may check who the person is.
  final bool agreed;

  /// The last code that was sent.
  final AbhaCheck? check;

  /// There once the ABHA is linked or created.
  final AbhaAccount? account;

  /// An ABHA that exists already, instead of a new one.
  bool get linking => way == AbhaCheckMethod.abhaNumber || way == AbhaCheckMethod.abhaAddress;
  String get written => typed[way] ?? '';
  bool get fits => idFits(way, written);

  AbhaForm copyWith({
    AbhaStep? step,
    AbhaCheckMethod? way,
    Map<AbhaCheckMethod, String>? typed,
    bool? agreed,
    AbhaCheck? check,
    AbhaAccount? account,
  }) => AbhaForm(
    step: step ?? this.step,
    way: way ?? this.way,
    typed: typed ?? this.typed,
    agreed: agreed ?? this.agreed,
    check: check ?? this.check,
    account: account ?? this.account,
  );
}

/// Without spaces and dashes, as the server compares it.
String _bare(AbhaCheckMethod way, String typed) => way == AbhaCheckMethod.mobile
    ? fullNumber(DialCode.india, typed)
    : typed.replaceAll(RegExp(r'[\s\-]'), '').toUpperCase();

final _forms = {
  AbhaCheckMethod.aadhaar: RegExp(r'^\d{12}$'),
  AbhaCheckMethod.drivingLicence: RegExp(r'^[A-Z]{2}\d{13}$'),
  AbhaCheckMethod.pan: RegExp(r'^[A-Z]{5}\d{4}[A-Z]$'),
  AbhaCheckMethod.abhaNumber: RegExp(r'^\d{14}$'),
  AbhaCheckMethod.abhaAddress: RegExp(r'^[A-Z0-9.]{3,}@ABDM$'),
};

/// Whether it can be such a number at all. Whether it is the person's own, only a code can tell.
bool idFits(AbhaCheckMethod way, String typed) {
  final bare = _bare(way, typed);
  return way == AbhaCheckMethod.mobile ? isPhoneNumber(bare) : _forms[way]!.hasMatch(bare);
}

/// True: it is about linking an ABHA that exists, from the first page on.
final abhaForm = NotifierProvider.autoDispose.family<AbhaFormNotifier, AbhaForm, bool>(AbhaFormNotifier.new);

/// Who the person is, the code, and for a new ABHA its address. Nothing is linked or created before the code was right.
class AbhaFormNotifier extends Notifier<AbhaForm> {
  AbhaFormNotifier(this.linksOnly);
  final bool linksOnly;

  AbhaRepository get _abha => ref.read(abhaRepository);

  @override
  AbhaForm build() =>
      linksOnly ? const AbhaForm(step: AbhaStep.number, way: AbhaCheckMethod.abhaNumber) : const AbhaForm();

  /// How many pages there are, and on which one the person stands. Linking has no address to choose.
  (int at, int all) get place {
    final skipped = linksOnly ? 1 : 0;
    return (state.step.index + 1 - skipped, (state.linking ? 3 : 4) - skipped);
  }

  /// Back leaves the form on its first page, and at the end.
  bool get isFirst => state.step == AbhaStep.done || state.step == (linksOnly ? AbhaStep.number : AbhaStep.way);

  void choose(AbhaCheckMethod way) => state = state.copyWith(way: way, step: AbhaStep.number, agreed: false);

  /// Between the number and the address of the same ABHA. What was agreed to is the same for both.
  void linkBy(AbhaCheckMethod way) => state = state.copyWith(way: way);
  void write(String typed) => state = state.copyWith(typed: {...state.typed, state.way: typed});
  void agree({required bool on}) => state = state.copyWith(agreed: on);
  void goTo(AbhaStep step) => state = state.copyWith(step: step);

  /// The code was used up, so the address step goes back to the number too.
  void back() => goTo(state.step == AbhaStep.number ? AbhaStep.way : AbhaStep.number);

  /// The server only gets the number together with the consent.
  Future<void> send() async {
    final goal = state.linking ? AbhaCheckGoal.link : AbhaCheckGoal.create;
    final check = await _abha.startCheck(goal, state.way, _bare(state.way, state.written), consented: state.agreed);
    if (ref.mounted) state = state.copyWith(check: check, step: AbhaStep.code);
  }

  Future<AbhaCheck> again() async {
    final check = await _abha.resendCode(state.check!.id);
    if (ref.mounted) state = state.copyWith(check: check);
    return check;
  }

  /// A person has only one ABHA. When ABDM finds theirs it is linked, and there is no address to choose.
  Future<AbhaCheck> verify(String code) async {
    final check = await _abha.verifyCode(state.check!.id, code);
    if (ref.mounted) state = state.copyWith(check: check, account: check.account);
    return check;
  }

  Future<void> create(String address) async {
    final account = await _abha.create(checkId: state.check!.id, address: address);
    if (ref.mounted) state = state.copyWith(account: account, step: AbhaStep.done);
  }
}
