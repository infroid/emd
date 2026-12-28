import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../visit_texts.dart';
import 'change_sheet.dart';
import 'check_sheet.dart';

/// What to do before a visit, and how to get ready.
class BeforeVisit extends StatelessWidget {
  const BeforeVisit(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final chat = visit.kind == VisitKind.chat, keys = [?_first(context), _share(context), _change(context, chat)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdKeys.big(keys, columns: keys.length),
        if (!chat) ...[const Gap.group(), EmdSigns(_ready(context))],
      ],
    );
  }

  KeyItem? _first(BuildContext context) {
    final w = context.words;
    return switch (visit.kind) {
      VisitKind.video => KeyItem(
        w.visitsTest,
        obj: Obj.video,
        say: w.visitsTestTitle,
        onPressed: () => testCall(context, visit),
      ),
      VisitKind.inPerson => KeyItem(
        w.visitsCheckIn,
        obj: Obj.scan,
        say: w.visitsSayCheckIn,
        onPressed: () => context.open('abhaScan'),
      ),
      VisitKind.voice || VisitKind.chat => null,
    };
  }

  KeyItem _share(BuildContext context) {
    final w = context.words, until = visit.share?.until, day = until == null ? null : context.say.day(until);
    return KeyItem(
      w.visitsShare,
      obj: Obj.records,
      sub: day == null ? null : w.visitsSharedUntil(day),
      say: day == null ? null : w.visitsSayShared(day),
      onPressed: () => context.open('share'),
    );
  }

  KeyItem _change(BuildContext context, bool chat) => KeyItem(
    chat ? context.words.visitsCancel : context.words.visitsChangeKey,
    obj: Obj.calendar,
    onPressed: () => changeVisit(context, visit),
  );

  /// For a clinician to confirm: how to get ready for each kind of visit.
  List<SignItem> _ready(BuildContext context) {
    final w = context.words;
    if (visit.kind == VisitKind.inPerson) {
      return [SignItem(w.visitsComeEarly, obj: Obj.clock), SignItem(w.visitsBringCard, obj: Obj.insurance)];
    }
    return [
      SignItem(w.visitsQuiet, icon: EmdIcons.volumeMute),
      visit.kind == VisitKind.video
          ? SignItem(w.visitsInternet, icon: EmdIcons.wifi)
          : SignItem(w.visitsDoctorCalls, icon: EmdIcons.telephone),
      SignItem(w.visitsMedicines, icon: EmdIcons.capsule),
    ];
  }
}

/// What came of a visit: the notes of the doctor and what they prescribed.
class AfterVisit extends StatelessWidget {
  const AfterVisit(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, notes = visit.summaryRecordId, given = visit.prescription;
    final keys = [
      if (notes != null)
        KeyItem(w.visitsSummary, obj: Obj.stethoscope, onPressed: () => context.open('recordDetail', {'id': notes})),
      if (given != null)
        KeyItem(
          w.visitsPrescription,
          obj: Obj.pillbottle,
          sub: given.note,
          onPressed: () => _medicines(context, given),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (keys.isNotEmpty) EmdKeys.big(keys, columns: 2),
        if (notes == null) Words(w.visitsNoNotes, tone: Tone.muted, center: true),
      ],
    );
  }

  void _medicines(BuildContext context, VisitPrescription given) =>
      given.medicineIds.length == 1 ? context.open('rxDetail', {'id': given.medicineIds.single}) : context.open('rx');
}

/// It was cancelled or did not take place, and what comes back.
class NoVisit extends StatelessWidget {
  const NoVisit(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, paid = visit.payment.chargedPaise, cancelled = visit.status == VisitStatus.cancelled;
    return EmdMoment(
      cancelled ? w.visitsYouCancelled : w.visitsDidNotHappen,
      small: true,
      obj: paid == 0 ? Obj.calendar : Obj.cash,
      words: _money(context),
    );
  }

  String _money(BuildContext context) {
    final w = context.words, pay = visit.payment, amount = context.say.money(pay.chargedPaise), due = pay.refundDueOn;
    if (pay.chargedPaise == 0) return w.visitsNothingCharged;
    return due == null ? w.visitsRefundOnWay(amount) : w.visitsRefundBy(amount, context.say.date(due));
  }
}
