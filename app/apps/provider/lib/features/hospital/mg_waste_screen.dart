import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'people_controller.dart';

/// The waste round of the day: each colour on the scale, then the slip of the van. For a lawyer to confirm.
class MgWasteScreen extends ConsumerStatefulWidget {
  const MgWasteScreen({super.key});

  @override
  ConsumerState<MgWasteScreen> createState() => _MgWasteScreenState();
}

class _MgWasteScreenState extends ConsumerState<MgWasteScreen> with Busy {
  final _kilos = <WasteBag, double>{};
  bool _slip = false, _done = false;

  Future<void> _save() async {
    if (await attempt(() => ref.read(wasteProvider.notifier).add(_kilos)) && mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, sum = _kilos.values.fold(0.0, (a, b) => a + b);
    return CarePage(
      w.hospitalWaste,
      value: ref.watch(wasteProvider),
      retry: () => ref.invalidate(wasteProvider),
      panes: (context, all) => [
        if (_done)
          Pane([
            EmdMoment(w.hospitalWasteDone, obj: Obj.bin, words: w.hospitalKilos(context.say.number(sum, decimals: 1))),
          ])
        else
          Pane(
            [
              const Center(child: EmdObject(Obj.bin, size: 72)),
              const Gap(),
              EmdBig(context.say.number(sum, decimals: 1), over: w.hospitalKiloWord, center: true),
              const Gap(),
              for (var i = 0; i < 4; i += 2) ...[
                Row(
                  children: [
                    Expanded(child: _field(context, WasteBag.values[i])),
                    const SizedBox(width: 12),
                    Expanded(child: _field(context, WasteBag.values[i + 1])),
                  ],
                ),
                const Gap(),
              ],
              EmdSlab(
                children: [
                  EmdRow(
                    w.hospitalSlip,
                    obj: Obj.camera,
                    sub: _slip ? w.done : w.hospitalTakePhoto,
                    subTone: _slip ? Tone.muted : Tone.act,
                    end: _slip ? const EmdTick(on: true) : null,
                    onPressed: () => setState(() => _slip = true),
                  ),
                ],
              ),
            ],
            foot: [EmdButton(w.hospitalSaveRound, onPressed: _slip && _kilos.length == 4 && !busy ? _save : null)],
          ),
        if (all.isNotEmpty)
          Pane([
            EmdSection(w.hospitalRounds, first: context.wide),
            EmdSlab(
              children: [
                for (final r in all.take(7))
                  EmdRow(
                    context.say.date(r.day, weekday: true),
                    value: context.say.number(r.sum, decimals: 1),
                    unit: 'kg',
                    onPressed: () => _open(r),
                  ),
              ],
            ),
          ]),
      ],
    );
  }

  void _open(WasteRound r) {
    final w = context.words;
    context.sheet<void>(
      (_) => EmdSheet(
        title: context.say.onDay(r.day),
        children: [
          EmdSlab.pad(
            children: [
              EmdFactLines([
                for (final MapEntry(key: bag, value: kilos) in r.kilos.entries)
                  FactLine(w.hospitalBag(bag.name), '${context.say.number(kilos, decimals: 1)} kg'),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(BuildContext context, WasteBag bag) => EmdField(
    context.words.hospitalBag(bag.name),
    hint: '0.0',
    keyboard: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (t) => setState(() {
      final kilos = double.tryParse(t);
      kilos == null ? _kilos.remove(bag) : _kilos[bag] = kilos;
    }),
  );
}
