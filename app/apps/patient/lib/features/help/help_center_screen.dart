import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/emergency_line.dart';
import '../../shared/warning_call.dart';
import '../../shared/warning_words.dart';
import 'help_controller.dart';
import 'widgets/reach_us.dart';
import 'widgets/topics.dart';

/// What do you need help with? A press on a topic opens its answers. Below that the ways to reach somebody. 112 is not on this page: it is
/// under "How SOS works", in the chat and on the SOS page (Aman, 29 December 2026). Only words that sound like danger bring it.
class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  final _find = TextEditingController();

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  void _clear() => setState(_find.clear);

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _find.text.trim(), danger = warningIn(typed) != null;
    final topics = helpTopicsProvider(Localizations.localeOf(context).languageCode);
    return EmdPage(
      head: EmdHead(w.helpTitle, leading: const BackKey()),
      // our team in the chat is no help in danger
      foot: danger ? null : EmdFoot(children: [EmdButton(w.helpChat, onPressed: () => context.open('supportChat'))]),
      children: [
        Words.title(w.helpAsk),
        const Gap(),
        EmdSearch(w.helpSearch, controller: _find, onChanged: (_) => setState(() {})),
        WarningCall(typed),
        const Gap.slab(),
        AsyncView(
          ref.watch(topics),
          onRetry: () => ref.invalidate(topics),
          builder: (_, all) => typed.isEmpty ? TopicRows(all) : _found(w, all, findQuestions(all, typed)),
        ),
        if (typed.isEmpty) const ReachUs(),
      ],
    );
  }

  Widget _found(AppWords w, List<HelpTopic> all, List<HelpQuestion> questions) {
    final danger = warningIn(_find.text) != null;
    if (questions.isEmpty) {
      if (danger) return const SizedBox();
      return EmdEmpty(w.helpNotFound, icon: EmdIcons.search, action: w.helpClear, onAction: _clear);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // whoever looks for nothing but an emergency may be in one
        if (!danger && all.any((t) => t.emergency && questions.every(t.questions.contains))) const EmergencyLine(),
        EmdSlab(children: [for (final q in questions) Answer(q, key: ValueKey(q.question))]),
      ],
    );
  }
}
