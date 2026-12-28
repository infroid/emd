import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../visit_controller.dart';

/// What is rarely done with a visit.
class VisitMenu extends ConsumerWidget {
  const VisitMenu(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdKey(
    EmdIcons.threeDots,
    label: context.words.visitsMore,
    onPressed: () => showEmdMenu(
      context,
      close: FrameWords.of(context).close,
      items: [
        if (visit.coming && visit.startsAt != null)
          MenuItem(context.words.visitsCalendar, icon: EmdIcons.calendarPlus, onPressed: () => _calendar(context, ref)),
        MenuItem(context.words.visitsInvoice, icon: EmdIcons.receipt, onPressed: () => _invoice(context, ref)),
        MenuItem(
          context.words.visitsGetHelp,
          icon: EmdIcons.questionCircle,
          onPressed: () => context.open('supportChat', {'topic': 'visit', 'about': visit.id}),
        ),
      ],
    ),
  );

  void _calendar(BuildContext context, WidgetRef ref) => ref
      .read(phoneToolsProvider)
      .addToCalendar(
        context.words.visitsWith(visit.doctor.name),
        start: visit.startsAt!,
        end: visit.endsAt!,
        place: visit.kind == VisitKind.inPerson ? visit.doctor.hospital : null,
      );

  /// The phone asks where to save it.
  Future<void> _invoice(BuildContext context, WidgetRef ref) async {
    final phone = ref.read(phoneToolsProvider);
    try {
      final file = await ref.read(visitsRepository).invoice(visit.id);
      await phone.handOver(file.name);
    } on Failure catch (e) {
      if (!context.mounted) return;
      context.toastFailure(
        e,
        refused: (code) => code == 'invoice_not_ready' ? context.words.visitsInvoiceLater : null,
      );
    }
  }
}
