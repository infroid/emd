import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../visits_controller.dart';

/// The doctor's order beside the person and the medicine: all three have to match before "Given" opens. Answers true for given, false for
/// left out. Which checks are needed is for a clinician to confirm.
class OrderSheet extends StatefulWidget {
  const OrderSheet(this.visit, this.task, {super.key});
  final HomeVisit visit;
  final HomeTask task;

  @override
  State<OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<OrderSheet> {
  bool _person = false, _strip = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = widget.visit, order = widget.task.order!;
    return EmdSheet(
      title: order.what,
      sub: order.how,
      foot: [
        EmdButton(w.visitsGiven, onPressed: _person && _strip ? () => context.closeSheet(true) : null),
        EmdButton.quiet(w.visitsLeaveOut, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        Center(child: EmdObject(widget.task.work.obj, size: 92)),
        const Gap(),
        Words.small(order.byPhone ? w.visitsByPhone(order.by) : w.visitsOrderedBy(order.by), center: true),
        if (v.allergy?.isNotEmpty ?? false) ...[
          const Gap(),
          EmdStateLine(w.allergyTo(v.allergy!), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        ],
        const Gap(),
        EmdCheck(w.visitsRightPerson(v.name, v.age), on: _person, onChanged: (on) => setState(() => _person = on)),
        EmdCheck(w.visitsRightStrip, on: _strip, onChanged: (on) => setState(() => _strip = on)),
      ],
    );
  }
}

enum NoOrder { byPhone, leaveOut }

/// No order, no injection. The nurse calls a doctor and writes down what they say, or leaves it out.
class NoOrderSheet extends ConsumerWidget {
  const NoOrderSheet(this.work, {super.key});
  final HomeWork work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.visitsAskDoctor,
      foot: [
        EmdButton(
          w.visitsCallDoctor,
          icon: EmdIcons.telephone,
          onPressed: () => ref.read(phoneToolsProvider).call('+91 90000 00001'),
        ),
        EmdButton.secondary(w.orderPhoneTitle, onPressed: () => context.closeSheet(NoOrder.byPhone)),
        EmdButton.quiet(w.visitsLeaveOut, onPressed: () => context.closeSheet(NoOrder.leaveOut)),
      ],
      children: [
        Center(child: EmdObject(work.obj, size: 92)),
        const Gap(),
        Words.small(w.visitsAskDoctorWhat, center: true),
      ],
    );
  }
}
