import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'items_controller.dart';

/// Which ward waits for something? The urgent one first, ticked off at the shelf.
class SkAsksScreen extends ConsumerStatefulWidget {
  const SkAsksScreen({super.key});

  @override
  ConsumerState<SkAsksScreen> createState() => _SkAsksScreenState();
}

class _SkAsksScreenState extends ConsumerState<SkAsksScreen> with Busy {
  String? _picked;
  final _got = <String>{};

  Future<void> _send(StoreAsk a) async {
    if (!await attempt(() => ref.read(asksProvider.notifier).send(a.id)) || !mounted) return;
    context.toast(context.words.storeOnItsWay(a.ward), icon: EmdIcons.boxSeam);
    setState(() {
      _got.clear();
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.storeAsks,
      root: true,
      value: ref.watch(asksProvider),
      retry: () => ref.invalidate(asksProvider),
      panes: (context, all) {
        final open = [
          for (final a in all)
            if (!a.sent) a,
        ];
        if (open.isEmpty) {
          return [
            Pane([EmdEmpty(w.storeNoAsks, obj: Obj.tick)]),
          ];
        }
        final now = open.where((a) => a.id == _picked).firstOrNull ?? open.first;
        return [
          Pane(
            [
              EmdRow(
                now.ward,
                obj: Obj.bed,
                sub: now.urgent ? w.storeUrgent(now.at) : '${now.who}, ${now.at}',
                subTone: now.urgent ? Tone.bad : Tone.muted,
              ),
              const Gap(),
              EmdSlab(
                children: [
                  for (final (name, n) in now.lines)
                    EmdRow(
                      name,
                      value: '$n',
                      picked: _got.contains(name),
                      many: true,
                      onPressed: () => setState(() => _got.contains(name) ? _got.remove(name) : _got.add(name)),
                    ),
                ],
              ),
            ],
            flex: 3,
            foot: [
              EmdButton(
                w.storeSendAll,
                wide: true,
                onPressed: busy || !now.lines.every((l) => _got.contains(l.$1)) ? null : () => _send(now),
              ),
            ],
          ),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.storeThen, first: context.wide),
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
                                _got.clear();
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
