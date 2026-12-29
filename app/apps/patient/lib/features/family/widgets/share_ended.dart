import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../family_words.dart';

/// The other person stopped sharing, or its time ran out.
class ShareEnded extends StatelessWidget {
  const ShareEnded({super.key});

  @override
  Widget build(BuildContext context) => EmdEmpty(
    context.words.familyShareEnded,
    obj: Obj.lock,
    words: context.words.familyShareEndedWhy,
    action: context.words.familyBack,
    onAction: context.toOwnProfile,
  );
}
