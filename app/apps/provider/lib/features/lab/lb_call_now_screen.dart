import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'lab_controller.dart';

/// A value that cannot wait for a report. Someone calls the doctor, says it, and hears it read back.
class LbCallNowScreen extends ConsumerStatefulWidget {
  const LbCallNowScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LbCallNowScreen> createState() => _LbCallNowScreenState();
}

class _LbCallNowScreenState extends ConsumerState<LbCallNowScreen> with Busy {
  bool _back = false;

  Future<void> _done() async {
    if (!await attempt(() => ref.read(tubesProvider.notifier).called(widget.id)) || !mounted) return;
    context
      ..toast(context.words.labCallNoted)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labCallNow,
      value: ref.watch(tubesProvider),
      retry: () => ref.invalidate(tubesProvider),
      panes: (context, all) {
        final t = all.where((t) => t.id == widget.id).firstOrNull, v = t?.values.where((v) => v.critical).firstOrNull;
        if (t == null || v == null) {
          return [
            Pane([EmdEmpty(w.labNoTube, obj: Obj.lab)]),
          ];
        }
        return [
          Pane(
            [
              EmdBig(context.say.number(v.value, decimals: 1), unit: v.unit, center: true, tone: Tone.bad),
              Words(v.name, center: true, strong: true),
              Words.small('${t.name}, ${t.age}', center: true),
              const Gap.slab(),
              EmdSlab(
                children: [
                  EmdRow(
                    'Dr. Arjun Kulkarni',
                    obj: Obj.doctor,
                    sub: w.labOnDuty,
                    end: EmdKey(
                      EmdIcons.telephone,
                      label: w.callVerb,
                      onPressed: () => context.toast(w.labCallPretend),
                    ),
                  ),
                  EmdRow('Dr. Neha Sheikh', obj: Obj.people, sub: w.labIfNoAnswer),
                ],
              ),
              const Gap.slab(),
              EmdCheck(w.labReadBack, on: _back, onChanged: (on) => setState(() => _back = on)),
            ],
            foot: [EmdButton(w.labReached, onPressed: _back && !busy ? _done : null)],
          ),
        ];
      },
    );
  }
}
