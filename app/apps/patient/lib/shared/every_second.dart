import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Builds again every second, for a time that runs down. [builder] gets the time of the app's clock.
class EverySecond extends ConsumerStatefulWidget {
  const EverySecond(this.builder, {super.key});
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<EverySecond> createState() => _EverySecondState();
}

class _EverySecondState extends ConsumerState<EverySecond> {
  late final Timer _beat;

  @override
  void initState() {
    super.initState();
    _beat = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _beat.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, ref.read(clockProvider).now());
}

/// Whole seconds until [then], 0 once it has passed.
int secondsUntil(DateTime then, DateTime now) {
  final left = then.difference(now);
  return left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
}

/// 581 seconds are "9:41".
String runningTime(int seconds) => '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
