import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'confirm_controller.dart';
import 'widgets/sign_up_steps.dart';

/// Signs in with what the person brought along. Who has an account goes home, anyone else goes on with number, consent and code.
class ConfirmScreen extends ConsumerWidget {
  const ConfirmScreen({super.key, required this.via, required this.email, this.proof});

  /// The value of a `SignInWay`.
  final String via;

  /// Where the link went, for a person who came with one.
  final String email;

  /// The token of the link, or the id of the ABHA check. Google and Apple are asked here.
  final String? proof;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, signIn = signInProvider((via: via, proof: proof)), result = ref.watch(signIn);
    ref.listen(signIn, (_, next) {
      if (next.value?.session != null) context.start('home');
    });
    if (result.value?.signUp case final signUp?) return SignUpSteps(signUp);
    return EmdPage(
      head: EmdHead(w.startConfirm, leading: const BackKey()),
      children: [
        AsyncView(
          result,
          loading: w.startSigningIn,
          onRetry: () => ref.invalidate(signIn),
          refused: (code) => switch (code) {
            'link_ended' => _NotIn(email.isEmpty ? w.startLinkEnded : w.startLinkEndedTo(email)),
            'proof_refused' => _NotIn(w.startTryOther),
            _ => null,
          },
          builder: (_, _) => EmdLoading(w.startSigningIn, slow: w.slow),
        ),
      ],
    );
  }
}

class _NotIn extends StatelessWidget {
  const _NotIn(this.why);
  final String why;

  @override
  Widget build(BuildContext context) => EmdEmpty(
    context.words.startNotIn,
    obj: Obj.lock,
    words: why,
    action: context.words.startAgain,
    onAction: () => context.start('splash'),
  );
}
