import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_picture.dart';
import '../../../shared/consent_words.dart';
import '../consents_controller.dart';
import 'consent_details.dart';
import 'less_sheets.dart';
import 'report_sheet.dart';

/// Who asks, what for, and what they would get. Everything on it can be made less, nothing can be made more.
///
/// For a lawyer to confirm: all words of this page, in both languages.
class AskBody extends ConsumerWidget {
  const AskBody(this.request, {super.key});
  final ConsentRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, r = request, who = '${r.from.name}, ${context.whatIs(r.from)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConsentWay(r.from, at: 0, label: w.consentSayAsks(who)),
        const Gap.s(),
        Words.title(w.abhaConsentShare(r.purpose.name), center: true),
        const Gap(),
        _Less(r),
        const Gap(),
        ConsentChecked(r.from),
        EmdButtons([
          EmdButton.quiet(
            w.abhaConsentReportThis,
            small: true,
            icon: EmdIcons.flag,
            label: w.abhaConsentReportRequest,
            onPressed: () => reportConsent(context, r.artefactId, running: false),
          ),
          EmdButton.quiet(
            w.abhaConsentLater,
            small: true,
            icon: EmdIcons.clockHistory,
            onPressed: () => context.back<void>(),
          ),
        ]),
        ConsentDetails(ConsentFacts.asked(r), id: r.id, manager: r.consentManager),
      ],
    );
  }
}

/// The kinds, the dates and the days. Locked while an answer is on its way: what is shown is what was sent.
class _Less extends ConsumerWidget {
  const _Less(this.request);
  final ConsentRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, id = request.id, choice = ref.watch(consentChoiceProvider(id));
    final locked = ref.watch(consentAnswerProvider(id)), change = ref.read(consentChoiceProvider(id).notifier);
    final dates = context.datesOf(choice.dates), long = context.longOf(spanOf(choice.days));
    return Column(
      children: [
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: w.abhaConsentOnlyTicked,
          child: EmdKeys.big([
            for (final kind in request.kinds)
              KeyItem(
                context.kindOfRecord(kind),
                obj: kindObj(kind),
                on: choice.picked.contains(kind),
                onPressed: locked ? null : () => change.toggle(kind),
              ),
          ]),
        ),
        const Gap(),
        EmdKeys(columns: 2, [
          KeyItem(
            dates,
            obj: Obj.calendar,
            sub: w.abhaConsentRecords,
            say: w.abhaConsentSayDates(dates),
            onPressed: locked ? null : () => context.sheet<void>((_) => LessDatesSheet(id)),
          ),
          KeyItem(
            long,
            obj: Obj.clock,
            sub: w.abhaConsentViewOnly,
            say: w.abhaConsentSayDays(long),
            onPressed: locked ? null : () => _shorten(context, ref, choice),
          ),
        ]),
      ],
    );
  }

  Future<void> _shorten(BuildContext context, WidgetRef ref, ConsentChoice choice) async {
    final days = await context.sheet<int>((_) => LessDaysSheet(choice));
    if (days != null && context.mounted) ref.read(consentChoiceProvider(request.id).notifier).openFor(days);
  }
}
