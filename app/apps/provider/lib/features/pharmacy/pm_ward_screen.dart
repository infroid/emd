import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'stock_controller.dart';

/// What the wards wait for, the urgent one first.
class PmWardScreen extends ConsumerStatefulWidget {
  const PmWardScreen({super.key});

  @override
  ConsumerState<PmWardScreen> createState() => _PmWardScreenState();
}

class _PmWardScreenState extends ConsumerState<PmWardScreen> with Busy {
  String? _picked;
  final _packed = <String>{};

  Future<void> _send(WardAsk a) async {
    if (!await attempt(() => ref.read(wardAsksProvider.notifier).send(a.id)) || !mounted) return;
    context.toast(context.words.pharmacySentTo(a.ward), icon: EmdIcons.boxSeam);
    setState(() {
      _packed.clear();
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.pharmacyWards,
      value: ref.watch(wardAsksProvider),
      retry: () => ref.invalidate(wardAsksProvider),
      panes: (context, all) {
        final open = [
          for (final a in all)
            if (!a.sent) a,
        ];
        if (open.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoWards, obj: Obj.tick)]),
          ];
        }
        final now = open.where((a) => a.id == _picked).firstOrNull ?? open.first;
        return [
          Pane(
            [
              EmdRow(
                now.ward,
                obj: Obj.bag,
                sub: now.urgent ? w.pharmacyUrgent : '${now.who}, ${now.at}',
                subTone: now.urgent ? Tone.bad : Tone.muted,
              ),
              const Gap(),
              EmdSlab(
                children: [
                  for (final (name, n) in now.lines)
                    EmdRow(
                      name,
                      value: '$n',
                      picked: _packed.contains(name),
                      many: true,
                      onPressed: () =>
                          setState(() => _packed.contains(name) ? _packed.remove(name) : _packed.add(name)),
                    ),
                ],
              ),
            ],
            flex: 3,
            foot: [
              EmdButton(
                w.pharmacySend,
                wide: true,
                onPressed: busy || !now.lines.every((l) => _packed.contains(l.$1)) ? null : () => _send(now),
              ),
            ],
          ),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.pharmacyThen, first: context.wide),
              EmdSlab(
                children: [
                  for (final a in all)
                    if (a != now)
                      EmdRow(
                        a.ward,
                        sub: a.who,
                        when: a.sent ? null : a.at,
                        end: a.sent ? const EmdTick(on: true) : null,
                        onPressed: a.sent
                            ? null
                            : () => setState(() {
                                _picked = a.id;
                                _packed.clear();
                              }),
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
