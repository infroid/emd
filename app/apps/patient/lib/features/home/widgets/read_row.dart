import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/research_fit.dart';

/// The read of today. It goes once it was read.
class ReadRow extends StatelessWidget {
  const ReadRow(this.read, {super.key});
  final ResearchItem read;

  @override
  Widget build(BuildContext context) => EmdRow(
    read.title,
    obj: read.obj,
    sub: context.words.homeRead,
    onPressed: () => context.open('researchDetail', {'id': read.id}),
  );
}

/// Offers it, until the person said yes or no there.
class ReadOffer extends StatelessWidget {
  const ReadOffer({super.key});

  @override
  Widget build(BuildContext context) =>
      EmdRow(context.words.homeReadOffer, obj: Obj.report, onPressed: () => context.open('research'));
}
