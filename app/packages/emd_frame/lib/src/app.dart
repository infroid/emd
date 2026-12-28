import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'frame_words.dart';
import 'go.dart';
import 'preview/desk.dart';
import 'screens.dart';
import 'shell.dart';
import 'start.dart';

/// One of the two apps: its screens, its tabs and its words.
class EmdApp extends ConsumerStatefulWidget {
  const EmdApp({
    super.key,
    required this.title,
    required this.screens,
    required this.tabs,
    required this.words,
    required this.delegates,
    required this.locales,
    this.signIn,
    this.first,
  });
  final String title;
  final List<EmdScreen> screens;
  final List<TabItem> Function(BuildContext context) tabs;
  final FrameWords Function(BuildContext context) words;
  final List<LocalizationsDelegate<dynamic>> delegates;
  final List<Locale> locales;

  /// The screen for a person who is not signed in. Null while an app has no sign-in of its own.
  final String? signIn;

  /// The address to begin with. Left out: the first tab.
  final String? first;

  @override
  ConsumerState<EmdApp> createState() => _EmdAppState();
}

class _EmdAppState extends ConsumerState<EmdApp> {
  final _watcher = TopWatcher();
  final _session = ValueNotifier<String?>(null);
  late final _byName = {for (final s in widget.screens) s.name!: s};

  late final _router = GoRouter(
    initialLocation: widget.first ?? widget.screens.firstWhere((s) => s.tab == 0).path,
    refreshListenable: _session,
    redirect: (context, state) {
      if (widget.signIn == null || ref.read(sessionProvider) != null) return null;
      final here = _screenAt(state.uri);
      return here == null || here.open ? null : _byName[widget.signIn!]!.path;
    },
    routes: [
      ShellRoute(
        observers: [_watcher],
        builder: (context, state, child) => EmdShell(watcher: _watcher, tabs: widget.tabs, child: child),
        routes: widget.screens,
      ),
    ],
  );

  EmdScreen? _screenAt(Uri uri) {
    for (final s in widget.screens) {
      final pattern = RegExp('^${s.path.replaceAll(RegExp(r':\w+'), '[^/]+')}\$');
      if (pattern.hasMatch(uri.path)) return s;
    }
    return null;
  }

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionProvider, (_, token) => _session.value = token);
    final look = ref.watch(phoneSettingsProvider.select((s) => s.look));
    return EmdRoutes(
      screens: widget.screens,
      child: WidgetsApp.router(
        title: widget.title,
        debugShowCheckedModeBanner: false,
        color: EmdColors.day.action,
        routerConfig: _router,
        locale: ref.watch(languageProvider),
        localizationsDelegates: widget.delegates,
        supportedLocales: widget.locales,
        builder: (context, child) => EmdTheme(
          brightness: switch (look) {
            LookChoice.light => Brightness.light,
            LookChoice.dark => Brightness.dark,
            LookChoice.system => MediaQuery.platformBrightnessOf(context),
          },
          child: _WithWords(
            words: widget.words,
            child: Desk(
              router: _router,
              screens: widget.screens,
              child: TouchOrigin(
                child: EmdToasts(child: _SaysFarewell(child: child!)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Says once why the person is signed out.
class _SaysFarewell extends ConsumerStatefulWidget {
  const _SaysFarewell({required this.child});
  final Widget child;

  @override
  ConsumerState<_SaysFarewell> createState() => _SaysFarewellState();
}

class _SaysFarewellState extends ConsumerState<_SaysFarewell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final farewell = mounted ? ref.read(farewellProvider) : null;
      if (farewell == null) return;
      context.toast(farewell.say ?? FrameWords.of(context).sessionEnded);
      ref.read(farewellProvider.notifier).set(null);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The language of the app. Null: the one of the phone.
final languageProvider = NotifierProvider<LanguageChoice, Locale?>(LanguageChoice.new);

class LanguageChoice extends Notifier<Locale?> {
  @override
  Locale? build() => null;
  void set(String language) => state = Locale(language);
}

/// The words of the frame and the way to write a day, for everything below.
class _WithWords extends ConsumerWidget {
  const _WithWords({required this.words, required this.child});
  final FrameWords Function(BuildContext context) words;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // a new day changes what "today" means
    ref.watch(nowProvider.select((now) => now.indiaDay));
    final w = words(context);
    return FrameWordsScope(
      words: w,
      say: Say(
        locale: Localizations.localeOf(context).languageCode,
        now: ref.read(clockProvider).now(),
        today: w.today,
        tomorrow: w.tomorrow,
        yesterday: w.yesterday,
      ),
      child: child,
    );
  }
}
