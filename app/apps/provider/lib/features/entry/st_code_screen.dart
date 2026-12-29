import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';

/// The six digits from the email. Three wrong tries, then a new code. The pretend server takes 407193.
class StCodeScreen extends StatefulWidget {
  const StCodeScreen({super.key, required this.email});
  final String email;

  @override
  State<StCodeScreen> createState() => _StCodeScreenState();
}

class _StCodeScreenState extends State<StCodeScreen> {
  static const _sample = '407193', _tries = 3;
  final _digits = TextEditingController();
  int _left = _tries;
  bool _wrong = false;

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  void _check() {
    if (_digits.text == _sample) return context.swap('stWhich');
    Buzz.failed();
    _digits.clear();
    setState(() {
      _wrong = true;
      _left--;
    });
  }

  void _again() {
    setState(() {
      _left = _tries;
      _wrong = false;
      _digits.clear();
    });
    context.toast(context.words.entryNewCode);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, locked = _left == 0;
    return EmdPage(
      head: EmdHead(w.entryCheckEmail, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(w.continueOn, onPressed: locked || _digits.text.length < 6 ? null : _check),
          EmdButton.quiet(w.entrySendAgain, onPressed: _again),
        ],
      ),
      children: [
        EmdMoment(w.entryCodeSent, obj: Obj.letter, words: w.entryCodeTo(widget.email)),
        const Gap.group(),
        EmdOtp(label: w.entryCodeLabel, wrong: _wrong, controller: _digits, onChanged: (_) => setState(() {})),
        const Gap(),
        Words.small(
          locked ? w.entryLocked : (_wrong ? w.entryCodeWrong(_left) : w.entryCodeRules),
          center: true,
          tone: _wrong ? Tone.bad : Tone.muted,
        ),
        if (usesMock) Words.small(w.entrySampleCode('407 193'), center: true),
      ],
    );
  }
}
