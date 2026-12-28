import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'counter_controller.dart';

/// Requests from the patient app. May I give this without a new prescription?
class PmRefillsScreen extends ConsumerStatefulWidget {
  const PmRefillsScreen({super.key});

  @override
  ConsumerState<PmRefillsScreen> createState() => _PmRefillsScreenState();
}

class _PmRefillsScreenState extends ConsumerState<PmRefillsScreen> with Busy {
  String? _picked;

  Future<void> _set(Refill r, RefillState to) async {
    final w = context.words;
    if (!await attempt(() => ref.read(refillsProvider.notifier).set(r.id, to)) || !mounted) return;
    context.toast(to == RefillState.packed ? w.pharmacyPackedTold(r.name) : w.pharmacyAskedDoctor);
    setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.pharmacyRefills,
      root: true,
      value: ref.watch(refillsProvider),
      retry: () => ref.invalidate(refillsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoRefills, obj: Obj.pillbottle)]),
          ];
        }
        final now =
            all.where((r) => r.id == _picked).firstOrNull ??
            all.firstWhere((r) => r.state == RefillState.asked, orElse: () => all.first);
        return [
          Pane([
            EmdSlab.pad(
              children: [
                EmdRow(now.name, lead: PatientFace(now.name), sub: now.medicine),
                const Gap(),
                EmdDayBar([
                  for (var i = 0; i < now.allowed; i += 30)
                    i < now.given
                        ? BarPart.done
                        : i < now.given + now.asks
                        ? BarPart.now
                        : BarPart.open,
                  if (!now.fits) BarPart.bad,
                ], label: w.pharmacyRefillSay(now.given, now.asks, now.allowed)),
                const Gap(),
                EmdFacts([
                  ('${now.given}', w.pharmacyGivenWord),
                  ('${now.asks}', w.pharmacyAsks),
                  ('${now.allowed}', w.pharmacyAllowed),
                ]),
                const Gap(),
                Words(
                  now.fits ? w.pharmacyFits(now.until) : w.pharmacyUsedUp,
                  center: true,
                  tone: now.fits ? Tone.muted : Tone.warn,
                ),
                const Gap(),
                if (now.state != RefillState.asked)
                  EmdStateLine(w.pharmacyRefillState(now.state.name), icon: EmdIcons.check2, tone: Tone.act)
                else if (now.fits)
                  EmdButton(w.pharmacyPacked, wide: true, onPressed: busy ? null : () => _set(now, RefillState.packed))
                else
                  EmdButton(
                    w.pharmacyAskDoctor,
                    wide: true,
                    onPressed: busy ? null : () => _set(now, RefillState.toDoctor),
                  ),
              ],
            ),
          ], flex: 3),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.pharmacyThen, first: context.wide),
              EmdSlab(
                children: [
                  for (final r in all)
                    if (r != now)
                      EmdRow(
                        r.name,
                        lead: PatientFace(r.name),
                        sub: r.state == RefillState.asked ? r.medicine : w.pharmacyRefillState(r.state.name),
                        subTone: r.state == RefillState.asked ? Tone.muted : Tone.act,
                        onPressed: () => setState(() => _picked = r.id),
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
