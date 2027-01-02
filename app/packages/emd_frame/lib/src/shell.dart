import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'go.dart';

/// Watches what lies on top, so that the bottom bar knows when to sink.
class TopWatcher extends NavigatorObserver {
  TopWatcher({this.onOpened});

  /// Called with the name of every page that opens, and not when somebody comes back to it.
  final ValueChanged<String>? onOpened;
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
    if (route case PageRoute(settings: RouteSettings(:final name?))) {
      SchedulerBinding.instance.addPostFrameCallback((_) => onOpened?.call(name));
    }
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

/// What stands on top of the bar at the side of a computer: what the app is for, in a picture and a word or two.
typedef RailTop = ({Obj obj, String Function(BuildContext context) name});

/// The pages, and over them the bottom bar. The bar belongs to the roots of the tabs: on any other page, and under a sheet, it sinks.
/// An app with a [rail] shows its places at the side instead, as soon as the window has the room, and there they stay on every page.
class EmdShell extends StatelessWidget {
  const EmdShell({super.key, required this.watcher, required this.tabs, required this.child, this.rail});
  final TopWatcher watcher;

  /// In the order of `EmdScreen.tab`. None: an app of one thing after the other, such as sign-in.
  final List<TabItem> Function(BuildContext context) tabs;
  final RailTop? rail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final items = tabs(context), top = rail;
    if (top == null) return items.isEmpty ? child : _withBar(items);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= WideScope.from;
        // the pages keep their place in the tree when the window changes, and with it what was typed
        return WideScope(
          wide: wide,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide && items.isNotEmpty)
                _LastTab(
                  watcher: watcher,
                  builder: (context, at, _) => EmdRail(
                    items: items,
                    at: at,
                    obj: top.obj,
                    name: top.name(context),
                    onChanged: (i) => _go(context, i),
                  ),
                ),
              Expanded(
                key: const ValueKey('pages'),
                child: wide || items.isEmpty ? _withBar(const []) : _withBar(items),
              ),
            ],
          ),
        );
      },
    );
  }

  static void _go(BuildContext context, int i) =>
      context.start(EmdRoutes.of(context).screens.firstWhere((s) => s.tab == i).name!);

  Widget _withBar(List<TabItem> items) => Stack(
    children: [
      Positioned.fill(child: child),
      if (items.isNotEmpty)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _LastTab(
            watcher: watcher,
            builder: (context, at, sunk) =>
                EmdTabBar(items: items, at: at, sunk: sunk, onChanged: (i) => _go(context, i)),
          ),
        ),
    ],
  );
}

/// Tells which tab is open. On a page that is none, and while the bar sinks, it is still the tab the person came from.
class _LastTab extends StatefulWidget {
  const _LastTab({required this.watcher, required this.builder});
  final TopWatcher watcher;
  final Widget Function(BuildContext context, int at, bool sunk) builder;

  @override
  State<_LastTab> createState() => _LastTabState();
}

class _LastTabState extends State<_LastTab> {
  int _at = 0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.watcher.top,
    builder: (context, top, _) {
      final at = EmdRoutes.of(context).byName[top.page]?.tab;
      return widget.builder(context, _at = at ?? _at, at == null || top.covered);
    },
  );
}
