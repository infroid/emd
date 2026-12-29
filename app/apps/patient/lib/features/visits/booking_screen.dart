import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/doctor_row.dart';
import 'booking_controller.dart';
import 'visit_texts.dart';
import 'widgets/booking_foot.dart';
import 'widgets/chat_part.dart';
import 'widgets/time_part.dart';
import 'widgets/why_sheet.dart';

/// How and when do I see this doctor? With [move] the visit that is there gets another time.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.id, this.kind, this.move});
  final String id;

  /// The name of a [VisitKind].
  final String? kind;

  /// The id of the visit that is moved.
  final String? move;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  late VisitKind? _kind = kindOf(widget.kind);
  Day? _day;
  DateTime? _at;

  /// What the doctor reads before the visit. It may stay empty.
  Why _why = (topic: null, words: null);

  /// A time stands chosen from the start. After a time was refused the person picks the next one.
  var _suggest = true, _busy = false;

  void _pickDay(List<FreeDay> week, Day day, DateTime? now) {
    if (_busy) return;
    setState(() {
      _day = day;
      _at = sameTimeOn(week.firstWhere((d) => d.date == day), now);
      _suggest = true;
    });
  }

  void _pickTime(DateTime at) => _busy
      ? null
      : setState(() {
          _day = at.indiaDay;
          _at = at;
        });

  void _forget() => setState(() {
    _at = null;
    _suggest = false;
  });

  Future<void> _go(Future<void> Function() ask) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ask();
    } on Failure catch (e) {
      if (mounted) {
        context.toastFailure(e, refused: context.whyNot);
        if (e is Refused) _forget();
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _book(VisitKind kind, DateTime? at) => _go(() async {
    final order = await ref.read(holdsProvider).hold((
      doctorId: widget.id,
      kind: kind,
      at: at,
      topic: _why.topic,
      reason: _why.words,
    ));
    if (mounted) context.open('payment', {'id': order});
  });

  Future<void> _ask() async {
    final why = await context.sheet<Why>((_) => WhySheet(_why));
    if (why != null && mounted) setState(() => _why = why);
  }

  Future<void> _move(DateTime at) => _go(() async {
    await ref.read(movesProvider).move(widget.move!, at);
    if (!mounted) return;
    context
      ..toast(context.words.visitsMoved(context.say.dayTime(at)), icon: EmdIcons.calendarCheck)
      ..back<void>();
  });

  @override
  Widget build(BuildContext context) {
    final doctor = ref.watch(doctorProvider(widget.id)), move = widget.move;
    final moved = move == null ? null : ref.watch(visitProvider(move));
    final d = doctor.value, old = moved?.value, fee = d == null ? null : _feeOf(d, old);
    final timed = fee != null && fee.kind != VisitKind.chat && (moved == null || old != null);
    final week = timed ? ref.watch(freeTimesProvider((doctorId: widget.id, kind: fee.kind))) : null;
    final pick = week?.value == null ? null : pickOf(week!.value!, day: _day, at: _at, suggest: _suggest);
    final w = context.words, time = pick?.time;
    return EmdPage(
      head: EmdHead(widget.move == null ? w.visitsBook : w.visitsMove, leading: const BackKey()),
      foot: fee == null || (fee.kind != VisitKind.chat && pick == null)
          ? null
          : BookingFoot(
              fee: fee,
              hospital: d!.hospital,
              time: time,
              moves: old,
              busy: _busy,
              onPressed: () => old == null ? _book(fee.kind, time?.startsAt) : _move(time!.startsAt),
            ),
      children: [
        AsyncView(
          doctor,
          rows: 4,
          onRetry: () => ref.invalidate(doctorProvider(widget.id)),
          builder: (context, d) => _who(context, d, fee),
        ),
        if (fee != null)
          if (moved != null && old == null)
            AsyncView(
              moved,
              onRetry: () => ref.invalidate(visitProvider(widget.move!)),
              builder: (_, _) => const SizedBox.shrink(),
            )
          else if (week == null)
            ChatPart(d!.chatHours)
          else
            _when(week, pick, d!),
        if (fee != null && widget.move == null && (week == null || pick != null)) ...[
          const Gap.slab(),
          EmdSlab(
            children: [
              EmdRow(
                w.visitsWhy,
                obj: Obj.letter,
                sub: context.whyOf(_why) ?? w.visitsMayBeEmpty,
                onPressed: _busy ? null : _ask,
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Of the way that was asked for, or of the first one this doctor offers.
  DoctorFee? _feeOf(Doctor d, Visit? old) {
    if (!d.verified || (widget.move != null && old == null)) return null;
    return d.feeFor(old?.kind ?? _kind ?? VisitKind.video) ?? d.fees.firstOrNull;
  }

  Widget _who(BuildContext context, Doctor d, DoctorFee? fee) {
    final w = context.words,
        kinds = [
          for (final k in VisitKind.values)
            if (d.feeFor(k) != null) k,
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DoctorRow(d.name, sub: w.specialityDoctor(d.speciality)),
        const Gap.s(),
        if (!d.verified)
          EmdNote(w.visitsWhyNot('doctor_not_verified'), title: w.doctorNotVerified, tone: Tone.warn)
        else if (widget.move == null && kinds.length > 1)
          EmdSeg(
            label: w.visitsType,
            options: [for (final k in kinds) (k, w.visitsKind(k.name))],
            chosen: fee!.kind,
            onChanged: (k) => _busy ? null : setState(() => _kind = k),
          ),
      ],
    );
  }

  Widget _when(AsyncValue<List<FreeDay>> week, Pick? pick, Doctor d) {
    final w = context.words;
    return AsyncView(
      week,
      onRetry: () => ref.invalidate(freeTimesProvider),
      refused: (code) => EmdEmpty(context.whyNot(code), obj: Obj.calendar),
      builder: (_, week) => pick == null
          ? EmdEmpty(
              w.visitsNoTimes,
              obj: Obj.calendar,
              words: w.visitsNoTimesWhy,
              action: w.visitsOtherDoctors,
              onAction: () => context.open('specialtyDocs', {'id': d.speciality}),
            )
          : TimePart(week, pick: pick, onDay: (day) => _pickDay(week, day, pick.time?.startsAt), onTime: _pickTime),
    );
  }
}
