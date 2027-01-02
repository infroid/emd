import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'connection_line.dart';
import 'frame_words.dart';
import 'go.dart';
import 'in_language.dart';
import 'preview/desk.dart';
import 'screens.dart';
import 'shell.dart';
import 'start.dart';

/// One app: its screens, its tabs and its words.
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
    this.rail,
    this.siblings = const [],
    this.stillWorks,
    this.onOpened,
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

  /// For an app that people also use on a computer: then its places stand at the side there.
  final RailTop? rail;

  /// The other apps of the preview, to switch between them on the desk.
  final List<PreviewApp> siblings;

  /// What the person can open without a connection, for a page that needs one.
  final WidgetBuilder? stillWorks;

  /// Called with the name of every page that the person opens.
  final ValueChanged<String>? onOpened;

  @override
  ConsumerState<EmdApp> createState() => _EmdAppState();
}

class _EmdAppState extends ConsumerState<EmdApp> {
  late final _watcher = TopWatcher(onOpened: (page) => mounted ? widget.onOpened?.call(page) : null);
  final _session = ValueNotifier<String?>(null);
  late final _byName = {for (final s in widget.screens) s.name!: s};

  late final _router = GoRouter(
    // the phone's own address belongs to the app that was opened first
    overridePlatformDefaultLocation: widget.first != null,
    initialLocation: widget.first ?? firstOf(widget.screens).path,
    refreshListenable: _session,
    // an old link, or the address of a screen that belongs to another app
    onException: (_, _, router) => router.go(firstOf(widget.screens).path),
    redirect: (context, state) {
      if (widget.signIn == null || ref.read(sessionProvider) != null) return null;
      final here = _screenAt(state.uri);
      return here == null || here.open ? null : _byName[widget.signIn!]!.path;
    },
    routes: [
      ShellRoute(
        observers: [_watcher],
        builder: (context, state, child) => EmdShell(
          watcher: _watcher,
          tabs: widget.tabs,
          rail: widget.rail,
          child: PageNotice(line: const ConnectionLine(), child: child),
        ),
        routes: widget.screens,
      ),
    ],
  );

  EmdScreen? _screenAt(Uri uri) => widget.screens.where((s) => s.fits(uri.path)).firstOrNull;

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
    final edges = ref.watch(phoneSettingsProvider.select((s) => s.clearEdges));
    return EmdRoutes(
      screens: widget.screens,
      stillWorks: widget.stillWorks,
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
          clearEdges: edges,
          child: InLanguage(
            words: widget.words,
            child: Desk(
              router: _router,
              screens: widget.screens,
              computer: widget.rail != null,
              siblings: widget.siblings,
              child: TouchOrigin(
                child: EmdToasts(child: _PhoneSpeaks(child: child!)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Says once why the person is signed out, and in the mock what a real phone would do now.
class _PhoneSpeaks extends ConsumerStatefulWidget {
  const _PhoneSpeaks({required this.child});
  final Widget child;

  @override
  ConsumerState<_PhoneSpeaks> createState() => _PhoneSpeaksState();
}

class _PhoneSpeaksState extends ConsumerState<_PhoneSpeaks> {
  late final _notes = switch (ref.read(phoneToolsProvider)) {
    PretendPhone(:final notes) => notes,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _notes?.addListener(_sayNote);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final farewell = mounted ? ref.read(farewellProvider) : null;
      if (farewell == null) return;
      context.toast(farewell.say ?? FrameWords.of(context).sessionEnded);
      ref.read(farewellProvider.notifier).set(null);
    });
  }

  @override
  void dispose() {
    _notes?.removeListener(_sayNote);
    super.dispose();
  }

  void _sayNote() {
    if (_notes?.value case final note?) context.toast(note, kind: ToastKind.news);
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
