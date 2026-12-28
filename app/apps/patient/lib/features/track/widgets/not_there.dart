import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// An old link asked for something the app does not know.
class NotThere extends StatelessWidget {
  const NotThere({super.key});

  @override
  Widget build(BuildContext context) => EmdPage(
    head: EmdHead(context.words.trackTitle, leading: const BackKey()),
    children: [
      EmdEmpty(
        context.words.trackNotThere,
        obj: Obj.heartmonitor,
        action: context.words.trackTitle,
        onAction: () => context.swap('track'),
      ),
    ],
  );
}
