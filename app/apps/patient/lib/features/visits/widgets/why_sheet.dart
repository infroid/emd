import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter, TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Why the person comes: one of a few reasons, and a line in their own words.
typedef Why = ({VisitTopic? topic, String? words});

extension WhyWords on BuildContext {
  /// "Follow-up, dizzy in the morning". Null: nothing was said.
  String? whyOf(Why why) {
    final said = [if (why.topic case final topic?) words.visitsTopic(topic.name), ?why.words];
    return said.isEmpty ? null : said.join(', ');
  }
}

/// "What is it about?" Nothing here is needed, and the doctor sees it before the visit.
class WhySheet extends StatefulWidget {
  const WhySheet(this.now, {super.key});
  final Why now;

  @override
  State<WhySheet> createState() => _WhySheetState();
}

class _WhySheetState extends State<WhySheet> {
  late VisitTopic? _topic = widget.now.topic;
  late String _words = widget.now.words ?? '';

  void _done() {
    final said = _words.trim();
    context.closeSheet<Why>((topic: _topic, words: said.isEmpty ? null : said));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.visitsWhy,
      sub: w.visitsWhySub,
      foot: [EmdButton(w.visitsDone, onPressed: _done)],
      children: [
        EmdPills<VisitTopic>(
          label: w.visitsWhy,
          options: [for (final topic in VisitTopic.values) (topic, w.visitsTopic(topic.name))],
          chosen: {?_topic},
          onChanged: (topic) => setState(() => _topic = topic == _topic ? null : topic),
        ),
        const Gap(),
        EmdField(
          w.visitsOwnWords,
          start: _words,
          hint: w.visitsOwnWordsHint,
          lines: 2,
          capitals: TextCapitalization.sentences,
          formatters: [LengthLimitingTextInputFormatter(200)],
          onChanged: (words) => _words = words,
        ),
      ],
    );
  }
}
