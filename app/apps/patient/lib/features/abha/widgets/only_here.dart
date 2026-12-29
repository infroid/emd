import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// For what must end as soon as the person leaves this page: a number that is shown, a bright screen.
mixin OnlyHere<T extends StatefulWidget> on State<T> {
  /// Another page or a sheet lies on this one. It is called while widgets are built.
  void left();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!(ModalRoute.isCurrentOf(context) ?? true)) left();
  }
}

/// Numbers stay hidden until the person asks, and are hidden again once they leave the page.
class HiddenNumbers extends StatefulWidget {
  const HiddenNumbers(this.builder, {super.key});
  final Widget Function(BuildContext context, bool shown, VoidCallback flip) builder;

  @override
  State<HiddenNumbers> createState() => _HiddenNumbersState();
}

class _HiddenNumbersState extends State<HiddenNumbers> with OnlyHere {
  var _shown = false;

  @override
  void left() => _shown = false;

  @override
  Widget build(BuildContext context) => widget.builder(context, _shown, () => setState(() => _shown = !_shown));
}

/// The key that shows a number and hides it again.
class ShowNumber extends StatelessWidget {
  const ShowNumber({super.key, required this.shown, this.many = false, required this.onPressed});
  final bool shown;

  /// More than one number at once.
  final bool many;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => EmdButton.quiet(
    shown ? context.words.abhaHideNumber(many ? 2 : 1) : context.words.abhaShowNumber(many ? 2 : 1),
    icon: shown ? EmdIcons.eyeSlash : EmdIcons.eye,
    onPressed: onPressed,
  );
}

/// Makes the screen as bright as it goes, for the scanner of a counter. It ends with the page.
class BrightScreen extends ConsumerStatefulWidget {
  const BrightScreen(this.builder, {super.key});
  final Widget Function(BuildContext context, bool bright, VoidCallback flip) builder;

  @override
  ConsumerState<BrightScreen> createState() => _BrightScreenState();
}

class _BrightScreenState extends ConsumerState<BrightScreen> with OnlyHere {
  late final _phone = ref.read(phoneToolsProvider);
  var _bright = false;

  @override
  void left() {
    if (!_bright) return;
    _bright = false;
    // the phone may answer with a message, and nothing can show one while widgets are built
    scheduleMicrotask(() => unawaited(_phone.brighten(on: false)));
  }

  @override
  void dispose() {
    left();
    super.dispose();
  }

  void _flip() {
    setState(() => _bright = !_bright);
    unawaited(_phone.brighten(on: _bright));
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _bright, _flip);
}
