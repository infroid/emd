import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'go.dart';

/// Watches what lies on top, so that the bottom bar knows when to sink.
class TopWatcher extends NavigatorObserver {
  final _routes = <Route<dynamic>>[];

  /// The name of the page on top, and whether a sheet lies over it.
  final top = ValueNotifier<({String? page, bool covered})>((page: null, covered: false));

  void _tell() {
    final now = (
      page: _routes.lastWhere((r) => r is PageRoute, orElse: () => _none).settings.name,
      covered: _routes.lastOrNull is EmdSheetRoute,
    );
    // routes change while the tree is being built
    SchedulerBinding.instance.addPostFrameCallback((_) => top.value = now);
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  static final _none = PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox());

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // what `start` puts in place of the old pages comes in below routes that are on their way out
    _routes.add(route);
    _tell();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _gone(route);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _gone(route);
  void _gone(Route<dynamic> route) {
    _routes.remove(route);
    _tell();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = _routes.indexWhere((r) => r == oldRoute);
    if (newRoute != null) i < 0 ? _routes.add(newRoute) : _routes[i] = newRoute;
    _tell();
  }
}

/// The pages, and over them the bottom bar. The bar belongs to the roots of the tabs: on any other page, and under a sheet, it sinks.
class EmdShell extends StatelessWidget {
  const EmdShell({super.key, required this.watcher, required this.tabs, required this.child});
  final TopWatcher watcher;

  /// In the order of `EmdScreen.tab`.
  final List<TabItem> Function(BuildContext context) tabs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screens = EmdRoutes.of(context), items = tabs(context);
    return TabBarRoom(
      room: 0,
      child: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ValueListenableBuilder(
              valueListenable: watcher.top,
              builder: (context, top, _) {
                final at = screens.byName[top.page]?.tab;
                return _LastTab(
                  at: at,
                  builder: (context, last) => EmdTabBar(
                    items: items,
                    at: last,
                    sunk: at == null || top.covered,
                    onChanged: (i) => context.start(screens.screens.firstWhere((s) => s.tab == i).name!),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// While the bar sinks it still shows the tab it was on.
class _LastTab extends StatefulWidget {
  const _LastTab({required this.at, required this.builder});
  final int? at;
  final Widget Function(BuildContext context, int at) builder;

  @override
  State<_LastTab> createState() => _LastTabState();
}

class _LastTabState extends State<_LastTab> {
  int _at = 0;

  @override
  Widget build(BuildContext context) => widget.builder(context, _at = widget.at ?? _at);
}
