import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

enum SpanLength { day, week, month }

/// A day, a week from Monday, or a month.
@immutable
class Span {
  const Span(this.long, this.from, this.to);
  factory Span.day(Day d) => Span(SpanLength.day, d, d);
  factory Span.of(SpanLength long, Day d) => switch (long) {
    SpanLength.day => Span.day(d),
    SpanLength.week => Span(long, d.add(1 - d.weekday), d.add(7 - d.weekday)),
    SpanLength.month => Span(long, Day(d.year, d.month), Day(d.year, d.month + 1, 0)),
  };
  final SpanLength long;
  final Day from, to;

  Span get before => Span.of(long, from.add(-1));
  Span get after => Span.of(long, to.add(1));

  /// What it is compared with: the same weekday a week ago, or the week or month before.
  Span get earlier => long == SpanLength.day ? Span.day(from.add(-7)) : before;
}

/// Picks day, week or month, and steps to the one before or after.
class SpanBar extends StatelessWidget {
  const SpanBar(this.span, {super.key, required this.first, required this.today, required this.onChanged});
  final Span span;

  /// The book begins here.
  final Day first, today;
  final ValueChanged<Span> onChanged;

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, s = span;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSeg<SpanLength>(
          label: w.ownerHowLong,
          options: [(SpanLength.day, w.day), (SpanLength.week, w.ownerSpanWeek), (SpanLength.month, w.month)],
          chosen: s.long,
          onChanged: (long) => onChanged(Span.of(long, today)),
        ),
        const Gap(),
        Row(
          children: [
            EmdKey(
              EmdIcons.chevronLeft,
              label: w.ownerEarlier,
              kind: KeyKind.flat,
              onPressed: s.from > first ? () => onChanged(s.before) : null,
            ),
            Expanded(
              child: Words(
                switch (s.long) {
                  SpanLength.day => say.onDay(s.from),
                  SpanLength.week => w.ownerFromTo(say.date(s.from), say.date(s.to)),
                  SpanLength.month => '${say.month(s.from.month)} ${s.from.year}',
                },
                strong: true,
                center: true,
              ),
            ),
            EmdKey(
              EmdIcons.chevronRight,
              label: w.ownerLater,
              kind: KeyKind.flat,
              onPressed: s.to < today ? () => onChanged(s.after) : null,
            ),
          ],
        ),
      ],
    );
  }
}
