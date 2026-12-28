import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// The one button of the booking page. With a clash or without a time it cannot be pressed, and the line above it says why.
class BookingFoot extends StatelessWidget {
  const BookingFoot({
    super.key,
    required this.fee,
    required this.hospital,
    required this.time,
    this.moves,
    required this.busy,
    required this.onPressed,
  });
  final DoctorFee fee;
  final String hospital;
  final FreeTime? time;

  /// The visit that gets the new time. Null: a new visit.
  final Visit? moves;
  final bool busy;
  final VoidCallback onPressed;

  bool get _same => moves != null && time?.startsAt == moves!.startsAt;
  VisitClash? get _clash => _same ? null : time?.clash;

  @override
  Widget build(BuildContext context) {
    final w = context.words, clash = _clash, minutes = fee.minutes;
    return EmdFoot(
      note: minutes == null ? null : w.visitsLength(fee.kind.name, minutes, hospital),
      children: [
        if (clash != null)
          EmdNote(
            w.visitsClash(clash.doctorName),
            tone: Tone.warn,
            alert: true,
            action: w.visitsClashOpen,
            onAction: () => context.open('apptDetail', {'id': clash.visitId}),
          ),
        moves == null ? _book(context, clash) : _move(context, clash),
      ],
    );
  }

  Widget _book(BuildContext context, VisitClash? clash) {
    final w = context.words, amount = context.say.money(fee.feePaise), at = time?.startsAt;
    if (busy) return EmdButton(w.visitsHolding, onPressed: null);
    if (at == null && fee.kind != VisitKind.chat) return EmdButton(w.visitsPickTime, onPressed: null);
    return EmdButton(
      w.visitsContinue(amount),
      label: at == null ? null : w.visitsSayContinue(amount, context.say.dayTime(at)),
      onPressed: clash == null ? onPressed : null,
    );
  }

  Widget _move(BuildContext context, VisitClash? clash) {
    final w = context.words, at = time?.startsAt;
    if (busy) return EmdButton(w.visitsMoving, onPressed: null);
    if (_same) return EmdButton(w.visitsSameTime, onPressed: null);
    if (at == null) return EmdButton(w.visitsPickTime, onPressed: null);
    return EmdButton(
      w.visitsMoveTo(context.say.time(at)),
      label: w.visitsMoveTo(context.say.dayTime(at)),
      onPressed: clash == null ? onPressed : null,
    );
  }
}
