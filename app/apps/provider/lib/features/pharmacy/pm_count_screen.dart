import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stock_controller.dart';

/// Counts a shelf, one batch at a time. The number in the book shows only after the count is typed, so that nobody copies it.
class PmCountScreen extends ConsumerStatefulWidget {
  const PmCountScreen({super.key});

  @override
  ConsumerState<PmCountScreen> createState() => _PmCountScreenState();
}

class _PmCountScreenState extends ConsumerState<PmCountScreen> {
  int _at = 0;
  int? _typed;
  String? _why;
  final _number = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _number.clear();
    setState(() {
      _at++;
      _typed = null;
      _why = null;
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
                words: lines.isEmpty ? null : w.pharmacyCountedWhat,
              ),
            ]),
          ];
        }
        final (s, b) = lines[_at];
        final gap = _typed == null ? null : _typed! - b.have;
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
              EmdField(
                w.pharmacyHowMany,
                controller: _number,
                keyboard: TextInputType.number,
                onChanged: (t) => setState(() {
                  _typed = int.tryParse(t);
                  _why = null;
                }),
              ),
              if (gap != null) ...[
                const Gap(),
                EmdFacts([('${b.have}', w.pharmacyInBook), ('$gap', w.pharmacyGap)]),
                if (gap != 0) ...[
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
            ],
            foot: [EmdButton(w.next, onPressed: gap == null || (gap != 0 && _why == null) ? null : _next)],
          ),
        ];
      },
    );
  }
}
