import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'stock_controller.dart';

/// Counts a shelf, one batch at a time. The number of the book shows only after "Next", so that nobody copies it. Each count changes the
/// book at once: whoever is called away loses nothing.
class PmCountScreen extends ConsumerStatefulWidget {
  const PmCountScreen({super.key});

  @override
  ConsumerState<PmCountScreen> createState() => _PmCountScreenState();
}

class _PmCountScreenState extends ConsumerState<PmCountScreen> with Busy {
  int _at = 0, _gaps = 0;
  int? _typed;

  /// The count is given, and the book says something else.
  bool _differs = false;
  String? _why;
  final _number = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _save(StockItem s, Batch b) async {
    final by = seatOf(RoleScope.of(context)).person, have = _typed!;
    if (!await attempt(() => ref.read(stockProvider.notifier).counted(s.id, b.no, have, by: by, why: _why))) return;
    if (!mounted) return;
    if (have != b.have) _gaps++;
    _at++;
    _empty();
  }

  void _empty() {
    FocusScope.of(context).unfocus();
    _number.clear();
    setState(() {
      _typed = null;
      _why = null;
      _differs = false;
    });
  }

  Future<void> _reason() async {
    final w = context.words;
    final why = await context.askOne(w.pharmacyWhyGap, const [
      'broken',
      'unbilled',
      'unknown',
    ], say: w.pharmacyGapReason);
    if (why != null) setState(() => _why = why);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.pharmacyCount,
      value: ref.watch(stockProvider),
      retry: () => ref.invalidate(stockProvider),
      panes: (context, all) {
        final lines = [
          for (final s in all)
            for (final b in s.batches)
              if (!b.held) (s, b),
        ];
        if (_at >= lines.length) {
          return [
            Pane([
              EmdMoment(
                lines.isEmpty ? w.pharmacyNoStock : w.pharmacyCounted,
                obj: Obj.tick,
                words: lines.isEmpty ? null : w.pharmacyCountGaps(_gaps),
              ),
            ]),
          ];
        }
        final (s, b) = lines[_at];
        final gap = (_typed ?? 0) - b.have;
        return [
          Pane(
            [
              EmdSteps(at: _at, of: lines.length, label: w.pharmacyCountSay(_at, lines.length)),
              const Gap(),
              const Center(child: EmdObject(Obj.pillbottle, size: 92)),
              const Gap(),
              Words.title(s.name, center: true),
              Words.small(w.pharmacyBatchOn(b.no, s.shelf), center: true),
              const Gap(),
              if (!_differs)
                EmdField(
                  w.pharmacyHowMany,
                  controller: _number,
                  keyboard: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (t) => setState(() => _typed = int.tryParse(t)),
                )
              else ...[
                EmdFacts([
                  ('$_typed', w.pharmacyCountedWord),
                  ('${b.have}', w.pharmacyInBook),
                  (gap > 0 ? '+$gap' : '−${-gap}', w.pharmacyGap),
                ]),
                const Gap(),
                EmdSlab(
                  children: [
                    EmdRow(
                      w.pharmacyWhyGap,
                      sub: _why == null ? w.pharmacyChoose : w.pharmacyGapReason(_why!),
                      subTone: _why == null ? Tone.warn : Tone.muted,
                      onPressed: _reason,
                    ),
                  ],
                ),
              ],
            ],
            foot: [
              if (_differs)
                EmdButtons([
                  EmdButton.secondary(w.pharmacyCountAgain, onPressed: busy ? null : _empty),
                  EmdButton(w.save, onPressed: busy || _why == null ? null : () => _save(s, b)),
                ])
              else
                EmdButton(
                  w.next,
                  onPressed: busy || _typed == null
                      ? null
                      : () => gap == 0 ? _save(s, b) : setState(() => _differs = true),
                ),
            ],
          ),
        ];
      },
    );
  }
}
