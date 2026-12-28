import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../pharmacy_controller.dart';

/// Adds the prescription for medicines that have none on file. It closes when the paper has arrived.
class PaperSheet extends ConsumerStatefulWidget {
  const PaperSheet({super.key, required this.names});
  final String names;

  @override
  ConsumerState<PaperSheet> createState() => _PaperSheetState();
}

class _PaperSheetState extends ConsumerState<PaperSheet> {
  var _busy = false;

  Future<void> _photo() async {
    final phone = ref.read(phoneToolsProvider), allowed = await phone.allow(PhonePermission.camera);
    if (allowed) return _add(phone.takePhoto());
    if (mounted) context.toast(context.words.pharmacyCameraOff, kind: ToastKind.failed);
  }

  Future<void> _add(Future<PickedFile?> picking) async {
    final file = await picking;
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(papersProvider.notifier).add(file);
      if (mounted) context.closeSheet(true);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'file_too_big' => context.words.pharmacyFileBig,
          'file_type_not_accepted' => context.words.pharmacyFileKind,
          _ => null,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, phone = ref.read(phoneToolsProvider);
    return EmdSheet(
      title: w.pharmacyPaper,
      sub: w.pharmacyPaperFor(widget.names),
      children: [
        if (_busy)
          EmdWait(w.pharmacyUploading, center: true)
        else
          EmdKeys.big([
            KeyItem(w.pharmacyTakePhoto, obj: Obj.camera, onPressed: _photo),
            KeyItem(w.pharmacyPicture, obj: Obj.report, onPressed: () => _add(phone.choosePhoto())),
            KeyItem(w.pharmacyFile, obj: Obj.upload, onPressed: () => _add(phone.chooseFile())),
          ]),
        const Gap(),
        Words.small(w.pharmacyPaperWho, center: true),
      ],
    );
  }
}
