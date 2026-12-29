import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/incidents.dart';
import '../../shared/role.dart';

/// Something went wrong: a fall, a wrong medicine, a needle. Quick to write, and nobody is blamed: it goes to the one who answers for quality.
/// What a hospital has to report outside is for a lawyer to confirm.
class StWrongScreen extends ConsumerStatefulWidget {
  const StWrongScreen({super.key, this.bed});

  /// Where it happened. Null: opened from the own page.
  final String? bed;

  @override
  ConsumerState<StWrongScreen> createState() => _StWrongScreenState();
}

class _StWrongScreenState extends ConsumerState<StWrongScreen> with Busy {
  IncidentKind? _kind;
  Hurt? _hurt;
  late String _where = widget.bed ?? '';
  String _what = '';
  bool _sent = false;

  bool get _ready => _kind != null && _hurt != null && _where.trim().isNotEmpty && _what.trim().isNotEmpty;

  Future<void> _send() async {
    final by = seatOf(RoleScope.of(context)).person, keep = ref.read(incidentsProvider.notifier);
    if (await attempt(() => keep.add(_kind!, _what.trim(), _where.trim(), hurt: _hurt!, by: by)) && mounted) {
      setState(() => _sent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.wentWrong,
      value: ref.watch(incidentsProvider),
      retry: () => ref.invalidate(incidentsProvider),
      panes: (context, _) => [
        if (_sent)
          Pane([
            EmdMoment(
              w.entryWrongSent,
              obj: Obj.clipboard,
              words: w.entryWrongReads,
              children: [EmdButton(w.done, onPressed: () => context.back<void>())],
            ),
          ])
        else
          Pane(
            [
              const Center(child: EmdObject(Obj.flag, size: 72)),
              const Gap(),
              EmdPills<IncidentKind>(
                label: w.entryWrongWhat,
                options: [for (final k in IncidentKind.values) (k, w.incidentKind(k.name))],
                chosen: {?_kind},
                onChanged: (k) => setState(() => _kind = k),
              ),
              EmdSection(w.entryWrongHurt),
              EmdSeg<Hurt?>(
                label: w.entryWrongHurt,
                options: [for (final h in Hurt.values) (h, w.incidentHurt(h.name))],
                chosen: _hurt,
                onChanged: (h) => setState(() => _hurt = h),
              ),
              if (_hurt == Hurt.badly) ...[
                const Gap(),
                EmdStateLine(w.entryWrongDoctor, icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
              ],
              const Gap(),
              if (widget.bed == null) ...[
                EmdField(w.entryWrongWhere, hint: w.entryWrongWhereHint, onChanged: (t) => setState(() => _where = t)),
                const Gap(),
              ],
              EmdField(
                w.entryWrongHow,
                lines: 3,
                capitals: TextCapitalization.sentences,
                onChanged: (t) => setState(() => _what = t),
              ),
            ],
            foot: [EmdButton(w.send, onPressed: _ready && !busy ? _send : null)],
          ),
      ],
    );
  }
}
