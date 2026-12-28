import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/complaint_sheet.dart';
import 'widgets/complaints.dart';
import 'widgets/officer_sheet.dart';

/// Who answers a complaint, how long it takes at the latest, and who comes after us. Works before sign-in, only writing does not.
class GrievanceScreen extends ConsumerWidget {
  const GrievanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words,
        officer = ref.watch(grievanceOfficerProvider),
        signedIn = ref.watch(sessionProvider) != null;
    return EmdPage(
      head: EmdHead(w.privacyComplain, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          Row(
            spacing: EmdSpace.gap,
            children: [
              Expanded(
                child: signedIn
                    ? EmdButton(
                        w.privacyComplainWrite,
                        onPressed: () => context.sheet<void>((_) => const ComplaintSheet()),
                      )
                    : EmdButton(w.privacyComplainSignIn, onPressed: () => context.open('splash')),
              ),
              EmdKey(
                EmdIcons.envelope,
                label: w.privacyOfficerReach,
                onPressed: () => context.sheet<void>((_) => const OfficerSheet()),
              ),
            ],
          ),
        ],
      ),
      children: [
        _Way(officer.value, me: signedIn ? ref.watch(personProvider).value?.name : null),
        Words.title(w.privacyComplainFirst, center: true),
        Words(w.privacyComplainCare, tone: Tone.muted, center: true),
        AsyncView(
          officer,
          onRetry: () => ref.invalidate(grievanceOfficerProvider),
          rows: 1,
          builder: (_, officer) => _Latest(officer),
        ),
        if (signedIn) const Complaints(),
        const Gap.group(),
        EmdMore(
          w.privacyNotResolved,
          obj: Obj.scales,
          children: [const _Bodies(), const Gap(), Words.small(w.privacyOfficerAlso, center: true)],
        ),
      ],
    );
  }
}

class _Way extends StatelessWidget {
  const _Way(this.officer, {required this.me});
  final GrievanceOfficer? officer;
  final String? me;

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = officer?.name ?? w.privacyOfficerNone, me = this.me;
    return EmdWay(
      from: WayEnd(
        w.privacyComplainYou,
        pic: me == null ? Obj.user : pictureOf(me),
        initials: me == null ? '' : initialsOf(me),
      ),
      to: WayEnd(w.privacyOfficer, pic: Obj.headset, sub: name),
      ride: Obj.letter,
      label: w.privacySayOfficer(name),
    );
  }
}

/// The longest it takes, each ring drawn against the longest of them. For a lawyer to confirm.
class _Latest extends StatelessWidget {
  const _Latest(this.officer);
  final GrievanceOfficer officer;

  @override
  Widget build(BuildContext context) {
    final w = context.words, most = officer.dataRequestWithinDays;
    RingItem ring(String what, int n, {bool hours = false}) {
      final unit = hours ? w.privacyLatestHours : w.privacyLatestDays, name = w.privacyLatestWhat(what);
      return RingItem(
        name,
        number: '$n',
        unit: unit,
        fill: RingShare((hours ? n / 24 : n) / most),
        say: w.privacySayLatest(name, n, unit),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.privacyLatest),
        EmdRings([
          ring('confirmed', officer.confirmWithinHours, hours: true),
          ring('resolved', officer.answerWithinDays),
          ring('other', most),
        ]),
      ],
    );
  }
}

/// Who to go to after us. A lawyer has to confirm the list and the numbers.
class _Bodies extends ConsumerWidget {
  const _Bodies();

  static const _all = [
    ('board', Obj.shield, null),
    ('abdm', Obj.abha, '14477'),
    ('council', Obj.stethoscope, null),
    ('drugs', Obj.shop, null),
    ('insurance', Obj.insurance, null),
    ('other', Obj.bag, '1915'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSlab(
      children: [
        for (final (body, obj, number) in _all)
          EmdRow(
            w.privacyBody(body),
            obj: obj,
            sub: w.privacyBodyFor(body),
            value: number,
            valueTone: Tone.act,
            opens: false,
            say: number == null ? null : '${w.privacyBody(body)}. ${w.privacyCallNumber(number)}',
            onPressed: number == null ? null : () => unawaited(ref.read(phoneToolsProvider).call(number)),
          ),
      ],
    );
  }
}
