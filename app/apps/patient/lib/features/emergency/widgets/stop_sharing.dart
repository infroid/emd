import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Ends a shared position now. What was seen before cannot be taken back.
class StopSharing extends ConsumerStatefulWidget {
  const StopSharing(this.id, {super.key, this.onStopped});
  final String id;
  final VoidCallback? onStopped;

  @override
  ConsumerState<StopSharing> createState() => _StopSharingState();
}

class _StopSharingState extends ConsumerState<StopSharing> {
  var _busy = false;

  Future<void> _stop() async {
    setState(() => _busy = true);
    try {
      await ref.read(emergencyRepository).endShare(widget.id);
      if (!mounted) return;
      context.toast(context.words.emergencyShareStopped, icon: EmdIcons.geoAlt);
      widget.onStopped?.call();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      EmdButton.danger(context.words.emergencyStopSharing, onPressed: _busy ? null : _stop);
}
