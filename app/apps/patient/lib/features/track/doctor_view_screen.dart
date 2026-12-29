import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'doctor_controller.dart';
import 'widgets/choose_page_sheet.dart';
import 'widgets/one_page_view.dart';
import 'widgets/share_page_sheet.dart';
import 'widgets/shared_now.dart';

/// What does my doctor need to know in one minute? The page they get, and who has one now. Nothing leaves the phone before "Share".
class DoctorViewScreen extends ConsumerWidget {
  const DoctorViewScreen({super.key});

  Future<void> _share(BuildContext context, OnePage page) async {
    final view = await context.sheet<DoctorView>((_) => SharePageSheet(page));
    if (view != null && context.mounted) await openShared(context, view);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, page = ref.watch(onePageProvider), medicines = ref.watch(medicinesProvider);
    final nothing = ref.watch(wholePageProvider).ids.isEmpty;
    return EmdPage(
      head: EmdHead(w.trackDoctor, leading: const BackKey()),
      foot: EmdFoot(
        note: w.trackOnlyThis,
        children: [
          // without the medicines the page would leave out the doses and not say so
          EmdButton(
            w.trackShareIt,
            onPressed: page.isEmpty || !medicines.hasValue ? null : () => _share(context, page),
          ),
        ],
      ),
      children: [
        AsyncView(
          medicines,
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdSection(
                w.trackDays14,
                first: true,
                action: nothing ? null : w.trackChooseIt,
                onAction: nothing ? null : () => context.sheet<void>((_) => const ChoosePageSheet()),
              ),
              if (page.isEmpty) EmdEmpty(w.trackPageEmpty, obj: Obj.report) else OnePageView(page),
              const SharedNow(),
            ],
          ),
        ),
      ],
    );
  }
}
