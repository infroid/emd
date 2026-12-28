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

/// All apps for staff in one. Which one opens depends on the seat of the person, on the address in the browser, or on the build:
/// `--dart-define=EMD_ROLE=nurse` makes an app of the nurse alone.
class ProviderApp extends ConsumerStatefulWidget {
  const ProviderApp({super.key, this.role, this.first});

  /// Null: as described above.
  final StaffRole? role;

  /// The address to begin with. Left out: the first place of the app.
  final String? first;

  @override
  ConsumerState<ProviderApp> createState() => _ProviderAppState();
}

class _ProviderAppState extends ConsumerState<ProviderApp> {
  static const _built = String.fromEnvironment('EMD_ROLE');

  late final _start = _whereToBegin();

  StaffRole _whereToBegin() {
    // somebody has just signed out
    if (ref.read(farewellProvider) != null) return StaffRole.door;
    return widget.role ??
        StaffRole.values.where((r) => r.name == _built).firstOrNull ??
        roleAt(widget.first ?? WidgetsBinding.instance.platformDispatcher.defaultRouteName) ??
        StaffRole.door;
  }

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
    final role = ref.watch(roleProvider) ?? _start, app = roleApps[role]!;
    if (usesMock && !_isOpen(role) && ref.watch(sessionProvider) == null) return const SizedBox.shrink();
    return RoleScope(
      role,
      child: RepliesInBar(
        count: ref.watch(openRepliesProvider),
        child: EmdApp(
          key: ValueKey(role),
          title: 'EMD Clinic',
          screens: app.screens,
          first: role == _start ? widget.first : firstOf(app.screens).path,
          words: frameWords,
          delegates: AppWords.localizationsDelegates,
          locales: AppWords.supportedLocales,
          rail: (obj: role.obj, name: (context) => context.roleName(role)),
          tabs: (context) => _tabs(context, role),
          siblings: [
            if (isPreview)
              for (final r in StaffRole.values)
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
