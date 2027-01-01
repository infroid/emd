import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/calls.dart';
import '../../shared/chart.dart';
import '../../shared/check_row.dart';
import '../../shared/doses.dart';
import '../../shared/duty.dart';
import '../../shared/leavers.dart';
import '../../shared/orders.dart';
import '../../shared/theatre.dart';
import '../../shared/vitals.dart';
import '../../shared/ward.dart';

/// What the next nurse has to know about one patient, the most important first. [watch]: something is wrong right now.
typedef BedNews = ({WardBed bed, bool watch, List<(String, Obj)> says});

/// Each patient of this nurse, read from the chart at this moment: whoever needs the most first. What counts as new is what came since the
/// shift has begun. What belongs in a handover is for a clinician to confirm.
List<BedNews> handoverNews(BuildContext context, WidgetRef ref) {
  final all = [
    for (final b in ref.watch(myWardProvider).value ?? const <WardBed>[])
      if (b.mine && b.name != null) _newsOf(context, ref, b),
  ];
  int rank(BedNews n) => n.watch ? 0 : (n.says.isNotEmpty ? 1 : 2);
  return all..sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.bed.no.compareTo(b.bed.no));
}

BedNews _newsOf(BuildContext context, WidgetRef ref, WardBed b) {
  final w = context.words, say = context.say;
  final vitals = ref.watch(vitalsProvider).value?[b.no];
  final off = vitals == null ? const <String>[] : context.offSaid(vitals, b.age);
  final call = ref.watch(callsProvider).value?.where((c) => c.id == b.no).firstOrNull;
  final check = ref.watch(assessmentsProvider).value?[b.no];
  final operation = ref.watch(theatreProvider).value?.where((o) => o.bed == b.no).firstOrNull;
  final open = ref.watch(leaversProvider).value?.where((l) => l.bed == b.no).firstOrNull?.holds.length ?? 0;
  final says = [
    if (off.isNotEmpty) (off.first, Obj.heartmonitor),
    if (off.length > 1) (off.skip(1).join(', '), Obj.heartmonitor),
    if (call != null) (w.nurseCalledAt(say.time(call.at)), Obj.doctor),
    if (call?.comingAt case final at?) (w.nurseSaidComing(say.time(at)), Obj.doctor),
    if (b.news case final news? when b.isExpected) (news, Obj.bed),
    if (b.news case final news? when b.state == PlaceState.leaving) (news, Obj.door),
    if (b.allergy == null) (w.allergyNotAsked, Obj.allergy),
    if (vitals == null && b.isUsed) (w.nurseNeverMeasured, Obj.heartmonitor),
    if (open > 0) (w.nurseStillOpen(open), Obj.door),
    if (operation != null)
      (
        operation.stage == TheatreStage.ward
            ? w.nurseTheatreAt(say.clock(operation.at))
            : w.nurseStage(operation.stage.name),
        Obj.surgeon,
      ),
    ..._medicines(context, ref, b.no),
    if (check != null && (check.pain > 0 || check.falls.isNotEmpty || check.sore.isNotEmpty))
      (context.checkSaid(check), Obj.clipboard),
    for (final n in ref.watch(wardNotesProvider).value ?? const <WardNote>[])
      if (n.bed == b.no && _isNew(context, n.at)) (n.text, Obj.report),
  ];
  return (bed: b, watch: b.state == PlaceState.bad || off.isNotEmpty || call != null, says: says);
}

/// What was not given, what is due, and what the doctors have changed.
List<(String, Obj)> _medicines(BuildContext context, WidgetRef ref, String bed) {
  final w = context.words, begin = _shift(context).from;
  final doses = [...?ref.watch(dueProvider).value?.where((d) => d.bed == bed)];
  final due = ref.watch(roundProvider).value?.where((d) => d.bed == bed && d.end == DoseEnd.open).length ?? 0;
  final orders = [...?ref.watch(wardOrdersProvider).value?.where((o) => o.bed == bed && _isNew(context, o.at))];
  String names(Iterable<WardOrder> all) => all.map((o) => '${o.what} ${o.dose}'.trim()).join(', ');
  final missed = [
    for (final d in doses)
      if ((d.end == DoseEnd.held || d.end == DoseEnd.refused) && d.time >= begin) d.name,
  ];
  final fresh = orders.where((o) => o.runs), stopped = orders.where((o) => o.state == OrderState.stopped);
  return [
    if (missed.isNotEmpty) (w.nurseMissed(missed.join(', ')), Obj.pillbottle),
    if (due > 0) (w.nurseDue(due), Obj.pillbottle),
    if (fresh.isNotEmpty) (w.nurseNewOrders(names(fresh)), Obj.prescription),
    if (stopped.isNotEmpty) (w.nurseStopped(names(stopped)), Obj.prescription),
  ];
}

Shift _shift(BuildContext context) {
  final now = context.say.now.minuteOfDay;
  return Shift.values.firstWhere((s) => now >= s.from && now < s.to, orElse: () => Shift.night);
}

/// Since this shift has begun.
bool _isNew(BuildContext context, DateTime at) {
  final now = context.say.now, ran = now.minuteOfDay - _shift(context).from;
  return now.difference(at).inMinutes <= (ran < 0 ? ran + 24 * 60 : ran);
}
