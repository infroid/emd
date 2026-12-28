import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/open_replies.dart';
import 'screens.dart';
import 'words.dart';

class ProviderApp extends ConsumerStatefulWidget {
  const ProviderApp({super.key, this.first});

  /// The address to begin with. Left out: today.
  final String? first;

  @override
  ConsumerState<ProviderApp> createState() => _ProviderAppState();
}

class _ProviderAppState extends ConsumerState<ProviderApp> {
  @override
  void initState() {
    super.initState();
    if (!usesMock || ref.read(sessionProvider) != null) return;
    // There is no sign-in for a clinic yet, so the pretend server gets a session of its own.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mounted ? ref.read(sessionProvider.notifier).open('sample') : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (usesMock && ref.watch(sessionProvider) == null) return const SizedBox.shrink();
    return RepliesInBar(
      count: ref.watch(openRepliesProvider),
      child: EmdApp(
        title: 'EMD Clinic',
        screens: allScreens,
        first: widget.first,
        words: frameWords,
        delegates: AppWords.localizationsDelegates,
        locales: AppWords.supportedLocales,
        tabs: _tabs,
      ),
    );
  }

  List<TabItem> _tabs(BuildContext context) {
    final w = context.words, replies = RepliesInBar.of(context);
    return [
      TabItem(w.tabToday, icon: EmdIcons.calendar4),
      TabItem(
        w.tabInbox,
        icon: EmdIcons.chatHeart,
        news: replies > 0,
        say: replies > 0 ? w.sayTabInbox(replies) : null,
      ),
    ];
  }
}
