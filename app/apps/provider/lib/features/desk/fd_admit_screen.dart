import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';

/// Who needs a bed? A doctor has asked for each of them. An emergency comes in without a request: the bed first, the papers later.
class FdAdmitScreen extends ConsumerWidget {
  const FdAdmitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    void open(String id) => context.open('fdAdmitForm', {'id': id});
    return CarePage(
      w.deskAdmit,
      value: ref.watch(bedAsksProvider),
      retry: () => ref.invalidate(bedAsksProvider),
      panes: (context, all) {
        final papers = [
          for (final a in all)
            if (a.bed != null) a,
        ];
        return [
          Pane(
            [
              if (all.isEmpty) EmdEmpty(w.deskNobodyToAdmit, obj: Obj.bed, words: w.deskNobodyToAdmitWhat),
              if (all.waiting.isNotEmpty) ...[
                EmdSection(w.admitTitle, first: true),
                EmdSlab(
                  children: [
                    for (final a in all.waiting)
                      EmdRow(
                        '${a.name}, ${a.age}',
                        obj: a.urgent ? Obj.ambulance : Obj.bed,
                        sub: '${a.ward}, ${w.deskAskedBy(a.by)}',
                        subTone: a.urgent ? Tone.warn : Tone.muted,
                        when: context.ago(a.at),
                        onPressed: () => open(a.id),
                      ),
                  ],
                ),
              ],
              if (papers.isNotEmpty) ...[
                EmdSection(w.deskPapersMissing, first: all.waiting.isEmpty),
                EmdSlab(
                  children: [
                    for (final a in papers)
                      EmdRow(
                        '${a.name}, ${a.age}',
                        lead: EmdAvatar(a.bed!),
                        sub: w.deskPapersWhat,
                        onPressed: () => open(a.id),
                      ),
                  ],
                ),
              ],
            ],
            foot: [
              EmdButton.secondary(w.deskEmergency, icon: EmdIcons.ambulance, wide: true, onPressed: () => open('new')),
            ],
          ),
        ];
      },
    );
  }
}
