import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/rupees.dart';
import '../bills_controller.dart';

/// The bill for medicines as it is printed: the seller with the licence, a running number, and each medicine with its batch.
class MedicineBillView extends ConsumerWidget {
  const MedicineBillView(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(medicineBillsProvider).requireValue.where((b) => b.no == no).firstOrNull;
    if (b == null) return EmdEmpty(w.pharmacyNoBills, obj: Obj.receipt);
    String money(int r) => context.say.rupees(r);
    final today = b.at.indiaDay == context.say.now.indiaDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.receipt, size: 72)),
        const Gap(),
        EmdBig(money(b.sum), over: w.pharmacyBill(b.no), center: true),
        const Gap(),
        EmdSlab(
          children: [
            for (final l in b.lines)
              EmdRow(l.name, sub: w.pharmacyBillLine(l.count, l.batch, l.ends), value: money(l.rupees)),
          ],
        ),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.pharmacyPatient, b.who.isEmpty ? w.pharmacyWalkIn : b.who),
              if (b.doctor.isNotEmpty) FactLine(w.pharmacyDoctor, b.doctor),
              FactLine(
                w.pharmacyPaid,
                '${w.payWay(b.way.name)}, ${today ? context.say.time(b.at) : context.say.dayTime(b.at)}',
              ),
            ]),
          ],
        ),
        const Gap(),
        Words.small('${seller.name}, ${seller.address}', center: true),
        Words.small(w.pharmacyLicence(seller.licence), center: true),
      ],
    );
  }
}

class MedicineBillActs extends StatelessWidget {
  const MedicineBillActs({super.key});

  @override
  Widget build(BuildContext context) => EmdButton(
    context.words.print,
    icon: EmdIcons.printer,
    wide: true,
    onPressed: () => context.toast(context.words.printing),
  );
}
