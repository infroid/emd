import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../screens.dart';
import 'panel.dart';

/// `--dart-define=EMD_PREVIEW=true` puts the app in a phone on a desk, with a panel beside it to switch the network, the look and the
/// screen. That needs a wide window: on a real phone the app has a ribbon that says it is a sample.
const isPreview = bool.fromEnvironment('EMD_PREVIEW');

class Desk extends StatelessWidget {
  const Desk({super.key, required this.router, required this.screens, required this.child});
  final GoRouter router;
  final List<EmdScreen> screens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!isPreview) return child;
    if (media.size.shortestSide < 500) {
      return Banner(
        message: 'SAMPLE',
        location: BannerLocation.topEnd,
        color: context.c.fg,
        textStyle: EmdType.tab.copyWith(color: context.c.bg),
        child: child,
      );
    }
    const phone = Size(390, 844);
    return ColoredBox(
      color: context.c.bg,
      child: Row(
        children: [
          SizedBox(
            width: 340,
            child: Panel(router: router, screens: screens),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: FittedBox(
                child: Relief(
                  up: true,
                  e: 12,
                  shape: const ReliefShape.round(56),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(44),
                      child: SizedBox.fromSize(
                        size: phone,
                        child: MediaQuery(
                          data: media.copyWith(
                            size: phone,
                            padding: const EdgeInsets.only(top: 44, bottom: 28),
                            viewPadding: const EdgeInsets.only(top: 44, bottom: 28),
                          ),
                          child: EmdTheme(
                            brightness: context.c.brightness,
                            clearEdges: EmdScope.of(context).clearEdges,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
