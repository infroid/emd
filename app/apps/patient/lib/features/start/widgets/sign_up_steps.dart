import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/code_sheet.dart';
import '../../../shared/phone_number.dart';
import '../confirm_controller.dart';
import 'consent_step.dart';
import 'number_step.dart';

/// One question at a time. Back goes one step back, and what was written stays.
class SignUpSteps extends ConsumerWidget {
  const SignUpSteps(this.signUp, {super.key});
  final SignUp signUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(signUpForm(signUp).select((form) => form.step));
    return PopScope(
      canPop: step == SignUpStep.number,
      onPopInvokedWithResult: (gone, _) => gone ? null : ref.read(signUpForm(signUp).notifier).back(),
      child: switch (step) {
        SignUpStep.number => NumberStep(signUp),
        SignUpStep.consent => ConsentStep(signUp),
        SignUpStep.code => _CodeStep(signUp),
      },
    );
  }
}

/// Where the person stands. A number that was checked before needs no code, so there are only two steps.
class StepsBar extends ConsumerWidget {
  const StepsBar(this.signUp, {super.key});
  final SignUp signUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = ref.watch(signUpForm(signUp)).step.index + 1,
        all = ref.read(signUpForm(signUp).notifier).checked ? 2 : 3;
    return EmdSteps(at: at, of: all, label: context.words.startStep(at, all));
  }
}

/// Says why a step did not work. A sign-up that is over starts again from the first page.
void sayStepFailure(BuildContext context, Failure e) {
  final w = context.words;
  if (e case Refused(code: 'sign_up_ended')) context.start('splash');
  context.toastFailure(
    e,
    refused: (code) => switch (code) {
      'sign_up_ended' => w.startEnded,
      'invalid_fields' => w.startCheckNumber,
      'resend_too_early' => w.codeTooSoon,
      'too_many_codes' => w.codeTooMany,
      _ => null,
    },
  );
}

class _CodeStep extends ConsumerWidget {
  const _CodeStep(this.signUp);
  final SignUp signUp;

  SentCode _sent(PhoneCode code) => SentCode(
    to: sayNumber(code.phone),
    expiresAt: code.expiresAt,
    resendAt: code.resendAt,
    triesLeft: code.triesLeft,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.read(signUpForm(signUp).notifier);
    return CodeAsk(
      _sent(ref.read(signUpForm(signUp)).code!),
      titled: true,
      check: (code) async {
        try {
          await form.finish(code);
        } on Refused catch (e) {
          if (e.code != 'sign_up_ended') rethrow;
          if (context.mounted) sayStepFailure(context, e);
          return;
        }
        if (context.mounted) context.start('home');
      },
      again: () async => _sent(await form.sendCode()),
      onChange: () => form.goTo(SignUpStep.number),
      builder: (context, fields, button) => EmdPage(
        head: EmdHead(context.words.startConfirm, leading: BackKey(onPressed: form.back)),
        foot: EmdFoot(children: [button]),
        children: [StepsBar(signUp), fields],
      ),
    );
  }
}
