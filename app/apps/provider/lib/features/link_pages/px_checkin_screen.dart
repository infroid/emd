import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/patient_words.dart';
import 'check_in.dart';
import 'patient_language.dart';
import 'widgets/call_for_help.dart';
import 'widgets/check_in_steps.dart';
import 'widgets/no_visit.dart';

/// The question on the third day, one at a time. The way to real help is on every step.
class PxCheckinScreen extends ConsumerStatefulWidget {
  const PxCheckinScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<PxCheckinScreen> createState() => _PxCheckinScreenState();
}

class _PxCheckinScreenState extends ConsumerState<PxCheckinScreen> with Busy {
  CheckIn get _checkIn => ref.read(checkInProvider(widget.id).notifier);

  void _back(CheckInAnswers now) => now.step == 0 || now.wasSent ? context.backToVisit(widget.id) : _checkIn.before();

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(myVisitProvider(widget.id)), now = ref.watch(checkInProvider(widget.id));
    return PopScope(
      canPop: now.step == 0 || now.wasSent,
      onPopInvokedWithResult: (popped, _) => popped ? null : _back(now),
      child: PatientPage((context, languageKey) => _page(context, languageKey, loaded, now)),
    );
  }

  Widget _page(BuildContext context, Widget languageKey, AsyncValue<MyVisit> loaded, CheckInAnswers now) {
    final w = context.words, visit = loaded.value;
    return EmdPage(
      head: EmdHead(
        visit == null ? w.linkPagesCheckIn : w.linkPagesDayCheckIn(visit.checkIn.dueOn.since(visit.visitedOn)),
        leading: BackKey(onPressed: () => _back(now)),
        trailing: [languageKey],
      ),
      foot: visit == null
          ? null
          : EmdFoot(
              children: [
                CallForHelp(waits: now.step >= CheckInAnswers.steps - 1),
                _button(w, visit, now),
              ],
            ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(myVisitProvider(widget.id)),
          refused: (code) => noVisit(context, code),
          builder: (context, visit) => now.wasSent ? CheckInSent(visit, now) : CheckInStep(visit, now, _checkIn),
        ),
      ],
    );
  }

  Widget _button(AppWords w, MyVisit visit, CheckInAnswers now) {
    if (now.wasSent) return EmdButton(w.done, onPressed: () => context.backToVisit(widget.id));
    if (!now.isLast) return EmdButton(w.linkPagesNextStep, onPressed: now.canGoOn ? _checkIn.next : null);
    return EmdButton(
      w.linkPagesSendTo(shortName(visit.doctor.name)),
      onPressed: busy ? null : () => attempt(_checkIn.send),
    );
  }
}
