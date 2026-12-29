import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/log_measure.dart';
import '../../../shared/measure_words.dart';
import 'source_words.dart';

/// "6 min ago", "7:40 AM", "Yesterday, 7:40 AM", "Not seen for 9 days".
String seenWords(BuildContext context, DataSource source) {
  final now = context.say.now, w = context.words, minutes = now.difference(source.seen).inMinutes;
  if (source.silentAt(now)) return w.trackSilent(now.indiaDay.since(source.seen.indiaDay));
  if (minutes < 60) return w.trackMinutesAgo(minutes);
  return source.seen.indiaDay == now.indiaDay ? context.say.time(source.seen) : context.say.dayTime(source.seen);
}

/// What one device brings, and what to do when it went silent. Closes with the measure to open.
class SourceSheet extends ConsumerWidget {
  const SourceSheet(this.source, {super.key});
  final DataSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, silent = source.silentAt(context.say.now);
    final counts = source.kind == Source.watch || source.kind == Source.phone;
    return EmdSheet(
      title: context.sourceOf(source.kind),
      sub: silent ? null : seenWords(context, source),
      foot: [
        if (counts)
          EmdButton.quiet(w.trackPhoneSettings, onPressed: () => ref.read(phoneToolsProvider).openPhoneSettings()),
      ],
      children: [
        if (silent) ...[EmdNote(w.trackWakeIt, title: seenWords(context, source), tone: Tone.warn), const Gap()],
        EmdSlab(
          children: [
            for (final m in source.measures.map(measureOf))
              EmdRow(
                context.nameOf(m),
                obj: measureObj(m),
                value: switch (ref.watch(measureProvider(m.id)).last) {
                  final last? => context.valueOf(m, last),
                  null => null,
                },
                onPressed: () => context.closeSheet(m),
              ),
          ],
        ),
      ],
    );
  }
}

enum NewSource { device, report, typed }

/// Three ways to bring in values.
Future<void> addSource(BuildContext context, PhoneTools phone) async {
  final w = context.words;
  final way = await context.sheet<NewSource>(
    (context) => EmdSheet(
      title: w.trackAddSource,
      children: [
        EmdSlab(
          children: [
            EmdRow(w.trackAddDevice, obj: Obj.watch, onPressed: () => context.closeSheet(NewSource.device)),
            EmdRow(w.trackAddReport, obj: Obj.report, onPressed: () => context.closeSheet(NewSource.report)),
            EmdRow(w.trackAddTyped, obj: Obj.heartmonitor, onPressed: () => context.closeSheet(NewSource.typed)),
          ],
        ),
      ],
    ),
  );
  if (way == null || !context.mounted) return;
  switch (way) {
    case NewSource.device:
      final allowed = await phone.allow(PhonePermission.health);
      if (!context.mounted) return;
      if (allowed) return context.toast(w.trackAllowed);
      await context.sheet<void>((_) => _Refused(phone));
    case NewSource.report:
      context.open('upload');
    case NewSource.typed:
      await logMeasure(context);
  }
}

/// The phone asks only once. After a no the way leads through its settings.
class _Refused extends StatelessWidget {
  const _Refused(this.phone);
  final PhoneTools phone;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.trackRefused,
      sub: w.trackRefusedWhy,
      foot: [
        EmdButton(w.trackPhoneSettings, onPressed: phone.openPhoneSettings),
        EmdButton.quiet(FrameWords.of(context).close, onPressed: () => context.closeSheet<void>()),
      ],
      children: const [],
    );
  }
}
