import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/queue.dart';
import 'week_controller.dart';
import 'widgets/book_sheet.dart';

/// It is booked: the slip to print, the code to scan, and the number that is called when something changes.
class FdBookedScreen extends ConsumerWidget {
  const FdBookedScreen({super.key, required this.id});

  /// The slot: day, doctor and time.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, say = context.say, doctors = ref.watch(deskProvider).value?.doctors ?? const [];
    return CarePage(
      w.deskBookedTitle,
      value: ref.watch(weekProvider),
      retry: () => ref.invalidate(weekProvider),
      panes: (context, week) {
        final s = week.slots.where((s) => s.id == id).firstOrNull;
        if (s == null || s.name == null) {
          return [
            Pane([EmdEmpty(w.deskSlotFree, obj: Obj.calendar)]),
          ];
        }
        final d = doctors.where((d) => d.id == s.line).firstOrNull;
        return [
          Pane(
            [
              EmdBig(say.clock(s.at), over: say.onDay(say.now.indiaDay.add(s.day)), center: true),
              const Gap(),
              Words.title(s.name!, center: true),
              if (d != null) Words.small(d.name, center: true),
              const Gap.slab(),
              Center(child: EmdQr('https://clinic.example.com/b/${s.id}', label: w.deskSlipQr, size: 160)),
              const Gap(),
              Words.small(w.deskSlipWhat, center: true),
              const Gap.slab(),
              EmdSlab(
                children: [
                  EmdRow('+91 ${s.phone}', icon: EmdIcons.telephone, sub: w.deskCallsIfChanged),
                  EmdRow(
                    w.deskMoveOrCancel,
                    icon: EmdIcons.calendar4,
                    onPressed: () => context.sheet<void>((_) => MoveSheet(slot: s)),
                  ),
                ],
              ),
            ],
            foot: [
              EmdButtons([
                EmdButton.secondary(w.print, icon: EmdIcons.printer, onPressed: () => context.toast(w.printing)),
                EmdButton(w.done, onPressed: () => context.back<void>()),
              ]),
            ],
          ),
        ];
      },
    );
  }
}
