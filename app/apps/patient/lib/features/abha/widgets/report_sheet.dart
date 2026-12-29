import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Tells support that something looks wrong. It denies and stops nothing, so the sheet says what goes on: [running] is true of a
/// consent, and false of a request.
void reportConsent(BuildContext context, String artefactId, {required bool running}) =>
    unawaited(context.sheet<void>((_) => _ReportSheet(artefactId, running: running)));

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet(this.artefactId, {required this.running});
  final String artefactId;
  final bool running;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final _note = TextEditingController();
  var _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, running = widget.running;
    return EmdSheet(
      title: running ? w.abhaConsentReportMisuse : w.abhaConsentReportRequest,
      sub: running ? w.abhaConsentReportRuns : w.abhaConsentReportOpen,
      foot: [EmdButton(_sending ? w.abhaConsentSending : w.abhaConsentReportSend, onPressed: _sending ? null : _send)],
      children: [
        EmdField(
          w.abhaConsentReportWhat,
          controller: _note,
          help: w.abhaConsentReportHelp,
          lines: 3,
          readOnly: _sending,
          capitals: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Future<void> _send() async {
    final w = context.words, note = _note.text.trim(), below = Navigator.of(context).context;
    setState(() => _sending = true);
    try {
      final report = await ref.read(consentsRepository).report(widget.artefactId, note: note.isEmpty ? null : note);
      if (mounted) context.closeSheet<void>();
      if (!below.mounted) return;
      below.toast(
        w.abhaConsentReported(report.reference),
        action: w.abhaConsentReportChat,
        onAction: () => below.open('supportChat', {
          'topic': widget.running ? 'recordAccess' : 'consentRequest',
          'about': widget.artefactId,
        }),
      );
    } on Failure catch (e) {
      if (mounted) setState(() => _sending = false);
      if (!below.mounted) return;
      below.toast(
        switch (e) {
          Offline() => w.abhaConsentReportOffline,
          TooSlow() => w.abhaConsentReportUnsure,
          _ => w.abhaConsentReportFailed,
        },
        kind: ToastKind.failed,
        icon: e is Offline ? EmdIcons.cloudSlash : null,
      );
    }
  }
}
