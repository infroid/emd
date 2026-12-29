import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_words.dart';
import '../consents_controller.dart';

/// Takes days away at either end. A day outside of what was asked for cannot be chosen.
class LessDatesSheet extends ConsumerWidget {
  const LessDatesSheet(this.requestId, {super.key});
  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, choice = ref.watch(consentChoiceProvider(requestId));
    final change = ref.read(consentChoiceProvider(requestId).notifier), dates = choice.dates;
    final asked = choice.asked.recordDates, hint = w.abhaConsentAsked(context.datesOf(asked));
    String write(Day day) => context.say.date(day, year: true);
    Future<void> pick(String title, Day start, Day first, Day last, void Function(Day) keep) async {
      final day = await context.askDay(title, sub: hint, start: start, first: first, last: last);
      if (day != null && context.mounted) keep(day);
    }

    return EmdSheet(
      title: w.abhaConsentWhichDates,
      sub: hint,
      foot: [EmdButton.secondary(w.abhaConsentDone, onPressed: context.closeSheet<void>)],
      children: [
        EmdPicker(
          w.abhaConsentFrom,
          value: write(dates.from),
          icon: EmdIcons.calendar,
          onPressed: () => pick(w.abhaConsentFrom, dates.from, asked.from, dates.to, change.keepFrom),
        ),
        const Gap(),
        EmdPicker(
          w.abhaConsentTo,
          value: write(dates.to),
          icon: EmdIcons.calendar,
          onPressed: () => pick(w.abhaConsentTo, dates.to, dates.from, asked.to, change.keepTo),
        ),
      ],
    );
  }
}

/// How long they may look. Answers with a number of days, never more than was asked for.
class LessDaysSheet extends StatelessWidget {
  const LessDaysSheet(this.choice, {super.key});
  final ConsentChoice choice;

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay;
    return EmdSheet(
      title: w.abhaConsentHowLong,
      sub: w.abhaConsentAskedTime(context.longOf(spanOf(choice.asked.accessDays))),
      children: [
        EmdSlab(
          label: w.abhaConsentHowLong,
          choice: true,
          children: [
            for (final days in choice.lengths)
              EmdRow(
                context.longOf(spanOf(days)),
                sub: w.abhaConsentUntil(context.say.date(today.add(days))),
                picked: days == choice.days,
                onPressed: () => context.closeSheet(days),
              ),
          ],
        ),
      ],
    );
  }
}
