import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/code_sheet.dart';

/// Where the code goes.
class EmailStep extends ConsumerStatefulWidget {
  const EmailStep({super.key, this.last, required this.onSent, required this.onOther});

  /// The last code that was sent, for whoever came back to change the address.
  final EmailCode? last;
  final void Function(EmailCode code) onSent;
  final VoidCallback onOther;

  @override
  ConsumerState<EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends ConsumerState<EmailStep> {
  late var _email = widget.last?.email ?? '';
  final _focus = FocusNode();
  String? _fault;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final w = context.words, email = _email.trim();
    if (!_looksLikeEmail(email)) return _refuse(w.startEmailWrong);
    // so soon after the last one another is refused, and the last one still works
    if (widget.last case final last? when last.email == email.toLowerCase()) {
      if (ref.read(clockProvider).now().isBefore(last.resendAt)) return widget.onSent(last);
    }
    setState(() => _busy = true);
    try {
      final code = await ref.read(personRepository).sendEmailCode(email);
      if (mounted) widget.onSent(code);
    } on Failure catch (e) {
      if (!mounted) return;
      switch (e) {
        case Refused(code: 'invalid_email'):
          _refuse(w.startEmailWrong);
        case Refused(code: 'resend_too_early'):
          _refuse(w.startEmailWait);
        case Refused(code: 'too_many_codes'):
          _refuse(w.codeTooMany);
        default:
          context.toastFailure(e);
      }
      setState(() => _busy = false);
    }
  }

  void _refuse(String why) {
    setState(() => _fault = why);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.startYourEmail,
      sub: w.startEmailHow,
      foot: [
        if (_busy) EmdWait(w.startSending) else EmdButton(w.startSendCode, onPressed: _send),
        EmdButton.quiet(w.startOtherWays, onPressed: _busy ? null : widget.onOther),
      ],
      children: [
        EmdField(
          w.startEmail,
          nameHidden: true,
          start: _email,
          hint: 'you@example.com',
          focusNode: _focus,
          error: _fault,
          keyboard: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
          onChanged: (email) => setState(() {
            _email = email;
            _fault = null;
          }),
          onDone: (_) => _busy ? null : _send(),
        ),
      ],
    );
  }
}

/// Only against a slip of the finger. Whether the address is the person's own, only the code can tell.
bool _looksLikeEmail(String email) => RegExp(r'^[^\s@]+@[^\s@]+\.[A-Za-z]{2,}$').hasMatch(email);

/// The six digits from the email. The right ones prove the address, and the next page signs in with that.
class EmailCodeStep extends ConsumerWidget {
  const EmailCodeStep(this.code, {super.key, required this.onChange, required this.onNew, required this.onRight});
  final EmailCode code;
  final VoidCallback onChange;
  final void Function(EmailCode code) onNew, onRight;

  // with large letters a long address may only break before the @
  SentCode _sent(EmailCode code) => SentCode(
    to: code.email.replaceFirst('@', '\u200B@'),
    expiresAt: code.expiresAt,
    resendAt: code.resendAt,
    triesLeft: code.triesLeft,
    obj: Obj.letter,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.read(personRepository);
    return CodeAsk(
      _sent(code),
      check: (digits) async {
        try {
          onRight(await people.verifyEmailCode(code.id, digits));
        } on Refused catch (e) {
          // a wrong one costs a try, also for whoever goes back and comes here again
          if (e.code == 'code_wrong') onNew(code.withTries(code.triesLeft - 1));
          if (e.code == 'code_locked') onNew(code.withTries(0));
          rethrow;
        }
      },
      again: () async {
        final next = await people.sendEmailCode(code.email);
        onNew(next);
        return _sent(next);
      },
      onChange: onChange,
      builder: (context, fields, button) =>
          EmdSheet(title: context.words.codeTitle, foot: [button], children: [fields]),
    );
  }
}

extension on EmailCode {
  EmailCode withTries(int left) =>
      EmailCode(id: id, email: email, expiresAt: expiresAt, resendAt: resendAt, triesLeft: left);
}
