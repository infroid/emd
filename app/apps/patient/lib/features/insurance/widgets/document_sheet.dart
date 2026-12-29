import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import '../insurance_controller.dart';
import 'insurance_words.dart';

/// Who runs the policy of a claim, for the sentence that says who gets a file.
String insurerOf(WidgetRef ref, AppWords w, String policyId) =>
    ref.watch(insurancePoliciesProvider).value?.where((p) => p.id == policyId).firstOrNull?.insurer ??
    w.insuranceInsurer;

/// Sends the one document the insurer asked for. Nothing leaves the phone before the person presses Send.
class DocumentSheet extends ConsumerStatefulWidget {
  const DocumentSheet(this.claim, this.asked, {super.key});
  final Claim claim;
  final ClaimDocument asked;

  @override
  ConsumerState<DocumentSheet> createState() => _DocumentSheetState();
}

class _DocumentSheetState extends ConsumerState<DocumentSheet> {
  late final _sender = ClaimSender(ref.read(careRepository));
  PickedFile? _file;
  var _busy = false;

  Future<void> _pick() async {
    final file = await pickFile(context, ref);
    if (mounted && file != null) setState(() => _file = file);
  }

  Future<void> _send(PickedFile file, String insurer) async {
    setState(() => _busy = true);
    try {
      await _sender.document(widget.claim, widget.asked, file);
      if (!mounted) return;
      context.toast(context.words.insuranceSent(insurer));
      context.closeSheet<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      context.toastClaimFailure(e);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, file = _file, insurer = insurerOf(ref, w, widget.claim.policyId);
    return EmdSheet(
      title: w.insuranceDocument(widget.asked.kind.name),
      sub: widget.asked.note,
      foot: [
        if (_busy)
          EmdWait(w.insuranceSending)
        else
          EmdButton(w.insuranceSendTo(insurer), onPressed: file == null ? null : () => _send(file, insurer)),
      ],
      children: [
        if (file == null)
          EmdRow(w.insuranceAddFile, obj: Obj.report, onPressed: _pick)
        else
          PickedRow(file, onRemove: _busy ? null : () => setState(() => _file = null)),
        const Gap.s(),
        EmdNote(w.insuranceOnlyThis(insurer), icon: EmdIcons.lock),
      ],
    );
  }
}
