import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/every_second.dart';

/// Where the sign-in link goes.
class EmailStep extends ConsumerStatefulWidget {
  const EmailStep({super.key, this.start = '', required this.onSent, required this.onOther});
  final String start;
  final void Function(EmailLink link) onSent;
  final VoidCallback onOther;

  @override
  ConsumerState<EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends ConsumerState<EmailStep> {
  late var _email = widget.start;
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
    setState(() => _busy = true);
    try {
      final link = await ref.read(personRepository).sendEmailLink(email);
      if (mounted) widget.onSent(link);
    } on Failure catch (e) {
      if (!mounted) return;
      switch (e) {
        case Refused(code: 'invalid_email'):
          _refuse(w.startEmailWrong);
        case Refused(code: 'resend_too_early'):
          _refuse(w.startEmailWait);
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
        if (_busy) EmdWait(w.startSending) else EmdButton(w.startSendLink, onPressed: _send),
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

/// Only against a slip of the finger. Whether the address is the person's own, only the link can tell.
bool _looksLikeEmail(String email) => RegExp(r'^[^\s@]+@[^\s@]+\.[A-Za-z]{2,}$').hasMatch(email);

/// The link is on its way, and nobody is signed in before it was opened.
class LinkSentStep extends ConsumerStatefulWidget {
  const LinkSentStep(this.link, {super.key, required this.onSent, required this.onChange, required this.onOpen});
  final EmailLink link;
  final void Function(EmailLink link) onSent;
  final VoidCallback onChange;

  /// Only while there is no server that sends mail: what the link would open.
  final void Function(String token) onOpen;

  @override
  ConsumerState<LinkSentStep> createState() => _LinkSentStepState();
}

class _LinkSentStepState extends ConsumerState<LinkSentStep> {
  var _busy = false;

  Future<void> _again() async {
    final w = context.words;
    setState(() => _busy = true);
    try {
      final link = await ref.read(personRepository).sendEmailLink(widget.link.email);
      if (!mounted) return;
      widget.onSent(link);
      context.toast(w.startLinkAgain);
    } on Failure catch (e) {
      if (!mounted) return;
      context.toastFailure(e, refused: (code) => code == 'resend_too_early' ? w.startEmailWait : null);
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, link = widget.link, token = ref.read(personRepository).mailedToken;
    return EmdSheet(
      title: w.startCheckEmail,
      foot: [
        if (_busy)
          EmdWait(w.startSending)
        else
          EverySecond((context, now) => _againButton(secondsUntil(link.resendAt, now))),
        EmdButton.quiet(w.startChangeEmail, onPressed: _busy ? null : widget.onChange),
      ],
      children: [
        // with large letters a long address may only break before the @
        EmdWho(initials: '', pic: Obj.letter, name: link.email.replaceFirst('@', '\u200B@'), sub: w.startLinkSent),
        const Gap.group(),
        EmdSigns([
          SignItem(w.startNotYet, obj: Obj.lock),
          SignItem(w.startWorksUntil(context.say.time(link.expiresAt).replaceAll(' ', '\u00A0')), obj: Obj.clock),
          SignItem(w.startOnlyLast, obj: Obj.letter),
        ]),
        if (token != null) ...[
          const Gap(),
          EmdMore(
            w.previewOnly,
            quiet: true,
            children: [
              Words.small(w.startPreviewLink, center: true),
              const Gap.s(),
              EmdButton.secondary(w.startOpenLink, onPressed: () => widget.onOpen(token)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _againButton(int wait) => EmdButton.secondary(
    wait > 0 ? context.words.startSendAgainIn(runningTime(wait)) : context.words.startSendAgain,
    onPressed: wait > 0 ? null : _again,
  );
}
