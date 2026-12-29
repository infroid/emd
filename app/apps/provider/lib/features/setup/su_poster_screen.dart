import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/role.dart';
import 'setup_controller.dart';

/// The sheet for the counter and the door. Whoever scans it books on the web page of the clinic, without an app.
class SuPosterScreen extends ConsumerStatefulWidget {
  const SuPosterScreen({super.key});

  @override
  ConsumerState<SuPosterScreen> createState() => _SuPosterScreenState();
}

class _SuPosterScreenState extends ConsumerState<SuPosterScreen> with Busy {
  static const _headlines = {'en': 'Book your next visit', 'hi': 'अगली मुलाक़ात बुक करें', 'mr': 'पुढची भेट बुक करा'};
  String _language = 'en';

  Future<void> _done(String said) async {
    final keeper = ref.read(setupProvider.notifier);
    if (await attempt(() => keeper.finish(SetupStep.poster, (now) => now)) && mounted) context.toast(said);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, loaded = ref.watch(setupProvider);
    final now = draftOf(loaded, isNew: RoleScope.of(context) == StaffRole.door);
    return EmdPage(
      head: EmdHead(w.setupStep('poster'), leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButtons([
            EmdButton.secondary(
              w.setupShareLink,
              icon: EmdIcons.share,
              onPressed: busy ? null : () => _done(w.setupLinkCopied),
            ),
            EmdButton(w.print, icon: EmdIcons.printer, onPressed: busy ? null : () => _done(w.printing)),
          ]),
        ],
      ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setupProvider),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdSlab.pad(
                children: [
                  Words.title(_headlines[_language]!, center: true, lang: _language),
                  const Gap(),
                  Center(
                    child: EmdQr('https://clinic.example.com/book?from=Q1', label: w.setupQr, size: 190, onSlab: true),
                  ),
                  const Gap(),
                  Words.head(now.name.isEmpty ? ClinicSetup.sample.name : now.name, center: true),
                  Words.small(
                    w.setupDoctorReg(
                      now.doctor.isEmpty ? ClinicSetup.sample.doctor : now.doctor,
                      now.number.isEmpty ? ClinicSetup.sample.number : now.number,
                    ),
                    center: true,
                  ),
                ],
              ),
              const Gap.slab(),
              EmdSeg(
                label: w.setupPosterLanguage,
                options: const [('en', 'English'), ('hi', 'हिन्दी'), ('mr', 'मराठी')],
                langs: const ['en', 'hi', 'mr'],
                chosen: _language,
                onChanged: (l) => setState(() => _language = l),
              ),
              const Gap(),
              Words.small(w.setupPosterWhere, center: true),
            ],
          ),
        ),
      ],
    );
  }
}
