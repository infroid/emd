import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'record_words.dart';

/// One record in a list: its day, its name, and a word only when it needs a look. A tap opens it.
class RecordRow extends StatelessWidget {
  const RecordRow(HealthRecord this.record, {super.key, this.from = true}) : _ref = null;

  /// A record that something else points to. What it says is only known on its own page.
  const RecordRow.ref(RecordRef this._ref, {super.key, this.from = true}) : record = null;

  final HealthRecord? record;
  final RecordRef? _ref;

  /// Says where it was made when there is nothing else to say.
  final bool from;

  @override
  Widget build(BuildContext context) {
    final r = record, ref = _ref, day = r?.date ?? ref?.date, issuer = r?.issuer ?? ref?.issuer;
    final title = r?.title ?? ref!.title, id = r?.id ?? ref!.id;
    final remark = r == null ? null : context.remarkOnRecord(r);
    return EmdRow(
      title,
      lead: day == null ? _undated(r) : context.leafOfDay(day),
      sub: remark?.words ?? (from ? issuer ?? r?.detail : r?.detail),
      subTone: remark?.tone ?? alertTone(r?.alert) ?? Tone.muted,
      say: [title, if (day != null) context.say.date(day), ?issuer, ?r?.detail, ?remark?.words].join(', '),
      onPressed: () => context.open(r?.labReport == null ? 'recordDetail' : 'labDetail', {'id': id}),
    );
  }

  static Widget _undated(HealthRecord? r) {
    if (r != null && isTypedIn(r.category)) return EmdAvatar('', pic: categoryObj(r.category));
    return EmdLeaf.icon(r?.flag == ResultFlag.pending ? EmdIcons.hourglassSplit : EmdIcons.fileEarmarkText);
  }
}
