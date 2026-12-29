import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'every_second.dart';

/// A code of six digits, as the server tells of it: an `EmailCode` from us, or an `AbhaCheck` that ABHA sends to a phone.
@immutable
class SentCode {
  const SentCode({
    required this.to,
    required this.expiresAt,
    required this.resendAt,
    required this.triesLeft,
    this.obj = Obj.mobile,
  });

  /// Where to, as the person reads it.
  final String to;

  /// Where to look for it: the phone or the mailbox.
  final Obj obj;
  final DateTime expiresAt, resendAt;
  final int triesLeft;
}

/// Asks for the code in a sheet. True once [check] took it, false when the person closed the sheet.
///
/// [check] throws the [Failure] of the server for a code that is not right, [again] has a new code sent. With [onChange] the person can go
/// back to another number.
Future<bool> askCode(
  BuildContext context,
  SentCode sent, {
  required Future<void> Function(String code) check,
  required Future<SentCode> Function() again,
  VoidCallback? onChange,
}) async =>
    await context.sheet<bool>(
      (context) => CodeAsk(
        sent,
        check: (code) async {
          await check(code);
          if (context.mounted) context.closeSheet(true);
        },
        again: again,
        onChange: onChange == null
            ? null
            : () {
                context.closeSheet(false);
                onChange();
              },
        builder: (context, fields, button) =>
            EmdSheet(title: context.words.codeTitle, foot: [button], children: [fields]),
      ),
    ) ??
    false;

/// Everything about asking for a code but the page or the sheet around it, which [builder] draws from the fields and the button.
class CodeAsk extends ConsumerStatefulWidget {
  const CodeAsk(
    this.sent, {
    super.key,
    required this.check,
    required this.again,
    this.onChange,
    this.titled = false,
    required this.builder,
  });
  final SentCode sent;

  /// Closes the page or the sheet itself when the code was right.
  final Future<void> Function(String code) check;
  final Future<SentCode> Function() again;
  final VoidCallback? onChange;

  /// With the title between the dial and the fields, where nothing above says it.
  final bool titled;
  final Widget Function(BuildContext context, Widget fields, Widget button) builder;

  @override
  ConsumerState<CodeAsk> createState() => _CodeAskState();
}

class _CodeAskState extends ConsumerState<CodeAsk> {
  final _digits = TextEditingController();
  late var _sent = widget.sent;
  late var _tries = _sent.triesLeft;
  late var _since = ref.read(clockProvider).now();
  var _wrong = false, _ended = false;

  /// What it waits for.
  String? _busy;

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  bool _worksAt(DateTime now) => _tries > 0 && !_ended && now.isBefore(_sent.expiresAt);

  Future<void> _check() async {
    setState(() => _busy = context.words.codeChecking);
    try {
      // it stays busy after the right code: the next page is on its way
      await widget.check(_digits.text);
    } on Failure catch (e) {
      if (!mounted) return;
      _refuse(e);
      setState(() => _busy = null);
    }
  }

  /// The areas `me` and `abha` have their own names for the same three refusals.
  void _refuse(Failure e) {
    switch (e) {
      case Refused(code: 'code_wrong' || 'wrong_code'):
        _tries--;
        _wrong = true;
      case Refused(code: 'code_locked'):
        _tries = 0;
      case Refused(code: 'code_expired' || 'code_ended'):
        _ended = true;
      default:
        return context.toastFailure(e);
    }
    _digits.clear();
    Buzz.failed();
  }

  Future<void> _again() async {
    final w = context.words;
    setState(() => _busy = w.codeAsking);
    try {
      final next = await widget.again();
      if (!mounted) return;
      _sent = next;
      _tries = next.triesLeft;
      _since = ref.read(clockProvider).now();
      _wrong = _ended = false;
      _digits.clear();
      context.toast(w.codeNewSent);
    } on Failure catch (e) {
      if (!mounted) return;
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'resend_too_early' || 'too_soon' => w.codeTooSoon,
          'too_many_codes' => w.codeTooMany,
          _ => null,
        },
      );
    }
    setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) => EverySecond(
    (context, now) => widget.builder(
      context,
      _Fields(
        sent: _sent,
        title: widget.titled ? context.words.codeTitle : null,
        since: _since,
        now: now,
        tries: _tries,
        fault: _faultAt(now),
        digits: _digits,
        onTyped: () => setState(() => _wrong = false),
        onChange: _busy == null ? widget.onChange : null,
        onAgain: _busy == null ? _again : null,
      ),
      switch (_busy) {
        final what? => EmdWait(what),
        null => EmdButton(
          context.words.codeCheck,
          onPressed: _digits.text.length == 6 && _worksAt(now) ? _check : null,
        ),
      },
    ),
  );

  String? _faultAt(DateTime now) {
    final w = context.words;
    if (_tries <= 0) return w.codeLocked;
    if (!_worksAt(now)) return w.codeEnded;
    return _wrong ? w.codeWrong(_tries) : null;
  }
}

/// The time that is left on a dial, where the code went, the six wells and what can be done.
class _Fields extends StatelessWidget {
  const _Fields({
    required this.sent,
    required this.title,
    required this.since,
    required this.now,
    required this.tries,
    required this.fault,
    required this.digits,
    required this.onTyped,
    required this.onChange,
    required this.onAgain,
  });
  final SentCode sent;
  final String? title, fault;
  final DateTime since, now;
  final int tries;
  final TextEditingController digits;
  final VoidCallback onTyped;
  final VoidCallback? onChange, onAgain;

  /// The code of the pretend server.
  static const _pretend = '123456';

  @override
  Widget build(BuildContext context) {
    final w = context.words, left = secondsUntil(sent.expiresAt, now), wait = secondsUntil(sent.resendAt, now);
    final low = MediaQuery.sizeOf(context).height < 700;
    return Column(
      children: [
        EmdMiniDial(
          // on a low phone the words under the code matter more
          size: low ? 88 : 132,
          obj: sent.obj,
          label: w.codeMinutes((left / 60).ceil()),
        ),
        const Gap(),
        if (title != null) Words.title(title!, center: true),
        _line([
          Words(w.codeSentTo(sent.to), tone: Tone.muted, center: true),
          if (onChange != null) WordLink(w.codeChange, onPressed: onChange),
        ]),
        const Gap(),
        EmdOtp(label: w.codeBoxes, controller: digits, wrong: fault != null, onChanged: (_) => onTyped()),
        const Gap(),
        if (fault != null)
          Semantics(liveRegion: true, child: Words.small(fault!, tone: Tone.bad, strong: true, center: true))
        else
          Words.small(w.codeLeft(runningTime(left), tries), digits: true, center: true),
        const Gap(),
        if (wait > 0)
          Words.small(w.codeNewIn(runningTime(wait)), digits: true, center: true)
        else
          _line([WordLink(w.codeNew, onPressed: onAgain), Words.small(w.codeCancels)]),
        // no message is sent yet: the code stands here to tap, as the keyboard offers it once one comes
        if (usesMock)
          EmdButton.quiet(
            _pretend,
            label: w.codeFill(_pretend),
            onPressed: () {
              digits.text = _pretend;
              onTyped();
            },
          ),
      ],
    );
  }

  Widget _line(List<Widget> parts) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: EmdSpace.s,
    children: parts,
  );
}
