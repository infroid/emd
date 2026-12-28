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
    Widget Function(ScreenParams params) screen, {
    this.tab,
    this.open = false,
    this.sample = const {},
  }) : super(
         name: name,
         path: path,
         pageBuilder: (context, state) => RidgePage<Object?>(
           key: state.pageKey,
           name: name,
           arguments: {...state.pathParameters, ...state.uri.queryParameters},
           child: PageFaults(
             child: tab == null
                 ? screen(ScreenParams(state))
                 : _TabRoot(first: tab == 0, child: screen(ScreenParams(state))),
           ),
         ),
       );

  /// The place in the bottom bar this screen is the root of.
  final int? tab;

  /// Works without being signed in.
  final bool open;

  /// What to open it with when nothing is given: in the preview and in the test that opens every screen.
  final Map<String, String> sample;

  /// The names in the address, such as `id`.
  late final Set<String> inPath = {for (final m in RegExp(r':(\w+)').allMatches(path)) m.group(1)!};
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
    child: TabBarRoom(room: EmdSpace.tabBar + context.safeBottom, child: child),
  );
}
