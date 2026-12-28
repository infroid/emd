import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../parts/button.dart';
import '../parts/moment.dart';
import '../parts/notes.dart';
import '../parts/words.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

/// Nothing here yet: what is missing, and the one next step.
class EmdEmpty extends StatelessWidget {
  const EmdEmpty(this.title, {super.key, this.obj, this.icon, this.words, this.action, this.actionIcon, this.onAction});
  final String title;
  final Obj? obj;
  final EmdIcon? icon;
  final String? words, action;
  final EmdIcon? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => EmdMoment(
    title,
    small: true,
    obj: obj,
    icon: icon,
    words: words,
    children: [if (action != null) EmdButton.secondary(action!, icon: actionIcon, onPressed: onAction)],
  );
}

/// It did not work: what happened, what is safe, and one way on. What the person had typed stays where it is.
class EmdError extends StatelessWidget {
  const EmdError(
    this.title, {
    super.key,
    this.words,
    this.icon = EmdIcons.exclamationTriangle,
    required this.retry,
    required this.onRetry,
    this.back,
    this.onBack,
  });
  final String title;
  final String? words, back;
  final EmdIcon icon;

  /// "Try again".
  final String retry;
  final VoidCallback? onRetry, onBack;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: EmdSpace.gap,
    children: [
      EmdNote(words, title: title, tone: Tone.bad, icon: icon, alert: true),
      EmdButtons([
        if (back != null) EmdButton.quiet(back!, onPressed: onBack),
        EmdButton.secondary(retry, onPressed: onRetry),
      ]),
    ],
  );
}

/// One line above saved data: offline, old, being updated. [action] is a word you can tap.
class EmdStateLine extends StatelessWidget {
  const EmdStateLine(this.words, {super.key, required this.icon, this.tone = Tone.muted, this.action, this.onAction});

  /// No connection: the page shows the saved copy.
  const EmdStateLine.offline(this.words, {super.key, this.action, this.onAction})
    : icon = EmdIcons.cloudSlash,
      tone = Tone.warn;
  final String words;
  final EmdIcon icon;
  final Tone tone;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: EmdSpace.target),
        child: Row(
          spacing: 12,
          children: [
            Ic(icon, size: 18, color: tone.of(c)),
            Expanded(
              child: Text(words, style: EmdType.small.copyWith(color: c.muted)),
            ),
            if (action != null) WordLink(action!, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}

/// The phone said no: why it is needed, how to allow it, and a way without it.
class EmdNoPermission extends StatelessWidget {
  const EmdNoPermission(
    this.title, {
    super.key,
    required this.why,
    this.icon = EmdIcons.shieldLock,
    this.settings,
    this.onSettings,
    this.manual,
    this.onManual,
  });
  final String title, why;
  final EmdIcon icon;
  final String? settings, manual;
  final VoidCallback? onSettings, onManual;

  @override
  Widget build(BuildContext context) => EmdMoment(
    title,
    small: true,
    icon: icon,
    words: why,
    children: [
      if (settings != null) EmdButton.secondary(settings!, onPressed: onSettings),
      if (manual != null) EmdButton.quiet(manual!, onPressed: onManual),
    ],
  );
}
