import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/queue.dart';

/// The screen on the wall of the waiting room. Token numbers and rooms, never a name, a reason or what a doctor treats.
class FdTvScreen extends ConsumerWidget {
  const FdTvScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    if (context.wide) return _wall(context, ref);
    return EmdPage(
      head: EmdHead('Asha Clinic', sub: context.say.time(context.say.now)),
      children: [
        AsyncView(
          ref.watch(deskProvider),
          onRetry: () => ref.invalidate(deskProvider),
          builder: (context, day) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              for (final d in day.doctors) _Room(d, day),
              for (final d in day.doctors)
                if (d.lateBy > 0) EmdNote(w.deskTvLate(d.lateBy), title: w.deskRoom(d.room), tone: Tone.warn),
              const Center(child: EmdObject(Obj.ticket, size: 64)),
              Words.head(w.deskTvAsk, center: true, tone: Tone.muted),
            ],
          ),
        ),
      ],
    );
  }

  /// On the wall the numbers take all the room there is, to be read from the last chair.
  Widget _wall(BuildContext context, WidgetRef ref) {
    final w = context.words, desk = ref.watch(deskProvider), late = desk.value?.doctors.where((d) => d.lateBy > 0);
    return EmdPage.whole(
      head: EmdWideHead('Asha Clinic', numbers: [(context.say.time(context.say.now), w.today)]),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
        child: Column(
          spacing: 24,
          children: [
            Expanded(
              child: AsyncView(
                desk,
                onRetry: () => ref.invalidate(deskProvider),
                builder: (context, day) => LayoutBuilder(
                  builder: (context, room) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 28,
                    children: [
                      for (final d in day.doctors) Expanded(child: _Room(d, day, height: room.maxHeight - 48)),
                    ],
                  ),
                ),
              ),
            ),
            for (final d in late ?? const <DoctorLine>[])
              EmdNote(w.deskTvLate(d.lateBy), title: w.deskRoom(d.room), tone: Tone.warn),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: [
                const EmdObject(Obj.ticket, size: 48),
                Flexible(child: Words.head(w.deskTvAsk, tone: Tone.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Room extends StatelessWidget {
  const _Room(this.d, this.day, {this.height});
  final DoctorLine d;
  final DeskDay day;

  /// All parts grow together until they fill it.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final w = context.words, inside = day.inside(d), next = day.next(d);
    final parts = [
      Words.head(w.deskRoom(d.room), center: true, tone: Tone.muted),
      const Gap.s(),
      EmdBig(inside?.id ?? w.deskTvFree, center: true),
      const Gap.s(),
      Words.title(next == null ? '' : w.deskTvNext(next.id), center: true, tone: Tone.act),
    ];
    return EmdSlab.pad(
      label: w.deskRoom(d.room),
      children: height == null
          ? parts
          : [
              SizedBox(
                height: height,
                child: FittedBox(child: Column(children: parts)),
              ),
            ],
    );
  }
}
