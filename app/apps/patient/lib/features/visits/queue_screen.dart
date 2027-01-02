import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'visit_controller.dart';
import 'widgets/change_sheet.dart';
import 'widgets/visit_keys.dart';

/// My place in the queue of the clinic: my number, who is inside, and about when it is my turn. It names nobody.
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, visit = ref.watch(visitProvider(id)).value, queue = ref.watch(visitQueueProvider(id));
    final phone = visit?.place?.phone;
    return EmdPage(
      head: EmdHead(
        visit?.doctor.hospital ?? w.visitsQueue,
        sub: visit?.doctor.name,
        leading: const BackKey(),
        trailing: [
          if (phone != null)
            EmdKey(
              EmdIcons.telephone,
              label: w.visitsCallClinic,
              onPressed: () => ref.read(phoneToolsProvider).call(phone),
            ),
        ],
      ),
      foot: visit == null || !visit.coming
          ? null
          : EmdFoot(children: [EmdButton.quiet(w.visitsCannotCome, onPressed: () => changeVisit(context, visit))]),
      children: [
        AsyncView(
          queue,
          rows: 4,
          onRetry: () => ref.invalidate(visitQueueProvider(id)),
          refused: (code) => EmdEmpty(
            code == 'no_queue' ? w.visitsNoQueue : w.visitsNotFound,
            obj: Obj.calendar,
            action: w.visitsAppointments,
            onAction: () => context.swap('appointments'),
          ),
          builder: (_, queue) => _Place(queue, visit: visit),
        ),
      ],
    );
  }
}

class _Place extends ConsumerWidget {
  const _Place(this.queue, {required this.visit});
  final VisitQueue queue;
  final Visit? visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, q = queue, late = q.lateMinutes ?? 0, v = visit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.plain(
            size: 248,
            label: '${w.visitsYouAre} ${q.token}. ${_when(context)}',
            children: [
              DiscSmall(w.visitsYouAre),
              DiscNumber(q.token),
              DiscSmall(_when(context), tone: q.state == VisitQueueState.over ? Tone.muted : Tone.act),
            ],
          ),
        ),
        const Gap(),
        if (q.state == VisitQueueState.waiting)
          EmdFacts([
            if (q.insideToken case final inside?) (inside, w.visitsInside),
            ('${q.ahead ?? 0}', w.visitsAhead),
            if (q.aboutAt case final at?) (context.say.time(at), w.visitsAboutThen),
          ]),
        if (q.state == VisitQueueState.waiting && late > 0) ...[
          const Gap.slab(),
          EmdNote(w.visitsLate(late), icon: EmdIcons.clock, tone: Tone.warn),
        ],
        if (v != null && v.coming) ...[
          const Gap.slab(),
          EmdKeys.big(columns: 2, [
            KeyItem(w.visitsDirections, obj: Obj.pin, onPressed: () => showWay(ref, v)),
            if (v.checkedInAt == null)
              KeyItem(
                w.visitsCheckIn,
                obj: Obj.scan,
                say: w.visitsSayCheckIn,
                onPressed: () => context.open('abhaScan'),
              ),
          ]),
        ],
      ],
    );
  }

  String _when(BuildContext context) {
    final w = context.words, q = queue, say = context.say;
    return switch (q.state) {
      VisitQueueState.notOpen => w.visitsOpensAt(say.dayTime(q.opensAt)),
      VisitQueueState.inside => w.visitsYourTurn,
      VisitQueueState.over => w.visitsOver,
      _ => w.visitsAboutMinutes(q.aboutAt == null ? 0 : q.aboutAt!.difference(say.now).inMinutes),
    };
  }
}
