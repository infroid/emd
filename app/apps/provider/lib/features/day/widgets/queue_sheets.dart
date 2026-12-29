import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/person_fields.dart';

extension QueueWords on BuildContext {
  /// What the desk has to know of somebody in the queue: why they came, and in amber an open fee and that they are not here yet.
  List<WordPart> toKnow(QueuedVisit p) => [
    if (p.reason != null) WordPart(p.reason!),
    if (p.fee?.due ?? false) WordPart(words.dayFeeDue, tone: Tone.warn),
    if (!p.here) WordPart(words.dayNotHere, tone: Tone.warn),
  ];
}

extension on VisitFee {
  bool get due => state == PaymentState.waiting || state == PaymentState.failed;
  String get word =>
      due ? 'due' : (state == PaymentState.paid ? 'paid' : (state == PaymentState.refunded ? 'back' : 'other'));
}

/// Somebody who comes later. Behind it: whether they are here, how they booked, the fee, and to take them next.
class QueuedRow extends StatelessWidget {
  const QueuedRow(this.visit, {super.key});
  final QueuedVisit visit;

  @override
  Widget build(BuildContext context) {
    final notes = context.toKnow(visit);
    return EmdRow(
      context.patientName(visit.name),
      lead: PatientFace(visit.name),
      under: [
        if (notes.isNotEmpty)
          WordParts.small([
            for (final (i, part) in notes.indexed) ...[if (i > 0) const WordPart(', '), part],
          ]),
      ],
      value: context.say.time(visit.startsAt),
      onPressed: () => context.sheet<void>((_) => _PersonSheet(visit)),
    );
  }
}

class _PersonSheet extends ConsumerStatefulWidget {
  const _PersonSheet(this.visit);
  final QueuedVisit visit;

  @override
  ConsumerState<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends ConsumerState<_PersonSheet> with Busy {
  Future<void> _takeNext() async {
    final QueuedVisit(:id, :name) = widget.visit;
    if (!await attempt(() => ref.read(clinicRepository).takeNext(id), refused: _refused) || !mounted) return;
    context.toast(context.words.dayIsNext(context.firstNameOf(name, starts: true)));
    context.closeSheet<void>();
  }

  String? _refused(String code) => code == 'not_here_yet' ? context.words.dayNotHereSign : null;

  @override
  Widget build(BuildContext context) {
    final w = context.words, queue = ref.watch(clinicDayProvider).value?.queue;
    // they may arrive or pay while the sheet is open
    final visit = queue?.where((v) => v.id == widget.visit.id).firstOrNull ?? widget.visit, fee = visit.fee;
    return EmdSheet(
      title: context.patientName(visit.name),
      sub: [?visit.reason, context.ageAndSex(visit.age, visit.sex) ?? w.dayAgeNotRecorded].join(', '),
      foot: [
        if (visit.here)
          EmdButton.secondary(w.dayTakeNext, onPressed: busy ? null : _takeNext)
        else
          EmdButton.quiet(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        EmdSigns([
          SignItem(context.say.time(visit.startsAt), obj: Obj.clock),
          SignItem(
            visit.here ? w.dayHereWaiting : w.dayNotHereSign,
            obj: Obj.pin,
            tone: visit.here ? Tone.plain : Tone.warn,
          ),
          SignItem(
            w.dayBookedOn(visit.bookedBy.name),
            obj: switch (visit.bookedBy) {
              VisitSource.app || VisitSource.website => Obj.mobile,
              VisitSource.walkIn => Obj.hospital,
            },
          ),
          if (fee != null)
            SignItem(
              w.dayFee(fee.word, context.say.money(fee.amountPaise)),
              obj: Obj.cash,
              tone: fee.due ? Tone.warn : Tone.plain,
            ),
        ]),
        if (visit.phone case final phone?) ...[
          const Gap(),
          EmdSlab(
            children: [
              EmdRow(
                sayPhone(phone),
                obj: Obj.phone,
                sub: visit.guardian == null ? null : w.dayWith(visit.guardian!),
                end: EmdKey(
                  EmdIcons.telephone,
                  label: w.dayCall(context.patientName(visit.name)),
                  onPressed: () => unawaited(ref.read(phoneToolsProvider).call(phone)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

void addWalkIn(BuildContext context) => context.sheet<void>((_) => const _WalkInSheet());

/// Somebody at the door without a booking gets the next free time.
class _WalkInSheet extends ConsumerStatefulWidget {
  const _WalkInSheet();

  @override
  ConsumerState<_WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends ConsumerState<_WalkInSheet> with Busy {
  final _person = NewPerson();
  String _reason = '';

  /// The same on every try, so that an answer that got lost does not put somebody in the queue twice.
  var _key = newKey();
  bool _tried = false;

  Future<void> _add() async {
    if (_person.gaps.isNotEmpty) return setState(() => _tried = true);
    late QueuedVisit added;
    final p = _person, name = p.name.trim(), reason = _reason.trim();
    final who = AddWalkInRequest(
      name: name,
      phone: p.fullPhone,
      age: p.years,
      sex: PatientSex.fromJson(p.sex),
      guardian: p.isChild ? p.guardian.trim() : null,
      reason: reason.isEmpty ? null : reason,
    );
    final done = await attempt(() async => added = await ref.read(clinicRepository).addWalkIn(who, key: _key));
    if (!done || !mounted) return;
    context.toast(context.words.dayInQueue(name, context.say.time(added.startsAt)));
    context.closeSheet<void>();
  }

  void _typed() => setState(() => _key = newKey());

  @override
  Widget build(BuildContext context) {
    final w = context.words, free = ref.watch(clinicDayProvider).value?.nextFreeAt;
    return EmdSheet(
      title: w.dayAddWalkIn,
      foot: [EmdButton(w.dayAddToQueue, onPressed: busy ? null : _add)],
      children: [
        if (free != null) ...[EmdBig(context.say.time(free), over: w.dayNextFree), const Gap()],
        PersonFields(_person, gaps: _tried ? _person.gaps : const {}, onChanged: _typed),
        const Gap(),
        EmdField(
          w.dayReason,
          hint: w.dayReasonHint,
          onChanged: (t) {
            _reason = t;
            _typed();
          },
        ),
      ],
    );
  }
}
