import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../upload_controller.dart';

/// Where the new record comes from.
class PickPage extends ConsumerWidget {
  const PickPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, upload = ref.read(uploadProvider.notifier);
    return EmdPage(
      head: EmdHead(w.recordsAdd, leading: const BackKey()),
      children: [
        EmdDial.share(
          0,
          size: 220,
          label: w.recordsSayCamera,
          onPressed: upload.camera,
          children: [const EmdObject(Obj.camera, size: 104), DiscTitle(w.recordsCamera)],
        ),
        const Gap.slab(),
        EmdKeys.big(columns: 2, [
          KeyItem(w.recordsPhotos, obj: Obj.photo, onPressed: upload.photo),
          KeyItem(w.recordsFile, obj: Obj.pdf, onPressed: upload.file),
          KeyItem(w.recordsPlace, obj: Obj.hospital, say: w.recordsSayPlace, onPressed: upload.toPlaces),
          KeyItem(_healthApp(context), obj: Obj.watch, onPressed: () => _health(context, upload)),
        ]),
        const Gap.slab(),
        Words(w.recordsYouCheck, center: true),
        Words.small(w.recordsLimits, center: true),
      ],
    );
  }

  static String _healthApp(BuildContext context) => defaultTargetPlatform == TargetPlatform.iOS
      ? context.words.recordsAppleHealth
      : context.words.recordsHealthConnect;

  /// What the phone measured are readings: they come in and are shown where all readings are.
  Future<void> _health(BuildContext context, UploadNotifier upload) async {
    if (await upload.health() && context.mounted) context.open('track');
  }
}

/// The phone does not allow it: why it is asked for, and ways without it.
class BlockedPage extends ConsumerWidget {
  const BlockedPage(this.what, {super.key, required this.onBack});
  final PhonePermission what;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, camera = what == PhonePermission.camera, upload = ref.read(uploadProvider.notifier);
    return EmdPage(
      head: EmdHead(w.recordsAdd, leading: BackKey(onPressed: onBack)),
      children: [
        EmdMoment(
          camera ? w.recordsCameraOff : w.recordsHealthOff,
          small: true,
          obj: camera ? Obj.camera : Obj.watch,
          words: camera ? w.recordsCameraWhy : w.recordsHealthWhy,
          children: [
            EmdButton.secondary(w.recordsSettings, onPressed: ref.read(phoneToolsProvider).openPhoneSettings),
            EmdButton.quiet(FrameWords.of(context).tryAgain, onPressed: () => _again(context, ref)),
            if (camera)
              EmdButton.quiet(w.recordsPhotoInstead, onPressed: upload.photo)
            else
              EmdButton.quiet(w.recordsTypeInstead, onPressed: () => context.open('track')),
          ],
        ),
      ],
    );
  }

  Future<void> _again(BuildContext context, WidgetRef ref) async {
    final upload = ref.read(uploadProvider.notifier);
    if (what == PhonePermission.camera) {
      await upload.camera();
    } else if (await upload.health() && context.mounted) {
      return context.open('track');
    }
    if (context.mounted && ref.read(uploadProvider) is BlockedStep) {
      context.toast(context.words.recordsStillOff, kind: ToastKind.failed);
    }
  }
}
