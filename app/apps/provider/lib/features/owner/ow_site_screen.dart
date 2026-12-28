import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'owner_controller.dart';

/// The page of the clinic on the web: facts, fees and free times. Praise is not allowed on it, and it says which word has to go.
class OwSiteScreen extends ConsumerStatefulWidget {
  const OwSiteScreen({super.key});

  @override
  ConsumerState<OwSiteScreen> createState() => _OwSiteScreenState();
}

class _OwSiteScreenState extends ConsumerState<OwSiteScreen> {
  bool _live = true, _fixed = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.ownerSite,
      value: ref.watch(ownerDayProvider),
      retry: () => ref.invalidate(ownerDayProvider),
      acts: [Act(w.ownerSeePage, EmdIcons.boxArrowUpRight, () => context.toast(w.ownerSeePageWhat))],
      panes: (context, _) => [
        Pane([
          EmdSlab(
            children: [
              EmdRow(
                w.ownerLive,
                obj: Obj.mobile,
                sub: 'clinic.example.com/nair',
                end: EmdSwitch(label: w.ownerLive, on: _live, onChanged: (on) => setState(() => _live = on)),
              ),
            ],
          ),
          const Gap.slab(),
          EmdFacts([('412', w.ownerOpened), ('96', w.ownerTapped), ('61', w.ownerBooked)]),
          const Gap.slab(),
          if (!_fixed)
            // For a lawyer to confirm: which words the rules on advertising by doctors forbid.
            EmdNote(
              w.ownerWordBad('best'),
              title: w.ownerWordTitle,
              tone: Tone.warn,
              action: w.ownerWordFix,
              onAction: () => setState(() => _fixed = true),
            ),
        ]),
        Pane([
          EmdSection(w.ownerOnPage, first: context.wide),
          EmdSlab(
            children: [
              EmdRow(w.ownerHours, icon: EmdIcons.clock, sub: w.ownerLiveAtOnce, onPressed: () => _to('suHours')),
              EmdRow(w.ownerPrices, icon: EmdIcons.tag, sub: w.ownerLiveAtOnce, onPressed: () => _to('owPrices')),
              EmdRow(
                w.ownerAbout,
                icon: EmdIcons.chatText,
                sub: _fixed ? w.ownerReady : w.ownerOneWord,
                subTone: _fixed ? Tone.muted : Tone.warn,
              ),
              EmdRow(w.ownerLanguages, icon: EmdIcons.translate, sub: 'English, हिन्दी, मराठी'),
            ],
          ),
          const Gap(),
          Words.small(w.ownerNoRatings, center: true),
        ]),
      ],
    );
  }

  void _to(String page) => context.open(page);
}
