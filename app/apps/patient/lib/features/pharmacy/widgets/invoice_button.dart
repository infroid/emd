import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Hands the invoice of an order to the share sheet of the phone.
class InvoiceButton extends ConsumerStatefulWidget {
  const InvoiceButton(this.orderId, {super.key});
  final String orderId;

  @override
  ConsumerState<InvoiceButton> createState() => _InvoiceButtonState();
}

class _InvoiceButtonState extends ConsumerState<InvoiceButton> {
  var _busy = false;

  Future<void> _get() async {
    setState(() => _busy = true);
    try {
      final file = await ref.refresh(orderInvoiceProvider(widget.orderId).future);
      await ref.read(phoneToolsProvider).handOver(file.name);
    } on Failure catch (e) {
      if (mounted) {
        context.toastFailure(
          e,
          refused: (code) => code == 'invoice_not_ready' ? context.words.pharmacyInvoiceLater : null,
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) =>
      EmdButton.secondary(context.words.pharmacyInvoice, icon: EmdIcons.download, onPressed: _busy ? null : _get);
}
