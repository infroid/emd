import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a check-in stands.
sealed class Scan {
  const Scan();
}

/// The camera looks for a code.
class ScanLooking extends Scan {
  const ScanLooking();
}

/// The person did not allow the camera.
class ScanNoCamera extends Scan {
  const ScanNoCamera();
}

/// A counter. It has got nothing yet.
class ScanFound extends Scan {
  const ScanFound(this.counter);
  final AbhaCounter counter;
}

class ScanSharing extends Scan {
  const ScanSharing(this.counter);
  final AbhaCounter counter;
}

/// It did not work. With a [found] counter only the sharing failed, and the same request can be sent once more.
class ScanFailed extends Scan {
  const ScanFailed(this.failure, {this.found});
  final Failure failure;
  final ScanFound? found;
}

class ScanShared extends Scan {
  const ScanShared(this.token);
  final AbhaCounterToken token;
}

final scanProvider = NotifierProvider.autoDispose<ScanNotifier, Scan>(ScanNotifier.new);

class ScanNotifier extends Notifier<Scan> {
  /// The pretend camera reads at once, so nobody would see the page.
  static const _pretendTime = Duration(seconds: 2);

  /// One for the whole visit: sharing again after no answer came never takes a second token.
  final _key = newKey();
  Timer? _timer;

  @override
  Scan build() {
    ref.onDispose(() => _timer?.cancel());
    look();
    return const ScanLooking();
  }

  void again() {
    state = const ScanLooking();
    look();
  }

  void look() => _timer = Timer(usesMock ? _pretendTime : Duration.zero, () => unawaited(_look()));

  Future<void> _look() async {
    final phone = ref.read(phoneToolsProvider);
    if (!await phone.allow(PhonePermission.camera)) return _to(const ScanNoCamera());
    final code = await phone.scanCode();
    if (code == null || !ref.mounted) return;
    final found = abhaCounterProvider(code), kept = ref.listen(found, (_, _) {});
    try {
      _to(ScanFound(await ref.read(found.future)));
    } on Failure catch (e) {
      _to(ScanFailed(e));
    } finally {
      kept.close();
    }
  }

  Future<void> share(ScanFound found) async {
    _to(ScanSharing(found.counter));
    try {
      _to(ScanShared(await ref.read(abhaRepository).shareAtCounter(found.counter, key: _key)));
    } on Failure catch (e) {
      _to(ScanFailed(e, found: found));
    }
  }

  void _to(Scan scan) {
    if (ref.mounted) state = scan;
  }
}
