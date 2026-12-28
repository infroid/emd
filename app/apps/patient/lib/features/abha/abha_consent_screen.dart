import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/consent_language.dart';
import '../../shared/or_gone.dart';
import 'consents_controller.dart';
import 'widgets/consent_lists.dart';

enum _Tab { requests, active, history }

/// Who asks to read the records, who can read them now, and what is over.
class AbhaConsentScreen extends ConsumerStatefulWidget {
  const AbhaConsentScreen({super.key, this.tab});

  /// `requests`, `active` or `history`.
  final String? tab;

  @override
  ConsumerState<AbhaConsentScreen> createState() => _AbhaConsentScreenState();
}

class _AbhaConsentScreenState extends ConsumerState<AbhaConsentScreen> {
  late _Tab _tab = _Tab.values.asNameMap()[widget.tab] ?? _Tab.requests;

  void _show(_Tab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final waiting = ref.watch(consentRequestsProvider).orGone().value?.length ?? 0;
    return ConsentPage((context, language) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(w.consent, leading: const BackKey(), trailing: [language]),
        children: [
          EmdSeg<_Tab>(
            label: w.abhaConsentShow,
            options: [
              (_Tab.requests, w.abhaConsentRequests(waiting)),
              (_Tab.active, w.abhaConsentActive),
              (_Tab.history, w.abhaConsentHistory),
            ],
            chosen: _tab,
            onChanged: _show,
          ),
          const Gap.slab(),
          switch (_tab) {
            _Tab.requests => WaitingRequests(onActive: () => _show(_Tab.active)),
            _Tab.active => ActiveConsents(onRequests: () => _show(_Tab.requests)),
            _Tab.history => const EndedConsents(),
          },
        ],
      );
    });
  }
}
