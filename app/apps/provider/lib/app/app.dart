import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_words_en.dart';
import '../shared/open_replies.dart';
import '../shared/role.dart';
import 'roles.dart';
import 'words.dart';

/// The apps for staff. A build makes one of them ([StaffApp]) or all in one. Which screens it holds depends on the seat of the person, on
/// the address in the browser, or on the build: `--dart-define=EMD_ROLE=nurse` makes an app of the ward nurse alone.
class ProviderApp extends ConsumerStatefulWidget {
  const ProviderApp({super.key, this.app, this.role, this.first});

  /// Null: the one this build was made for, or all in one.
  final StaffApp? app;

  /// Null: as described above.
  final StaffRole? role;

  /// The address to begin with. Left out: the first place of the app.
  final String? first;

  @override
  ConsumerState<ProviderApp> createState() => _ProviderAppState();
}

class _ProviderAppState extends ConsumerState<ProviderApp> {
  static const _built = String.fromEnvironment('EMD_ROLE');

  late final _app = widget.app ?? StaffApp.built;
  late final _start = _whereToBegin();

  StaffRole _whereToBegin() {
    // somebody has just signed out
    if (ref.read(farewellProvider) != null) return StaffRole.door;
    return widget.role ??
        StaffRole.values.where((r) => r.name == _built).firstOrNull ??
        _here(roleAt(widget.first ?? WidgetsBinding.instance.platformDispatcher.defaultRouteName)) ??
        StaffRole.door;
  }

  /// An address of another app does not open in this one.
  StaffRole? _here(StaffRole? role) => _app == null || _app.roles.contains(role) ? role : null;

  /// Before sign-in there is no session. A page behind a code gets one from the pretend server, as if the code had been typed.
  static bool _isOpen(StaffRole role) => role == StaffRole.door;

  @override
  void initState() {
    super.initState();
    if (!usesMock || _isOpen(_start) || ref.read(sessionProvider) != null) return;
    // The seat of a sample person: the pretend server gets a session of its own.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mounted ? ref.read(sessionProvider.notifier).open('sample') : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider) ?? _start, app = roleApps[role]!, locked = ref.watch(lockedProvider);
    final screens = locked ? app.screens.where((s) => s.name == 'stPin').toList() : app.screens;
    if (usesMock && !_isOpen(role) && ref.watch(sessionProvider) == null) return const SizedBox.shrink();
    return RoleScope(
      role,
      app: _app,
      child: RepliesInBar(
        count: ref.watch(openRepliesProvider),
        child: EmdApp(
          key: ValueKey((role, locked)),
          title: _app == null ? 'EMD Clinic' : AppWordsEn().appName(_app.name),
          screens: screens,
          // the address it was opened with counts once, not after a PIN or another seat
          first: !locked && ref.watch(roleProvider) == null ? widget.first : firstOf(screens).path,
          words: frameWords,
          delegates: AppWords.localizationsDelegates,
          locales: AppWords.supportedLocales,
          rail: (obj: role.obj, name: (context) => context.roleName(role)),
          tabs: (context) => locked ? const [] : _tabs(context, role),
          siblings: [
            if (isPreview && !locked)
              for (final r in _app == null ? StaffRole.values : [StaffRole.door, ..._app.roles])
                (
                  name: AppWordsEn().roleName(r.name),
                  chosen: r == role,
                  open: () => ref.read(roleProvider.notifier).go(r),
                ),
          ],
        ),
      ),
    );
  }

  List<TabItem> _tabs(BuildContext context, StaffRole role) {
    final w = context.words, replies = RepliesInBar.of(context);
    return [
      for (final (i, t) in tabsOf(w, role).indexed)
        replies > 0 && roleApps[role]!.tabs[i] == 'dxInbox'
            ? TabItem(t.label, icon: t.icon, news: true, say: w.sayTabInbox(replies))
            : t,
    ];
  }
}
