import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'scan_controller.dart';

/// The words to a picture. A usual finding is one tap, the rest is typed. The app reads no picture by itself.
class LbScanReportScreen extends ConsumerStatefulWidget {
  const LbScanReportScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LbScanReportScreen> createState() => _LbScanReportScreenState();
}

class _LbScanReportScreenState extends ConsumerState<LbScanReportScreen> with Busy {
  static const _parts = ['lungs', 'heart', 'bones'];
  final _off = <String, String>{};
  final _seen = <String>{};
  String _sum = '';

  Future<void> _sign(Scan s) async {
    final w = context.words;
    final keep = ref.read(scansProvider.notifier);
    if (!await attempt(() => keep.set(s.id, state: ScanState.signed, report: _sum.trim())) || !mounted) return;
    context
      ..toast(w.labReportSigned)
      ..back<void>();
  }

  Future<void> _write(String part) async {
    final w = context.words;
    var text = _off[part] ?? '';
    final said = await context.sheet<String>(
      (context) => EmdSheet(
        title: w.labPart(part),
        foot: [
          EmdButton(w.save, onPressed: () => context.closeSheet(text)),
          EmdButton.quiet(w.labUsual, onPressed: () => context.closeSheet('')),
        ],
        children: [
          EmdField(
            w.labWhatYouSee,
            start: text,
            lines: 3,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => text = t,
          ),
        ],
      ),
    );
    if (said == null) return;
    setState(() {
      _seen.add(part);
      said.trim().isEmpty ? _off.remove(part) : _off[part] = said.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labReport,
      value: ref.watch(scansProvider),
      retry: () => ref.invalidate(scansProvider),
      panes: (context, all) {
        final s = all.where((s) => s.id == widget.id).firstOrNull;
        if (s == null) {
          return [
            Pane([EmdEmpty(w.labNoScans, obj: Obj.scan)]),
          ];
        }
        final done = s.state == ScanState.signed;
        return [
          Pane(
            [
              Center(child: EmdObject(s.obj, size: 120)),
              const Gap(),
              Words.title(s.what, center: true),
              Words.small('${s.name}, ${s.age}', center: true),
              const Gap.slab(),
              if (done)
                EmdNote(s.report ?? '', icon: EmdIcons.check2)
              else ...[
                EmdSlab(
                  children: [
                    for (final p in _parts)
                      EmdRow(
                        w.labPart(p),
                        sub: _off[p] ?? (_seen.contains(p) ? w.labUsual : null),
                        subTone: _off.containsKey(p) ? Tone.warn : Tone.muted,
                        end: _seen.contains(p)
                            ? null
                            : EmdButton.secondary(
                                w.labUsual,
                                small: true,
                                onPressed: () => setState(() => _seen.add(p)),
                              ),
                        onPressed: () => _write(p),
                      ),
                  ],
                ),
                const Gap(),
                EmdField(
                  w.labInShort,
                  lines: 2,
                  capitals: TextCapitalization.sentences,
                  onChanged: (t) => setState(() => _sum = t),
                ),
              ],
            ],
            foot: [
              if (!done)
                EmdButton(
                  w.labSign,
                  onPressed: _seen.length < _parts.length || _sum.trim().isEmpty || busy ? null : () => _sign(s),
                ),
            ],
          ),
        ];
      },
    );
  }
}
