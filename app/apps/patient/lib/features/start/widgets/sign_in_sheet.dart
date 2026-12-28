import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'email_steps.dart';

/// Where the way in goes on, once the sheet is closed.
typedef NextPage = ({String name, Map<String, String> params});

/// One sheet that changes what it holds: the ways to sign in, the email address, the link that was sent. Answers with a [NextPage].
class SignInSheet extends StatefulWidget {
  const SignInSheet({super.key, required this.known});

  /// The person says they have an account.
  final bool known;

  @override
  State<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<SignInSheet> {
  var _withEmail = false;
  var _email = '';
  EmailLink? _sent;

  void _go(String name, Map<String, String> params) => context.closeSheet<NextPage>((name: name, params: params));

  @override
  Widget build(BuildContext context) {
    if (_sent case final sent?) {
      return LinkSentStep(
        sent,
        onSent: (again) => setState(() => _sent = again),
        onChange: () => setState(() => _sent = null),
        onOpen: (token) => _go('confirm', {'via': SignInWay.emailLink.value, 'email': sent.email, 'proof': token}),
      );
    }
    if (_withEmail) {
      return EmailStep(
        start: _email,
        onSent: (link) => setState(() {
          _email = link.email;
          _sent = link;
        }),
        onOther: () => setState(() => _withEmail = false),
      );
    }
    return _Ways(
      known: widget.known,
      // ABHA always checks who somebody is: a new person picks a way there, others link the ABHA they have
      onAbha: () => _go('abhaCreate', {'auth': 'true', if (widget.known) 'start': 'existing'}),
      onWay: (way) => _go('confirm', {'via': way.value}),
      onEmail: () => setState(() => _withEmail = true),
    );
  }
}

class _Ways extends StatelessWidget {
  const _Ways({required this.known, required this.onAbha, required this.onWay, required this.onEmail});
  final bool known;
  final VoidCallback onAbha, onEmail;
  final void Function(SignInWay way) onWay;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    KeyItem way(String name, EmdIcon icon, VoidCallback onPressed) =>
        KeyItem(w.startWay(name), icon: icon, say: w.startSayWay(w.startWay(name)), onPressed: onPressed);
    return EmdSheet(
      title: known ? w.startWelcomeBack : w.startCreate,
      children: [
        EmdRow(w.startAbha, sub: w.startAbhaWhat, obj: Obj.shield),
        const Gap.s(),
        EmdButton(w.startWithAbha, label: w.startSayAbha, onPressed: onAbha),
        const Gap.group(),
        EmdKeys([
          way('google', EmdIcons.google, () => onWay(SignInWay.google)),
          way('apple', EmdIcons.apple, () => onWay(SignInWay.apple)),
          way('email', EmdIcons.envelope, onEmail),
        ], columns: 3),
        const Gap(),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: EmdSpace.gap,
          children: [
            WordLink(w.startTerms, onPressed: () => context.open('privacyNotice', {'tab': 'terms'})),
            WordLink(w.startNotice, onPressed: () => context.open('privacyNotice')),
          ],
        ),
        if (!known) Words.small(w.startChooseNext, center: true),
      ],
    );
  }
}
