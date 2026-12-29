import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

enum _From { camera, photos, files }

/// Asks for a photo or a file, to send with a claim, a message or a complaint. Null: the person changed their mind, or the camera is
/// off. Nothing is sent here.
Future<PickedFile?> pickFile(BuildContext context, WidgetRef ref) async {
  final from = await context.sheet<_From>((_) => const _FromSheet()), tools = ref.read(phoneToolsProvider);
  switch (from) {
    case null:
      return null;
    case _From.photos:
      return tools.choosePhoto();
    case _From.files:
      return tools.chooseFile();
    case _From.camera:
      if (await tools.allow(PhonePermission.camera)) return tools.takePhoto();
      if (context.mounted) {
        context.toast(
          context.words.fileNoCamera,
          kind: ToastKind.failed,
          action: context.words.fileSettings,
          onAction: () => unawaited(tools.openPhoneSettings()),
        );
      }
      return null;
  }
}

class _FromSheet extends StatelessWidget {
  const _FromSheet();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.fileAdd,
      sub: w.fileKinds,
      children: [
        for (final (from, obj, words) in [
          (_From.camera, Obj.camera, w.fileTakePhoto),
          (_From.photos, Obj.photo, w.fileChoosePhoto),
          (_From.files, Obj.pdf, w.fileChooseFile),
        ])
          EmdRow(words, obj: obj, onPressed: () => context.closeSheet(from)),
      ],
    );
  }
}

/// A chosen file that is not sent yet, with a key to take it away again.
class PickedRow extends StatelessWidget {
  const PickedRow(this.file, {super.key, required this.onRemove});
  final PickedFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => EmdRow(
    file.name,
    sub: context.say.size(file.bytes.length),
    obj: file.mime.startsWith('image/') ? Obj.photo : Obj.pdf,
    end: EmdKey(EmdIcons.xLg, kind: KeyKind.flat, label: context.words.fileRemove(file.name), onPressed: onRemove),
  );
}

/// The codes `uploadCareFile` refuses a file with, and the ones that say a file is gone.
const fileRefusals = {'file_too_large', 'file_type_not_allowed', 'file_unreadable', 'file_not_found'};

/// A file that went along with a message or a claim, by its name.
class SentFile extends StatelessWidget {
  const SentFile(this.file, {super.key});
  final FileRef file;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: EmdSpace.s,
    children: [
      EmdObject(file.mime.startsWith('image/') ? Obj.photo : Obj.pdf),
      Flexible(child: Words(file.name)),
    ],
  );
}
