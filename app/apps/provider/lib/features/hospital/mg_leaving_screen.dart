import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'house_controller.dart';

/// Three things hold a bed on the last day: the summary, the bill, the medicines. Who has it, and since when?
class MgLeavingScreen extends ConsumerStatefulWidget {
  const MgLeavingScreen({super.key});

  @override
  ConsumerState<MgLeavingScreen> createState() => _MgLeavingScreenState();
}

class _MgLeavingScreenState extends ConsumerState<MgLeavingScreen> with Busy {
  String? _picked;
  final _reminded = <String>{};

  Future<void> _gone(Leaver l) async {
    if (!await attempt(() => ref.read(leaversProvider.notifier).gone(l.bed)) || !mounted) return;
    context.toast(context.words.hospitalBedFree(l.bed));
    setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalLeaving,
      value: ref.watch(leaversProvider),
      retry: () => ref.invalidate(leaversProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoLeavers, obj: Obj.home)]),
          ];
        }
        final now = all.where((l) => l.bed == _picked).firstOrNull ?? all.first;
        return [
          Pane(
            [
              EmdRow(
                now.name,
                lead: EmdAvatar(now.bed),
                sub: w.hospitalToldFor(context.say.span(Duration(minutes: now.told))),
              ),
              const Gap(),
              EmdSlab(
                children: [
                  for (final k in HoldKind.values)
                    EmdRow(
                      w.hospitalHold(k.name),
                      obj: switch (k) {
                        HoldKind.summary => Obj.letter,
                        HoldKind.bill => Obj.receipt,
                        HoldKind.medicines => Obj.pillbottle,
                      },
                      sub: now.holds[k],
                      subTone: Tone.warn,
                      end: now.holds[k] == null
                          ? const EmdTick(on: true)
                          : EmdButton.secondary(
                              _reminded.contains(now.bed + k.name) ? w.hospitalReminded : w.remind,
                              small: true,
                              onPressed: _reminded.contains(now.bed + k.name)
                                  ? null
                                  : () => setState(() => _reminded.add(now.bed + k.name)),
                            ),
                    ),
                ],
              ),
            ],
            flex: 3,
            foot: [
              EmdButton(
                now.holds.isEmpty ? w.hospitalGone : w.hospitalHoldsLeft(now.holds.length),
                wide: true,
                onPressed: now.holds.isEmpty && !busy ? () => _gone(now) : null,
              ),
            ],
          ),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.hospitalAlso, first: context.wide),
              EmdSlab(
                children: [
                  for (final l in all)
                    if (l != now)
                      EmdRow(
                        l.name,
                        lead: EmdAvatar(l.bed),
                        sub: l.holds.isEmpty ? w.hospitalReady : w.hospitalHoldsLeft(l.holds.length),
                        subTone: l.holds.isEmpty ? Tone.act : Tone.muted,
                        onPressed: () => setState(() => _picked = l.bed),
                      ),
                ],
              ),
            ],
          ], flex: 2),
        ];
      },
    );
  }
}
