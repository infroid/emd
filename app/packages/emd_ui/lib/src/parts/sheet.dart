import 'package:flutter/widgets.dart';

import '../layout/page.dart';
import '../motion/sheet_route.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import 'words.dart';

/// What lies in a sheet: a title, one line, a middle that scrolls if it is long, and buttons that stay in reach.
/// Open it with [showEmdSheet]. A sheet asks one thing.
class EmdSheet extends StatelessWidget {
  const EmdSheet({super.key, required this.title, this.sub, this.children = const [], this.foot = const [], this.lang});
  final String title;
  final String? sub;
  final List<Widget> children;

  /// One to three buttons, one under the other. Put two in `EmdButtons` for side by side.
  final List<Widget> foot;
  final String? lang;

  /// The part of the sheet that hangs below the edge, so that it can bounce.
  static const _below = 60.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c, media = MediaQuery.of(context), side = context.side, keys = media.viewInsets.bottom;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Transform.translate(
        offset: const Offset(0, _below),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * .92 + _below, minWidth: double.infinity),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(38)),
              border: context.outlined ? Border.all(color: c.edge, width: 1.5) : null,
              boxShadow: [BoxShadow(color: c.shade, offset: const Offset(0, -10), blurRadius: 40)],
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: _below + (keys > 0 ? keys + 12 : 14 + context.safeBottom)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Handle(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: Words.title(title, lang: lang),
                  ),
                  if (sub != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(side, 6, side, 0),
                      child: Words(sub!, tone: Tone.muted, lang: lang),
                    ),
                  if (children.isNotEmpty) Flexible(child: _middle(context, side)),
                  if (foot.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(side, children.isEmpty ? 24 : 4, side, 0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: foot),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _middle(BuildContext context, double side) => Stack(
    children: [
      SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(side, EmdSpace.gap, side, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
      const Positioned(left: 0, right: 0, top: 0, height: 14, child: EmdFade()),
      const Positioned(left: 0, right: 0, bottom: 0, height: 20, child: EmdFade(up: true)),
    ],
  );
}

/// Pull it down, or tap it, to close the sheet. With a keyboard it is Escape.
class _Handle extends StatefulWidget {
  const _Handle();

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> with SingleTickerProviderStateMixin {
  late final _back = AnimationController(vsync: this, duration: EmdMotion.move);
  EmdSheetRoute<dynamic>? get _route => ModalRoute.of(context) as EmdSheetRoute<dynamic>?;

  void _close() {
    if (_route?.canDismiss ?? false) Navigator.maybePop(context).then((_) => mounted ? _rise() : null);
  }

  /// Still here: it was not pulled far, or the sheet had a reason to stay.
  void _rise() {
    final route = _route;
    if (route == null || !route.isActive || route.pulled.value == 0) return;
    final from = route.pulled.value;
    void step() => route.pulled.value = from * (1 - EmdMotion.spring.transform(_back.value));
    _back.addListener(step);
    _back.forward(from: 0).whenCompleteOrCancel(() => _back.removeListener(step));
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _close,
      onVerticalDragUpdate: (d) {
        final pulled = _route?.pulled;
        if (pulled != null) pulled.value = (pulled.value + d.delta.dy).clamp(0, 2000);
      },
      onVerticalDragEnd: (d) => (_route?.pulled.value ?? 0) > 80 || (d.primaryVelocity ?? 0) > 700 ? _close() : _rise(),
      onVerticalDragCancel: _rise,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
        child: Center(
          child: Container(
            width: 44,
            height: 6,
            decoration: BoxDecoration(color: Color.lerp(c.well, c.edge, .45), borderRadius: BorderRadius.circular(9)),
          ),
        ),
      ),
    );
  }
}
