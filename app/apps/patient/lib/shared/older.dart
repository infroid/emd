import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// Loads the next part of a long list. Stands under the list while there is more.
class Older extends StatefulWidget {
  const Older(this.onMore, {super.key, this.words});
  final Future<void> Function() onMore;

  /// Left out: "Older".
  final String? words;

  @override
  State<Older> createState() => _OlderState();
}

class _OlderState extends State<Older> {
  var _busy = false;

  Future<void> _more() async {
    setState(() => _busy = true);
    try {
      await widget.onMore();
    } on Object catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => _busy
      ? EmdWait(FrameWords.of(context).loading)
      : EmdButton.quiet(widget.words ?? context.words.older, onPressed: _more);
}
