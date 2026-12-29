import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'scan_controller.dart';
import 'widgets/tell_sheet.dart';

/// The words to a picture. A usual finding is one tap, the rest is typed. The app reads no picture by itself.
class LbScanReportScreen extends ConsumerStatefulWidget {
  const LbScanReportScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LbScanReportScreen> createState() => _LbScanReportScreenState();
}

class _LbScanReportScreenState extends ConsumerState<LbScanReportScreen> with Busy {
  /// What was seen at each part. An empty line: as usual.
  final _seen = <String, String>{};
  String _sum = '';

  /// It cannot wait. Then a doctor hears it before the report goes out.
  bool _urgent = false;
  String? _told;

  Future<void> _sign(Scan s) async {
    final w = context.words, keep = ref.read(scansProvider.notifier);
    if (!await attempt(() => keep.sign(s.id, seen: {..._seen}, report: _sum.trim(), told: _told)) || !mounted) return;
    context
      ..toast(w.labReportSigned)
      ..back<void>();
  }

  Future<void> _tell(Scan s) async {
    final who = await context.sheet<String>((_) => TellSheet('${s.name}, ${s.age}', _sum.trim()));
    if (who != null && mounted) setState(() => _told = who);
  }

  Future<void> _write(String part) async {
    final w = context.words;
    var text = _seen[part] ?? '';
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
    if (said != null && mounted) setState(() => _seen[part] = said.trim());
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
        final done = s.state == ScanState.signed, whole = _seen.length == s.kind.parts.length && _sum.trim().isNotEmpty;
        return [
          Pane(
            [
              Center(child: EmdObject(s.obj, size: 92)),
              const Gap(),
              Words.title(s.what, center: true),
              Words.small('${s.name}, ${s.age}. ${w.labPictures(s.pictures)}', center: true),
              const Gap.slab(),
              EmdSlab(children: [for (final p in s.kind.parts) _part(context, p, done ? s.seen : _seen, open: !done)]),
              const Gap(),
              if (done) ...[
                EmdNote(s.report ?? '', title: w.labInShort, icon: EmdIcons.check2),
                if (s.told != null) EmdStateLine(w.labToldTo(s.told!), icon: EmdIcons.telephone, tone: Tone.act),
              ] else ...[
                EmdField(
                  w.labInShort,
                  lines: 2,
                  capitals: TextCapitalization.sentences,
                  onChanged: (t) => setState(() => _sum = t),
                ),
                const Gap(),
                if (_told == null)
                  EmdCheck(w.labCannotWait, on: _urgent, onChanged: (on) => setState(() => _urgent = on))
                else
                  EmdStateLine(w.labToldTo(_told!), icon: EmdIcons.telephone, tone: Tone.act),
              ],
            ],
            foot: [
              if (!done && _urgent && _told == null)
                EmdButton(
                  w.labCallFirst,
                  icon: EmdIcons.telephone,
                  onPressed: _sum.trim().isEmpty ? null : () => _tell(s),
                )
              else if (!done)
                EmdButton(w.labSign, onPressed: whole && !busy ? () => _sign(s) : null),
            ],
          ),
        ];
      },
    );
  }

  Widget _part(BuildContext context, String part, Map<String, String> seen, {required bool open}) {
    final w = context.words, text = seen[part], usual = text?.isEmpty ?? false;
    return EmdRow(
      w.labPart(part),
      sub: usual ? w.labUsual : text,
      subTone: usual ? Tone.muted : Tone.warn,
      end: text != null || !open
          ? null
          : EmdButton.secondary(
              w.labUsual,
              small: true,
              label: '${w.labPart(part)}, ${w.labUsual}',
              onPressed: () => setState(() => _seen[part] = ''),
            ),
      onPressed: open ? () => _write(part) : null,
    );
  }
}
