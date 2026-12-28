import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../confirm_controller.dart';
import 'complaint_sheet.dart';
import 'sign_up_steps.dart';

/// What we collect, and one tick for each thing the person agrees to. None is set beforehand. It can be read in English or Hindi, and
/// the server keeps which one was read.
///
/// For a lawyer to confirm: the four rows and their lists, the words of the three ticks, and how a person under 18 signs up (DPDP Act
/// 2023 asks for the checked consent of a parent).
class ConsentStep extends ConsumerStatefulWidget {
  const ConsentStep(this.signUp, {super.key});
  final SignUp signUp;

  @override
  ConsumerState<ConsentStep> createState() => _ConsentStepState();
}

class _ConsentStepState extends ConsumerState<ConsentStep> {
  final _ticks = GlobalKey();
  var _tried = false, _busy = false;

  /// Says what is missing, and brings the ticks into sight.
  void _refuse() {
    setState(() => _tried = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_ticks.currentContext case final ticks?) unawaited(Scrollable.ensureVisible(ticks, alignment: 1));
    });
  }

  Future<void> _agree(NoticeVersion notice, String language) async {
    if (!ref.read(signUpForm(widget.signUp)).agreed) return _refuse();
    final form = ref.read(signUpForm(widget.signUp).notifier);
    setState(() => _busy = true);
    try {
      final open = await form.agree(notice, language: language);
      if (!mounted || !open) return;
      context.toast(context.words.startSignedIn);
      context.start('home');
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (e case Refused(code: 'invalid_fields')) form.goTo(SignUpStep.number);
      sayStepFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => ReadInEither((context, languageKey) {
    final w = context.words, form = ref.watch(signUpForm(widget.signUp)), notice = ref.watch(noticeInForceProvider);
    final notifier = ref.read(signUpForm(widget.signUp).notifier), missing = _tried && !form.agreed;
    return EmdPage(
      head: EmdHead(
        w.startCollect,
        leading: BackKey(onPressed: notifier.back),
        trailing: [languageKey],
      ),
      foot: notice.value == null
          ? null
          : EmdFoot(
              children: [
                if (missing) EmdNote(w.startTickFirst, tone: Tone.bad, alert: true),
                if (_busy)
                  EmdWait(notifier.checked ? w.startSigningIn : w.startSending)
                else
                  EmdButton(
                    notifier.checked ? w.startAgreeFinish : w.startAgreeSend,
                    onPressed: () => _agree(notice.value!, Localizations.localeOf(context).languageCode),
                  ),
              ],
            ),
      children: [
        StepsBar(widget.signUp),
        AsyncView(
          notice,
          onRetry: () => ref.invalidate(noticeVersionsProvider),
          builder: (context, notice) => Column(
            children: [
              const _Collected(),
              const Gap(),
              _Ticks(widget.signUp, key: _ticks, tried: _tried),
              _Links(notice),
            ],
          ),
        ),
      ],
    );
  });
}

/// The four things to look at. Each opens what exactly is in it, and what for.
class _Collected extends StatelessWidget {
  const _Collected();

  static const _kinds = [
    ('identity', Obj.idcard),
    ('health', Obj.records),
    ('location', Obj.pin),
    ('device', Obj.mobile),
  ];

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdKeys.big([
      for (final (kind, obj) in _kinds)
        KeyItem(
          w.startCollectName(kind),
          sub: w.startCollectShort(kind),
          obj: obj,
          onPressed: () => context.sheet<void>(
            (context) => EmdSheet(
              title: w.startCollectTitle(kind),
              sub: w.startCollectWhy(kind),
              foot: [EmdButton.secondary(w.close, onPressed: context.closeSheet<void>)],
              children: [Words(w.startCollectItems(kind))],
            ),
          ),
        ),
    ], columns: 2);
  }
}

class _Ticks extends ConsumerWidget {
  const _Ticks(this.signUp, {super.key, required this.tried});
  final SignUp signUp;

  /// After a try to go on: a needed tick that is missing turns red.
  final bool tried;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, ticked = ref.watch(signUpForm(signUp)).ticked;
    EmdCheck check(SignUpConsent consent, String words, {String? note, bool needed = true}) => EmdCheck(
      words,
      note: note,
      on: ticked.contains(consent),
      wrong: tried && needed && !ticked.contains(consent),
      onChanged: (on) => ref.read(signUpForm(signUp).notifier).tick(consent, on: on),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: w.startConsent,
      child: Column(
        children: [
          check(SignUpConsent.adult, w.startAdult, note: w.startAdultNote),
          check(SignUpConsent.healthData, w.startHealthData, note: w.startHealthDataNote),
          check(SignUpConsent.healthTips, w.startTips, needed: false),
        ],
      ),
    );
  }
}

class _Links extends StatelessWidget {
  const _Links(this.notice);
  final NoticeVersion notice;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: EmdSpace.gap,
      children: [
        WordLink(w.startFullNotice(notice.version), onPressed: () => context.open('privacyNotice')),
        WordLink(w.startTermsShort, onPressed: () => context.open('privacyNotice', {'tab': 'terms'})),
        WordLink(w.startComplaint, onPressed: () => context.sheet<void>((_) => ComplaintSheet(w))),
      ],
    );
  }
}
