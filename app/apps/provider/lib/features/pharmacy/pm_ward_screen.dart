import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'register_controller.dart';
import 'stock_controller.dart';
import 'wards_controller.dart';

/// What the wards wait for, the urgent one first. Each medicine is scanned out of its batch, like at the counter.
class PmWardScreen extends ConsumerStatefulWidget {
  const PmWardScreen({super.key});

  @override
  ConsumerState<PmWardScreen> createState() => _PmWardScreenState();
}

class _PmWardScreenState extends ConsumerState<PmWardScreen> with Busy {
  String? _picked;

  /// How many out of which batch, for each medicine.
  final _packed = <String, Map<String, int>>{};
  int _there(String name) => _packed[name]?.values.fold<int>(0, (a, b) => a + b) ?? 0;

  /// One scan is one batch: as many as the ward needs, or as many as are in it.
  void _scan(String name, int need, StockItem? item) {
    final from = _packed[name] ?? const <String, int>{}, next = item?.next(taken: from);
    if (next == null) return context.toast(context.words.pharmacyShelfEmpty, kind: ToastKind.news);
    final now = (next.have - (from[next.no] ?? 0)).clamp(0, need - _there(name));
    setState(() => _packed[name] = {...from, next.no: (from[next.no] ?? 0) + now});
  }

  Future<void> _send(WardAsk a) async {
    if (!await attempt(() => ref.read(wardAsksProvider.notifier).send(a, {..._packed})) || !mounted) return;
    context.toast(context.words.pharmacySentTo(a.ward), icon: EmdIcons.boxSeam);
    setState(() {
      _packed.clear();
      _picked = null;
    });
  }

  Widget _line(BuildContext context, String name, int need, StockItem? item) {
    final w = context.words, from = _packed[name] ?? const <String, int>{}, there = _there(name);
    final next = item?.next(taken: from), whole = there >= need;
    return EmdRow(
      name,
      sub: [w.pharmacyOf(there, need), if (whole) ...from.keys else next?.no ?? w.pharmacyShelfEmpty].join(', '),
      subTone: whole ? Tone.muted : Tone.warn,
      end: whole
          ? const EmdTick(on: true)
          : next == null
          ? null
          : EmdButton.secondary(
              w.pharmacyScan,
              small: true,
              label: '${w.pharmacyScan}, $name',
              onPressed: busy ? null : () => _scan(name, need, item),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, stock = ref.watch(stockProvider).value ?? const <StockItem>[];
    ref.watch(registerProvider);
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
        StockItem? item(String name) => stock.where((s) => s.name == name).firstOrNull;
        final whole = now.lines.every((l) => _there(l.$1) >= l.$2);
        // what the shelf does not have cannot hold up the rest
        final ready = now.lines.every(
          (l) => _there(l.$1) >= l.$2 || item(l.$1)?.next(taken: _packed[l.$1] ?? {}) == null,
        );
        return [
          Pane(
            [
              EmdRow(
                now.ward,
                obj: Obj.bag,
                sub: [if (now.urgent) w.pharmacyUrgent, w.pharmacyOrderedBy(now.doctor)].join('. '),
                subTone: now.urgent ? Tone.bad : Tone.muted,
              ),
              const Gap(),
              EmdSlab(children: [for (final (name, n) in now.lines) _line(context, name, n, item(name))]),
            ],
            flex: 3,
            foot: [
              EmdButton(
                whole || !ready ? w.pharmacySend : w.pharmacySendPart,
                wide: true,
                onPressed: busy || !ready || _packed.isEmpty ? null : () => _send(now),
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
