import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/money_book.dart';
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
    final role = RoleScope.of(context), keeper = ref.read(setupProvider(role.firm).notifier);
    final done = await attempt(() => keeper.finish(SetupStep.poster, (now) => now, isNew: role == StaffRole.door));
    if (done && mounted) context.toast(said);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context), loaded = ref.watch(setupProvider(role.firm));
    final now = draftOf(loaded.value, role.firm, isNew: role == StaffRole.door), named = now.name.isNotEmpty;
    return EmdPage(
      head: EmdHead(w.setupStep('poster'), leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButtons([
            EmdButton.secondary(
              w.setupShareLink,
              icon: EmdIcons.share,
              onPressed: busy || !named ? null : () => _done(w.setupLinkCopied),
            ),
            EmdButton(w.print, icon: EmdIcons.printer, onPressed: busy || !named ? null : () => _done(w.printing)),
          ]),
        ],
      ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setupProvider(role.firm)),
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
                  if (named) Words.head(now.name, center: true),
                  if (now.doctor.isNotEmpty) Words.small(w.setupDoctorReg(now.doctor, now.number), center: true),
                ],
              ),
              if (!named) ...[
                const Gap(),
                EmdNote(
                  w.setupNameFirst,
                  tone: Tone.warn,
                  action: w.setupStep('clinic'),
                  onAction: () => context.open('suClinic'),
                ),
              ],
              const Gap.slab(),
              EmdSeg(
                label: w.setupPosterLanguage,
                options: const [('en', 'English'), ('hi', 'हिन्दी'), ('mr', 'मराठी')],
                langs: const ['en', 'hi', 'mr'],
                chosen: _language,
                onChanged: (l) => setState(() => _language = l),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
