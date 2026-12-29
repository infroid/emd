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

/// One reply: what is wrong, the next step, then the patient's own words and why it is here.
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

class _ReplyCardState extends ConsumerState<ReplyCard> with Busy, Settling {
  /// The same on every try, so that a lost answer does not offer two visits.
  var _offerKey = newKey();
  PatientReply get _reply => widget.reply;
  ClinicRepository get _clinic => ref.read(clinicRepository);

  /// The next patient, or the next step of this one, comes to the place that was just pressed.
  @override
  void didUpdateWidget(ReplyCard old) {
    super.didUpdateWidget(old);
    final next = old.reply.id != _reply.id;
    if (next) _offerKey = newKey();
    if (next || old.reply.answered != _reply.answered) settle();
  }

  /// Until somebody presses this, or takes a next step, a possible red flag rings on the phones of the clinic.
  Future<void> _seen() => attempt(() => _clinic.noteSeen(_reply.id));

  Future<void> _call() async {
    if (settling) return;
    final reply = _reply, clinic = _clinic, phone = ref.read(phoneToolsProvider);
    await attempt(() async {
      await phone.call(reply.phone!);
      await clinic.noteCall(reply.id);
    });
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
    if (!done) return;
    // a second visit is another offer: with the old key the server would repeat its first answer
    _offerKey = newKey();
    if (!mounted || now.offeredVisit == null) return;
    context.toast(context.words.dayOffered(context.say.time(now.offeredVisit!.startsAt)), icon: EmdIcons.calendar4);
  }

  Future<void> _done() async {
    final reply = _reply;
    if (settling || !await attempt(() => _clinic.setReplyDone(reply.id, done: true)) || !mounted) return;
    context.toast(context.words.dayIsDone(reply.name));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, who = context.firstNameOf(_reply.name), words = _reply.words, did = context.didOf(_reply);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Wrong(_reply),
        const Gap(),
        EmdButtons([
          if (_reply.answered)
            EmdButton(w.dayMarkDone, onPressed: busy ? null : _done)
          else if (_reply.phone == null)
            EmdButton(w.dayWriteTo(who), icon: EmdIcons.chatText, onPressed: widget.onWrite)
          else
            EmdButton(w.dayCall(who), icon: EmdIcons.telephone, onPressed: busy ? null : _call),
          EmdKey(EmdIcons.chatText, label: w.dayWriteTo(who), onPressed: widget.onWrite),
          ?_third(w, who),
        ]),
        if (_reply.isRed && _reply.seenAt == null) ...[
          const Gap.s(),
          EmdButton.secondary(w.daySeen, icon: EmdIcons.bellSlash, onPressed: busy ? null : _seen),
        ],
        const Gap(),
        if (did != null) ...[Words(did, strong: true, center: true), const Gap()],
        if (words != null) ...[EmdBubble(words.original, note: context.ago(_reply.repliedAt)), const Gap.s()],
        Words.small(context.whyOf(_reply)),
      ],
    );
  }

  /// For a possible red flag a visit today, until one is offered. Then, after a call, another call.
  Widget? _third(AppWords w, String who) {
    final offer = _reply.offeredVisit, canOffer = offer == null || offer.answer == VisitOfferAnswer.otherTime;
    if (_reply.isRed && canOffer) {
      return EmdKey(EmdIcons.calendarPlus, label: w.dayOffer, onPressed: busy ? null : _offer);
    }
    if (_reply.phone == null || !_reply.answered) return null;
    return EmdKey(
      EmdIcons.telephone,
      label: _reply.calledAt == null ? w.dayCall(who) : w.dayCallAgain(who),
      onPressed: busy ? null : _call,
    );
  }
}

/// What is wrong, as a picture and in one line.
class _Wrong extends StatelessWidget {
  const _Wrong(this.reply);
  final PatientReply reply;

  @override
  Widget build(BuildContext context) {
    final first = reply.symptoms.firstOrNull?.symptom, feeling = reply.feeling;
    final name = first != null
        ? context.symptomOf(first)
        : (feeling != null ? context.feelingOf(feeling) : context.words.dayAMessage);
    final meaning = reply.words?.translation ?? context.symptomsOf(reply.symptoms.skip(1));
    return Column(
      children: [
        // no ring: a feeling is no progress. The red line above says that it cannot wait.
        EmdDial.plain(
          size: 178,
          label: context.words.daySaySymptoms(reply.name, context.symptomsOf(reply.symptoms) ?? name),
          children: [EmdObject(first?.obj ?? feeling?.obj ?? Obj.chat, size: 64), DiscTitle(name)],
        ),
        if (meaning != null) ...[const Gap(), Words(meaning, strong: true, center: true)],
      ],
    );
  }
}
