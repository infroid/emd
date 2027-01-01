import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/log.dart';
import '../../shared/money_book.dart';
import '../../shared/prices.dart';
import '../../shared/role.dart';
import 'site_controller.dart';

/// The page of the clinic on the web: facts, fees and free times. Praise is not allowed on it, and it says which word has to go.
class OwSiteScreen extends ConsumerStatefulWidget {
  const OwSiteScreen({super.key});

  @override
  ConsumerState<OwSiteScreen> createState() => _OwSiteScreenState();
}

class _OwSiteScreenState extends ConsumerState<OwSiteScreen> with Busy {
  Future<void> _turn(Firm firm, {required bool on}) async {
    final w = context.words, keep = ref.read(siteProvider(firm).notifier);
    final ok = await attempt(() => keep.turn(on: on), log: (LogKind.access, w.logSite(on ? 'yes' : 'no')));
    if (ok && mounted) context.toast(on ? w.ownerSiteOn : w.ownerSiteOff);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    final prices = ref.watch(pricesProvider(firm)).value ?? const <Price>[];
    return CarePage(
      w.ownerSite,
      value: ref.watch(siteProvider(firm)),
      retry: () => ref.invalidate(siteProvider(firm)),
      acts: [Act(w.ownerSeePage, EmdIcons.boxArrowUpRight, () => context.toast(w.ownerSeePageWhat))],
      panes: (context, site) => [
        Pane([
          EmdSlab(
            children: [
              EmdRow(
                w.ownerLive,
                obj: Obj.website,
                sub: firm == Firm.own ? 'clinic.example.com/nair' : 'clinic.example.com/asha',
                end: EmdSwitch(
                  label: w.ownerLive,
                  on: site.live,
                  onChanged: busy ? null : (on) => _turn(firm, on: on),
                ),
              ),
            ],
          ),
          if (site.month case final m?) ...[
            EmdSection(w.ownerMonthWeb),
            EmdFacts([('${m.opened}', w.ownerOpened), ('${m.tapped}', w.ownerTapped), ('${m.booked}', w.ownerBooked)]),
          ],
          const Gap.slab(),
          if (site.badWord case final word?)
            // For a lawyer to confirm: which words the rules on advertising by doctors forbid.
            EmdNote(
              w.ownerWordBad(word),
              title: w.ownerWordTitle,
              tone: Tone.warn,
              action: w.ownerWordFix,
              onAction: busy ? null : () => attempt(ref.read(siteProvider(firm).notifier).fixWord),
            ),
        ]),
        Pane([
          EmdSection(w.ownerOnPage, first: context.wide),
          EmdSlab(
            children: [
              if (firm != Firm.hospital) EmdRow(w.ownerHours, icon: EmdIcons.clock, onPressed: () => _to('suHours')),
              EmdRow(
                w.ownerPrices,
                icon: EmdIcons.tag,
                value: '${prices.where((p) => p.onPage).length}',
                onPressed: () => _to('owPrices'),
              ),
              EmdRow(
                w.ownerAbout,
                icon: EmdIcons.chatText,
                sub: site.badWord == null ? w.ownerReady : w.ownerOneWord,
                subTone: site.badWord == null ? Tone.muted : Tone.warn,
              ),
              EmdRow(w.ownerLanguages, icon: EmdIcons.translate, sub: 'English, हिन्दी, मराठी'),
            ],
          ),
        ]),
      ],
    );
  }

  void _to(String page) => context.open(page);
}
