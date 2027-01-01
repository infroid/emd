import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'go.dart';
import 'page_faults.dart';

/// One screen of an app. [name] is its id in `mockup/neu`, [path] its address, with `:id` for what it is about.
class EmdScreen extends GoRoute {
  EmdScreen(
    String name,
    String path,
    this.screen, {
    this.tab,
    this.open = false,
    this.wide = false,
    this.sample = const {},
  }) : super(
         name: name,
         path: path,
         pageBuilder: (context, state) => RidgePage<Object?>(
           key: state.pageKey,
           name: name,
           arguments: {...state.pathParameters, ...state.uri.queryParameters},
           child: PageFaults(
             child: _Fitted(wide: wide, tab: tab, child: screen(ScreenParams(state))),
           ),
         ),
       );
  final Widget Function(ScreenParams params) screen;

  /// The place in the bottom bar this screen is the root of.
  final int? tab;

  /// Works without being signed in.
  final bool open;

  /// It fills the window of a computer by itself. Any other screen stands there as a column in the middle.
  final bool wide;

  /// What to open it with when nothing is given: in the preview and in the test that opens every screen.
  final Map<String, String> sample;

  /// The names in the address, such as `id`.
  late final Set<String> inPath = {for (final m in RegExp(r':(\w+)').allMatches(path)) m.group(1)!};

  /// Whether an address is one of this screen.
  bool fits(String address) => RegExp('^${path.replaceAll(RegExp(r':\w+'), '[^/]+')}\$').hasMatch(address);

  /// The same screen at another place in the bottom bar, for an app that shares it with another one.
  EmdScreen onTab(int? tab) => EmdScreen(name!, path, screen, tab: tab, open: open, wide: wide, sample: sample);
}

/// What a screen was opened with.
class ScreenParams {
  ScreenParams(GoRouterState state) : _all = {...state.pathParameters, ...state.uri.queryParameters};
  final Map<String, String> _all;

  String get id => _all['id']!;
  String? operator [](String name) => _all[name];

  /// A list travels as `a,b,c`.
  List<String> list(String name) => _all[name]?.split(',').where((s) => s.isNotEmpty).toList() ?? const [];
  bool has(String name) => _all[name] == 'true';
}

class _Fitted extends StatelessWidget {
  const _Fitted({required this.wide, required this.tab, required this.child});
  final bool wide;
  final int? tab;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = wide && context.wide ? child : FitColumn(child: child);
    return tab == null ? page : _TabRoot(first: tab == 0, child: page);
  }
}

/// The end of the page scrolls clear of the bottom bar, and the phone's own Back on another tab goes to the first one before it leaves
/// the app.
class _TabRoot extends StatelessWidget {
  const _TabRoot({required this.first, required this.child});
  final bool first;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: first,
    onPopInvokedWithResult: (popped, _) => popped ? null : context.start(EmdRoutes.of(context).home),
    child: TabBarRoom(room: _hasBar(context) ? EmdSpace.tabBar + context.safeBottom : 0, child: child),
  );

  /// A computer has its places at the side, and one place alone needs no bar, such as the door before anybody has signed in.
  static bool _hasBar(BuildContext context) =>
      !context.wide && EmdRoutes.of(context).screens.where((s) => s.tab != null).length > 1;
}
