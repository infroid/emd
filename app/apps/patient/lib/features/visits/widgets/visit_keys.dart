import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'change_sheet.dart';
import 'check_sheet.dart';

/// What to do before a visit, and how to get ready.
class BeforeVisit extends ConsumerWidget {
  const BeforeVisit(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = visit.kind == VisitKind.chat, place = visit.place;
    final keys = [?_first(context, ref), _share(context), _change(context, chat)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdKeys.big(keys, columns: keys.length),
        if (place != null) ...[const Gap.slab(), _Where(visit, place)],
        if (!chat) ...[const Gap.group(), EmdSigns(_ready(context))],
      ],
    );
  }

  KeyItem? _first(BuildContext context, WidgetRef ref) {
    final w = context.words, phone = visit.place?.phone;
    return switch (visit.kind) {
      VisitKind.video => KeyItem(
        w.visitsTest,
        obj: Obj.video,
        say: w.visitsTestTitle,
        onPressed: () => testCall(context, visit),
      ),
      VisitKind.inPerson when phone != null => KeyItem(
        w.visitsCallClinic,
        obj: Obj.phone,
        onPressed: () => ref.read(phoneToolsProvider).call(phone),
      ),
      VisitKind.inPerson || VisitKind.voice || VisitKind.chat => null,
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
      return [
        SignItem(w.visitsOldReports, obj: Obj.report),
        SignItem(w.visitsYourMedicines, obj: Obj.pillbottle),
        SignItem(w.visitsAbhaCard, obj: Obj.idcard),
      ];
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

/// The way to the clinic, and what is still to be paid there.
class _Where extends ConsumerWidget {
  const _Where(this.visit, this.place);
  final Visit visit;
  final ClinicPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, pay = visit.payment;
    return EmdSlab(
      children: [
        EmdRow(
          visit.doctor.hospital,
          obj: Obj.pin,
          sub: place.address,
          opens: true,
          onPressed: () => showWay(ref, visit),
        ),
        if (pay.method == PaymentMethod.atClinic && pay.state == PaymentState.waiting)
          EmdRow(w.visitsPayThereRow(context.say.money(pay.amountPaise)), obj: Obj.cash),
      ],
    );
  }
}

/// Opens the map of the phone at the clinic.
void showWay(WidgetRef ref, Visit visit) => ref
    .read(phoneToolsProvider)
    .showOnMap(
      visit.doctor.hospital,
      latitude: visit.location?.latitude.toDouble(),
      longitude: visit.location?.longitude.toDouble(),
    );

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
