import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/calls.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';

/// A nurse calls the doctor. One press says "I am coming", and the nurse sees it.
class StCallScreen extends ConsumerStatefulWidget {
  const StCallScreen({super.key, required this.id});

  /// The bed or the token.
  final String id;

  @override
  ConsumerState<StCallScreen> createState() => _StCallScreenState();
}

class _StCallScreenState extends ConsumerState<StCallScreen> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.noticesCall,
      value: ref.watch(callsProvider),
      retry: () => ref.invalidate(callsProvider),
      panes: (context, all) {
        final c = all.where((c) => c.id == widget.id).firstOrNull;
        if (c == null) {
          return [
            Pane([EmdEmpty(w.noticesNoCall, obj: Obj.bell)]),
          ];
        }
        final coming = c.comingAt;
        return [
          Pane(
            [
              EmdMoment(c.patient, obj: Obj.bell),
              Words(c.what, tone: Tone.bad, strong: true, center: true),
              const Gap.slab(),
              EmdFactLines([
                FactLine(w.noticesWhere, c.where),
                FactLine(w.noticesFrom, c.from),
                FactLine(w.noticesSince, context.ago(c.at)),
              ]),
              if (coming != null) ...[
                const Gap(),
                EmdStateLine(w.noticesKnows(context.firstNameOf(c.from)), icon: EmdIcons.checkCircle),
              ],
            ],
            foot: [
              if (coming == null)
                EmdButton(
                  c.byPhone ? w.noticesCallBack : w.noticesComing,
                  onPressed: busy ? null : () => attempt(() => ref.read(callsProvider.notifier).coming(c.id)),
                ),
              if (c.onWard && EmdRoutes.of(context).byName.containsKey('dxStay'))
                EmdButton.quiet(w.noticesOpenBed, onPressed: () => context.open('dxStay', {'id': c.id})),
            ],
          ),
        ];
      },
    );
  }
}
