import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/queue.dart';
import '../../shared/rupees.dart';

/// The token to show or to print. Its code opens a page with the live wait, without an app and without a name.
class FdTokenScreen extends ConsumerWidget {
  const FdTokenScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.deskToken,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final t = day.tokens.where((t) => t.id == id).firstOrNull;
        if (t == null) {
          return [
            Pane([EmdEmpty(w.deskTokenGone, obj: Obj.ticket)]),
          ];
        }
        final d = day.doctors.firstWhere((d) => d.id == t.line);
        final before = day.of(d).where((o) => o.here).takeWhile((o) => o.id != t.id).length;
        return [
          Pane(
            [
              EmdBig(t.id, over: t.private ? w.deskPrivate : t.name, center: true),
              const Gap(),
              Words.title(w.deskAboutMinutes((before + 1) * d.minutes + d.lateBy), center: true),
              Words.small('${d.name}, ${w.deskRoom(d.room)}', center: true),
              const Gap.slab(),
              Center(child: EmdQr('https://clinic.example.com/t/${t.id}', label: w.deskTokenQr(t.id), size: 170)),
              const Gap(),
              Words.small(w.deskTokenScan, center: true),
            ],
            foot: [
              EmdButtons([
                EmdButton.secondary(w.print, icon: EmdIcons.printer, onPressed: () => context.toast(w.printing)),
                if (t.open > 0)
                  EmdButton(
                    w.deskTakeFee(context.say.rupees(t.open)),
                    onPressed: () => context.swap('fdFee', {'id': t.id}),
                  )
                else
                  EmdButton(w.done, onPressed: () => context.back<void>()),
              ]),
            ],
          ),
        ];
      },
    );
  }
}
