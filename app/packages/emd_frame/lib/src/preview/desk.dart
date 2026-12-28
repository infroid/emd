import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens.dart';
import 'panel.dart';

/// `--dart-define=EMD_PREVIEW=true` puts the app in a phone on a desk, with a panel beside it to switch the network, the look and the
/// screen. That needs a wide window: on a real phone the app has a ribbon that says it is a sample.
const isPreview = bool.fromEnvironment('EMD_PREVIEW');

/// Another app in the same preview: the one of the nurse, the one of the lab.
typedef PreviewApp = ({String name, bool chosen, VoidCallback open});

/// Whether the desk of the preview shows a computer instead of a phone.
final previewComputerProvider = NotifierProvider<PreviewComputer, bool>(PreviewComputer.new);

class PreviewComputer extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool on) => state = on;
}

class Desk extends ConsumerWidget {
  const Desk({
    super.key,
    required this.router,
    required this.screens,
    required this.child,
    this.computer = false,
    this.siblings = const [],
  });
  final GoRouter router;
  final List<EmdScreen> screens;

  /// The app also has a layout for a computer.
  final bool computer;
  final List<PreviewApp> siblings;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isPreview) return child;
    final panel = Panel(router: router, screens: screens, computer: computer, siblings: siblings);
    if (MediaQuery.sizeOf(context).shortestSide < 500) return _Ribbon(panel: panel, child: child);
    final wide = computer && ref.watch(previewComputerProvider);
    return ColoredBox(
      color: context.c.bg,
      child: Row(
        children: [
          SizedBox(width: 320, child: panel),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: FittedBox(
                child: _Device(
                  size: wide ? const Size(1280, 800) : const Size(390, 844),
                  corner: wide ? 24 : 44,
                  room: wide ? EdgeInsets.zero : const EdgeInsets.only(top: 44, bottom: 28),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// On a real phone: a ribbon in the corner. Holding it brings the panel over the app, a press on a screen in it closes it again.
class _Ribbon extends StatefulWidget {
  const _Ribbon({required this.panel, required this.child});
  final Widget panel, child;

  @override
  State<_Ribbon> createState() => _RibbonState();
}

class _RibbonState extends State<_Ribbon> {
  bool _open = false;

  void _set(bool open) => setState(() => _open = open);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Banner(
        message: 'SAMPLE',
        location: BannerLocation.topEnd,
        color: context.c.fg,
        textStyle: EmdType.tab.copyWith(color: context.c.bg),
        child: widget.child,
      ),
      if (!_open)
        Positioned(
          top: 0,
          right: 0,
          width: 64,
          height: 64,
          child: Semantics(
            label: 'Sample. Hold for the test panel',
            onLongPress: () => _set(true),
            // a tap still reaches the button below the ribbon
            child: GestureDetector(behavior: HitTestBehavior.translucent, onLongPress: () => _set(true)),
          ),
        ),
      if (_open)
        Positioned.fill(
          child: ColoredBox(
            color: context.c.bg,
            child: SafeArea(
              child: NotificationListener<PanelDone>(
                onNotification: (_) {
                  _set(false);
                  return true;
                },
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: EmdKey(EmdIcons.xLg, label: 'Close the test panel', onPressed: () => _set(false)),
                    ),
                    Expanded(child: widget.panel),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Device extends StatelessWidget {
  const _Device({required this.size, required this.corner, required this.room, required this.child});
  final Size size;
  final double corner;

  /// What the clock above and the home line below take.
  final EdgeInsets room;
  final Widget child;

  @override
  Widget build(BuildContext context) => Relief(
    up: true,
    e: 12,
    shape: ReliefShape.round(corner + 12),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(corner),
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size, padding: room, viewPadding: room),
            child: EmdTheme(
              brightness: context.c.brightness,
              clearEdges: EmdScope.of(context).clearEdges,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}
