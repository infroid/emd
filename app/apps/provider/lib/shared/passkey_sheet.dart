import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

extension AskPasskey on BuildContext {
  /// Face, fingerprint or code before something that a borrowed phone must not do. True: it was them.
  Future<bool> askPasskey() async => await sheet<bool>((_) => const _PasskeySheet()) ?? false;
}

class _PasskeySheet extends ConsumerWidget {
  const _PasskeySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.passkeyTitle,
      foot: [
        EmdButton(
          w.passkeyUse,
          icon: EmdIcons.fingerprint,
          onPressed: () async {
            final isThem = await ref.read(phoneToolsProvider).unlock();
            if (isThem && context.mounted) context.closeSheet(true);
          },
        ),
      ],
      children: const [Center(child: EmdObject(Obj.fingerprint, size: 92))],
    );
  }
}
