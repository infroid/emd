import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'desk_controller.dart';

/// The screen on the wall of the waiting room. Token numbers and rooms, never a name, a reason or what a doctor treats.
class FdTvScreen extends ConsumerWidget {
  const FdTvScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: context.wide
          ? EmdWideHead('Asha Clinic', numbers: [(context.say.time(context.say.now), w.today)])
          : EmdHead('Asha Clinic', sub: context.say.time(context.say.now)),
      children: [
        AsyncView(
          ref.watch(deskProvider),
          onRetry: () => ref.invalidate(deskProvider),
          builder: (context, day) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              EmdGrid(
                columns: context.wide ? day.doctors.length : 1,
                gap: 24,
                children: [for (final d in day.doctors) _Room(d, day)],
              ),
              for (final d in day.doctors)
                if (d.lateBy > 0) EmdNote(w.deskTvLate(d.lateBy), title: w.deskRoom(d.room), tone: Tone.warn),
              Center(child: EmdObject(Obj.bell, size: context.wide ? 120 : 64)),
              Words.head(w.deskTvAsk, center: true, tone: Tone.muted),
            ],
          ),
        ),
      ],
    );
  }
}

class _Room extends StatelessWidget {
  const _Room(this.d, this.day);
  final DoctorLine d;
  final DeskDay day;

  @override
  Widget build(BuildContext context) {
    final w = context.words, inside = day.inside(d), next = day.next(d);
    return EmdSlab.pad(
      label: w.deskRoom(d.room),
      children: [
        Words.head(w.deskRoom(d.room), center: true, tone: Tone.muted),
        const Gap.s(),
        EmdBig(inside?.id ?? w.deskTvFree, center: true),
        const Gap.s(),
        Words.title(next == null ? '' : w.deskTvNext(next.id), center: true, tone: Tone.act),
      ],
    );
  }
}
