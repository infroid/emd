import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/symptom_words.dart';
import 'reply_words.dart';

/// One reply: what is wrong, in the patient's own words, why it is here, and the next step.
///
/// The filled button is always the next step: first the call, and "Mark as done" only after it. Neither a call nor an offered visit closes
/// a reply by itself.
class ReplyCard extends ConsumerStatefulWidget {
  const ReplyCard(this.reply, {super.key, required this.onWrite, required this.onDone});
  final PatientReply reply;
  final VoidCallback onWrite, onDone;

  @override
  ConsumerState<ReplyCard> createState() => _ReplyCardState();
}

class _ReplyCardState extends ConsumerState<ReplyCard> with Busy {
  /// The same on every try, so that a lost answer does not offer two visits.
  final _offerKey = newKey();

  /// "Mark as done" comes to the place of the button before it, so a double tap must not reach it.
  Timer? _settling;
  PatientReply get _reply => widget.reply;
  ClinicRepository get _clinic => ref.read(clinicRepository);

  @override
  void dispose() {
    _settling?.cancel();
    super.dispose();
  }

  void _settle() => _settling = Timer(const Duration(milliseconds: 900), () => _settling = null);

  Future<void> _call() async {
    _settle();
    await ref.read(phoneToolsProvider).call(_reply.phone!);
    await attempt(() => _clinic.noteCall(_reply.id));
  }

  Future<void> _offer() async {
    late PatientReply now;
    final done = await attempt(
      () async => now = await _clinic.offerVisit(_reply.id, key: _offerKey),
      refused: (code) => switch (code) {
        'no_time_today' => context.words.dayNoTimeToday,
        'follow_up_off' => context.words.dayFollowUpOff,
        _ => null,
      },
    );
    if (!done || !mounted || now.offeredVisit == null) return;
    context.toast(context.words.dayOffered(context.say.time(now.offeredVisit!.startsAt)), icon: EmdIcons.calendar4);
  }

  Future<void> _done() async {
    if (_settling != null || !await attempt(() => _clinic.setReplyDone(_reply.id, done: true)) || !mounted) return;
    context.toast(context.words.dayIsDone(_reply.name));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, who = context.firstNameOf(_reply.name), second = _second(w);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Said(_reply),
        const Gap(),
        EmdButtons([
          if (_reply.answered)
            EmdButton(w.dayMarkDone, onPressed: busy ? null : _done)
          else if (_reply.phone == null)
            EmdButton(w.dayWriteTo(who), icon: EmdIcons.chatText, onPressed: widget.onWrite)
          else
            EmdButton(w.dayCall(who), icon: EmdIcons.telephone, onPressed: busy ? null : _call),
          EmdKey(EmdIcons.chatText, label: w.dayWriteTo(who), onPressed: widget.onWrite),
        ]),
        if (second != null) ...[
          const Gap(),
          EmdButton.secondary(second.$1, wide: true, onPressed: busy ? null : second.$2),
        ],
      ],
    );
  }

  (String, VoidCallback)? _second(AppWords w) {
    final offer = _reply.offeredVisit, canOffer = offer == null || offer.answer == VisitOfferAnswer.otherTime;
    if (_reply.isRed && canOffer) return (w.dayOffer, _offer);
    if (!_reply.isRed && _reply.written == null) return (w.daySendAdvice, widget.onWrite);
    return _reply.phone != null && _reply.answered ? (w.dayCallAgain, _call) : null;
  }
}

/// What is wrong as a picture, then what the patient wrote, and why it was put here.
class _Said extends StatelessWidget {
  const _Said(this.reply);
  final PatientReply reply;

  @override
  Widget build(BuildContext context) {
    final words = reply.words, first = reply.symptoms.firstOrNull?.symptom, feeling = reply.feeling;
    final name = first != null
        ? context.symptomOf(first)
        : (feeling != null ? context.feelingOf(feeling) : context.words.dayAMessage);
    final meaning = words?.translation ?? context.symptomsOf(reply.symptoms.skip(1)), did = context.didOf(reply);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.parts(
            [reply.isRed ? RingPart.late : RingPart.watch],
            size: 188,
            label: context.words.daySaySymptoms(reply.name, context.symptomsOf(reply.symptoms) ?? name),
            children: [EmdObject(first?.obj ?? feeling?.obj ?? Obj.chat, size: 64), DiscTitle(name)],
          ),
        ),
        const Gap(),
        if (meaning != null) ...[Words(meaning, strong: true, center: true), const Gap()],
        if (words != null) ...[EmdBubble(words.original, note: context.ago(reply.repliedAt)), const Gap.s()],
        WordParts.small([
          WordPart(context.whyOf(reply)),
          if (did != null) WordPart(' $did', strong: true, tone: Tone.plain),
        ]),
      ],
    );
  }
}
