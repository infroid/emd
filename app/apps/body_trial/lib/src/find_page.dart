import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// What was chosen: a part, and the view in which it lies.
typedef Found = (BodyLayer, BodyPart);

/// Every part by its name. It is also the way to a part for people who cannot see or touch the body.
class FindPage extends StatefulWidget {
  const FindPage({required this.motion, super.key});
  final BodyMotion motion;

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  late final List<Found> _all = everyPart(widget.motion);
  String _words = '';

  @override
  Widget build(BuildContext context) {
    final found = matching(_all, _words);
    return EmdPage.whole(
      head: EmdHead(
        'Find a part',
        leading: EmdKey(EmdIcons.chevronLeft, label: 'Back to the body', onPressed: () => Navigator.of(context).pop()),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(context.side, 4, context.side, 12),
            child: EmdSearch('Eyes, thigh bone, femur', autofocus: true, onChanged: (w) => setState(() => _words = w)),
          ),
          Expanded(
            child: found.isEmpty
                ? const Center(child: Words('Nothing has this name.', center: true))
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(context.side + 4, 0, context.side + 4, 24 + context.safeBottom),
                    itemCount: found.length,
                    itemBuilder: (context, i) {
                      final part = found[i].$2;
                      return EmdRow(
                        '$part',
                        sub: part.medical == part.name ? null : part.medical,
                        onPressed: () => Navigator.of(context).pop(found[i]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// All parts, those of the view that is open first. The heart and the brain stand in three views and once in the list.
List<Found> everyPart(BodyMotion motion) {
  final views = [
    motion.layer,
    for (final v in const [
      BodyLayer.organs, BodyLayer.bones, BodyLayer.muscles, BodyLayer.vessels, BodyLayer.nerves, BodyLayer.lymph, //
    ])
      if (v != motion.layer) v,
  ];
  final seen = <String>{};
  return [
    for (final view in views)
      for (final part in [...motion.partsOf(view)]..sort((a, b) => '$a'.compareTo('$b')))
        if (seen.add('$part ${part.medical}')) (view, part),
  ];
}

/// The parts whose plain or medical name holds every word, those that begin with it first.
List<Found> matching(List<Found> all, String words) {
  final asked = words.toLowerCase().split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();
  if (asked.isEmpty) return all;
  bool begins(BodyPart p) =>
      p.name.toLowerCase().startsWith(asked.first) || p.medical.toLowerCase().startsWith(asked.first);
  final found = [
    for (final f in all)
      if ('${f.$2} ${f.$2.medical}'.toLowerCase() case final text when asked.every(text.contains)) f,
  ];
  return [...found.where((f) => begins(f.$2)), ...found.where((f) => !begins(f.$2))];
}
