import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'screens.dart';

/// All screens of the app, for whoever needs to look one up.
class EmdRoutes extends InheritedWidget {
  EmdRoutes({super.key, required this.screens, this.stillWorks, required super.child})
    : byName = {for (final s in screens) s.name!: s};
  final List<EmdScreen> screens;
  final Map<String, EmdScreen> byName;

  /// What the person can open without a connection, for a page that needs one.
  final WidgetBuilder? stillWorks;

  /// The first tab.
  String get home => firstOf(screens).name!;

  static EmdRoutes of(BuildContext context) => context.getInheritedWidgetOfExactType<EmdRoutes>()!;

  @override
  bool updateShouldNotify(EmdRoutes old) => false;
}

/// Where an app begins: its first tab, or its first screen when it has no tabs.
EmdScreen firstOf(List<EmdScreen> screens) => screens.firstWhere((s) => s.tab == 0, orElse: () => screens.first);

/// How a screen goes to another one: by its name, never by importing it.
extension Go on BuildContext {
  /// Opens a screen on top of this one. Back returns here.
  void open(String name, [Map<String, String> params = const {}]) => unawaited(openFor<Object?>(name, params));

  /// Opens a screen that answers with something when it closes.
  Future<T?> openFor<T>(String name, [Map<String, String> params = const {}]) {
    final (path, query) = _split(name, params);
    return pushNamed<T>(name, pathParameters: path, queryParameters: query);
  }

  /// Opens a screen in the place of this one: Back skips this one. For the next step of something that cannot be undone.
  void swap(String name, [Map<String, String> params = const {}]) {
    final (path, query) = _split(name, params);
    pushReplacementNamed(name, pathParameters: path, queryParameters: query);
  }

  /// Starts anew with this screen: nothing lies below it. For a tab, and for the end of a flow.
  void start(String name, [Map<String, String> params = const {}]) {
    final (path, query) = _split(name, params);
    goNamed(name, pathParameters: path, queryParameters: query);
  }

  /// Back to where the person came from, or to the first tab when there is nothing below.
  void back<T>([T? answer]) => canPop() ? pop(answer) : start(EmdRoutes.of(this).home);

  /// Is this screen still open below?
  bool isOpen(String name) =>
      GoRouter.of(this).routerDelegate.currentConfiguration.matches.expand(_names).contains(name);

  /// Back down to a screen that is still open below. Answers false, and does nothing, when it is not.
  bool backTo(String name) {
    if (!isOpen(name)) return false;
    Navigator.of(this).popUntil((route) => route.settings.name == name);
    return true;
  }

  static Iterable<String> _names(RouteMatchBase match) => switch (match) {
    ShellRouteMatch(:final matches) => matches.expand(_names),
    RouteMatchBase(route: GoRoute(:final name?)) => [name],
    _ => const [],
  };

  (Map<String, String>, Map<String, String>) _split(String name, Map<String, String> params) {
    final screen = EmdRoutes.of(this).byName[name];
    assert(screen != null, 'No screen is called $name.');
    return (
      {
        for (final MapEntry(:key, :value) in params.entries)
          if (screen!.inPath.contains(key)) key: value,
      },
      {
        for (final MapEntry(:key, :value) in params.entries)
          if (!screen!.inPath.contains(key)) key: value,
      },
    );
  }
}
