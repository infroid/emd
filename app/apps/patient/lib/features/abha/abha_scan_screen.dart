import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'scan_controller.dart';
import 'widgets/counter_token.dart';
import 'widgets/scan_views.dart';
import 'widgets/share_sheet.dart';
import 'widgets/with_abha.dart';

/// Check in at a counter: scan its code, see what it would get, share that, and wait for the token.
class AbhaScanScreen extends ConsumerStatefulWidget {
  const AbhaScanScreen({super.key});

  @override
  ConsumerState<AbhaScanScreen> createState() => _AbhaScanScreenState();
}

class _AbhaScanScreenState extends ConsumerState<AbhaScanScreen> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(scanProvider, (_, scan) {
      if (scan is ScanFound) _ask(scan);
    });
  }

  /// Nothing is shared before the person says so here.
  Future<void> _ask(ScanFound found) async {
    final yes = await context.sheet<bool>((_) => ShareSheet(found.counter)) ?? false;
    if (!mounted) return;
    if (!yes) return context.back<void>();
    await ref.read(scanProvider.notifier).share(found);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, scan = ref.watch(scanProvider);
    if (scan is ScanShared) return CounterTokenPage(scan.token);
    return EmdNight(
      child: Builder(
        builder: (context) => EmdPage(
          head: EmdHead(
            w.abhaScanTitle,
            sub: w.abhaScanSub,
            leading: const BackKey(close: true),
            trailing: [if (scan is ScanLooking || scan is ScanFound) const LightKey()],
          ),
          children: [
            WithAbha(
              (_, _) => switch (scan) {
                ScanNoCamera() => const NoCamera(),
                ScanFailed() => ScanAgain(scan),
                ScanSharing(:final counter) => SharingNow(counter.facilityName),
                _ => const Looking(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
