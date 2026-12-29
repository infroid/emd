import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/queue.dart';

/// A doctor is behind. The app works out who is affected, a person decides whether they are told.
class FdLateScreen extends ConsumerStatefulWidget {
  const FdLateScreen({super.key, required this.id});

  /// The letter of the doctor's queue.
  final String id;

  @override
  ConsumerState<FdLateScreen> createState() => _FdLateScreenState();
}

class _FdLateScreenState extends ConsumerState<FdLateScreen> with Busy {
  int? _by;
  bool _here = true, _coming = true;

  Future<void> _send(int by, int people) async {
    final w = context.words;
    if (!await attempt(() => ref.read(deskProvider.notifier).runLate(widget.id, by)) || !mounted) return;
    context
      ..toast(by == 0 ? w.deskOnTimeAgain : w.deskTold(people))
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.deskRunningLate,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final d = day.doctors.where((d) => d.id == widget.id).firstOrNull ?? day.doctors.first;
        final by = _by ?? d.lateBy, here = day.waiting(d), coming = d.free.length + 2;
        final people = (_here ? here : 0) + (_coming ? coming : 0);
        final newTime = context.say.clock(12 * 60 + 55 + by);
        return [
          Pane(
            [
              EmdRow(
                d.name,
                lead: EmdAvatar(initialsOf(d.name), pic: pictureOf(d.name)),
                sub: by == 0 ? w.deskOnTimeShort : w.deskLateBy(by),
                subTone: by == 0 ? Tone.muted : Tone.warn,
              ),
              const Gap(),
              EmdSeg(
                label: w.deskHowLate,
                options: [
                  (0, w.deskOnTimeShort),
                  for (final m in const [15, 25, 40]) (m, w.deskMinutes(m)),
                ],
                chosen: by,
                onChanged: (m) => setState(() => _by = m),
              ),
              if (by > 0) ...[
                EmdSection(w.deskTellWhom),
                EmdSlab(
                  children: [
                    EmdRow(
                      w.deskWaitingHere,
                      obj: Obj.people,
                      sub: w.deskPeople(here),
                      end: EmdSwitch(
                        label: w.deskWaitingHere,
                        on: _here,
                        onChanged: (on) => setState(() => _here = on),
                      ),
                    ),
                    EmdRow(
                      w.deskComing,
                      obj: Obj.home,
                      sub: w.deskPeople(coming),
                      end: EmdSwitch(label: w.deskComing, on: _coming, onChanged: (on) => setState(() => _coming = on)),
                    ),
                  ],
                ),
                EmdSection(w.deskTheyRead),
                EmdBubble(w.deskLateText(d.name, by, newTime)),
              ],
            ],
            foot: [
              EmdButton(
                by == 0 ? w.save : w.deskTell(people),
                onPressed: busy || (by > 0 && people == 0) ? null : () => _send(by, people),
              ),
            ],
          ),
        ];
      },
    );
  }
}
