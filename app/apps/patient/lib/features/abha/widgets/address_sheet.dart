import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'address_form.dart';

/// Another address for the ABHA that is there. Answers true once it holds.
class AddressSheet extends ConsumerWidget {
  const AddressSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return AddressForm(
      action: w.abhaSwitch,
      save: (address) async {
        await ref.read(abhaRepository).update(address: address);
        if (context.mounted) context.closeSheet(true);
      },
      builder: (context, fields, button, address) =>
          EmdSheet(title: w.abhaSwitchAddress, sub: address, foot: [button], children: [fields]),
    );
  }
}
