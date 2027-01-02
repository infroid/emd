import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../scan_controller.dart';
import 'with_abha.dart';

/// The view of the camera, and where such a code is found.
class Looking extends StatelessWidget {
  const Looking({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      children: [
        const Gap.group(),
        const Gap.group(),
        const Gap.group(),
        Center(
          child: EmdFinder(
            label: w.abhaScanView,
            // what the camera would see
            child: usesMock ? EmdQr('sample counter', size: 136, label: w.abhaScanView) : null,
          ),
        ),
        const Gap.group(),
        Words.title(w.abhaScanPoint, center: true),
      ],
    );
  }
}

/// The light of the camera, for a dark waiting room. It goes off with the page.
class LightKey extends ConsumerStatefulWidget {
  const LightKey({super.key});

  @override
  ConsumerState<LightKey> createState() => _LightKeyState();
}

class _LightKeyState extends ConsumerState<LightKey> {
  late final _phone = ref.read(phoneToolsProvider);
  var _on = false;

  @override
  void dispose() {
    // not in the middle of the frame that takes the page away: whoever listens to the phone may look up the page
    if (_on) unawaited(Future.microtask(() => _phone.light(on: false)));
    super.dispose();
  }

  void _flip() {
    setState(() => _on = !_on);
    unawaited(_phone.light(on: _on));
  }

  @override
  Widget build(BuildContext context) =>
      EmdKey(EmdIcons.lightningCharge, on: _on, label: context.words.abhaScanLight, onPressed: _flip);
}

class NoCamera extends ConsumerWidget {
  const NoCamera({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdNoPermission(
      w.fileNoCamera,
      icon: EmdIcons.camera,
      why: w.abhaScanNeedsCamera,
      settings: w.fileSettings,
      onSettings: () => unawaited(ref.read(phoneToolsProvider).openPhoneSettings()),
      manual: w.abhaScanShowCard,
      onManual: () => context.swap('abhaCard'),
    );
  }
}

/// On its way to the counter.
class SharingNow extends ConsumerWidget {
  const SharingNow(this.facility, {super.key});
  final String facility;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Column(
      children: [
        const Gap.group(),
        const Gap.group(),
        ProfileWay(facility, at: .5, label: w.abhaScanSaySharing(facility)),
        const Gap.group(),
        EmdWait(w.abhaScanGetting, center: true),
      ],
    );
  }
}

/// The ABHA profile between the person and the counter.
class ProfileWay extends ConsumerWidget {
  const ProfileWay(this.facility, {super.key, required this.at, required this.label});
  final String facility, label;
  final double at;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(abhaProvider).value?.account?.name ?? '';
    return EmdWay(
      at: at,
      ride: Obj.abha,
      label: label,
      from: WayEnd(context.words.consentYou, pic: pictureOf(me), initials: initialsOf(me)),
      to: WayEnd(facility, pic: Obj.hospital),
    );
  }
}

/// It did not work: what happened, that nothing was shared where that is certain, and one more try.
class ScanAgain extends ConsumerWidget {
  const ScanAgain(this.failed, {super.key});
  final ScanFailed failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, e = failed.failure, scan = ref.read(scanProvider.notifier), found = failed.found;
    if (e case Refused(code: 'abha_deactivated')) return const PausedNote();
    final code = e is Refused ? e.code : '';
    final (title, words) = switch (e) {
      Offline() => (w.abhaScanOffline, w.abhaScanNothing),
      TooSlow() when found != null => (w.abhaScanUnsure, w.abhaScanUnsureSub),
      Refused() when code == 'not_a_counter_code' => (w.abhaScanNotCounter, w.abhaScanWhere),
      Refused() when code == 'counter_closed' => (w.abhaScanClosed, w.abhaScanNothing),
      _ => (w.abhaScanFailed, found == null ? null : w.abhaScanNothing),
    };
    final same = found != null && e is! Refused;
    return EmdError(
      title,
      words: words,
      icon: e is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
      retry: same ? FrameWords.of(context).tryAgain : w.abhaScanAgain,
      onRetry: () => same ? unawaited(scan.share(found)) : scan.again(),
      back: w.abhaScanShowCard,
      onBack: () => context.swap('abhaCard'),
    );
  }
}
