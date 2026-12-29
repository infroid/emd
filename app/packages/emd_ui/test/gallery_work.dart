import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// The parts of the apps for staff, on a phone.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key});

  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('Ward 3'),
    children: [
      EmdDayBar([
        BarPart.done,
        BarPart.done,
        BarPart.bad,
        BarPart.now,
        BarPart.waiting,
        BarPart.later,
        BarPart.open,
      ], label: '2 seen, 1 missed, 1 now, 1 waits, 1 later, 1 open'),
      Gap(),
      EmdRange(6.1, lo: 3.5, hi: 5.1, label: '6.1, usual 3.5 to 5.1', tone: Tone.bad),
      Gap(),
      EmdStages(at: 2, of: 5, label: '2 of 5 steps done'),
      Gap.slab(),
      _Beds(),
      Gap.slab(),
      _Samples(),
    ],
  );
}

/// The same beside each other, on a computer: rail, wide head, two panes and a table.
class ComputerPage extends StatelessWidget {
  const ComputerPage({super.key});

  static const _items = [
    TabItem('Ward', icon: EmdIcons.grid),
    TabItem('Medicines', icon: EmdIcons.capsule, news: true),
    TabItem('Me', icon: EmdIcons.person),
  ];

  @override
  Widget build(BuildContext context) => WideScope(
    wide: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRail(items: _items, at: 0, obj: Obj.bed, name: 'Ward nurse', onChanged: (_) {}),
        const Expanded(
          child: EmdPage.whole(
            head: EmdWideHead('Ward 3', sub: '12 June', numbers: [('9', 'in'), ('2', 'free')]),
            body: EmdPanes([
              EmdPane(
                flex: 3,
                children: [
                  _Samples(),
                  Gap(),
                  EmdDrop(
                    'Drop the patient list here',
                    sub: 'Excel or CSV, up to 10 MB',
                    action: 'Choose a file',
                    onPressed: _nothing,
                  ),
                  Gap(),
                  EmdDrop('Let go to add it', action: 'Choose a file', over: true, onPressed: _nothing),
                  Gap(),
                  EmdPager(from: 25, of: 312, onChanged: _ignore),
                ],
              ),
              EmdPane(
                flex: 2,
                foot: [EmdButton('Give the bed', onPressed: _nothing)],
                children: [_Beds()],
              ),
            ]),
          ),
        ),
      ],
    ),
  );
}

void _nothing() {}
void _ignore(int from) {}

/// Files on their way, and a letter.
class PapersPage extends StatelessWidget {
  const PapersPage({super.key});

  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('Papers'),
    children: [
      EmdSlab(
        children: [
          EmdUpload('patients.xlsx', words: '62% sent', share: .62, stop: 'Take out patients.xlsx', onStop: _nothing),
          EmdUpload(
            'cbc-report.pdf',
            words: 'Added',
            state: UploadState.done,
            stop: 'Take out cbc-report.pdf',
            onStop: _nothing,
          ),
          EmdUpload(
            'chest-xray.jpg',
            words: 'Not sent. No internet.',
            state: UploadState.failed,
            obj: Obj.photo,
            retry: 'Try again',
            onRetry: _nothing,
            stop: 'Take out chest-xray.jpg',
            onStop: _nothing,
          ),
        ],
      ),
      Gap.slab(),
      EmdProse([
        ProsePart.head('What we keep'),
        ProsePart('Your visits, prescriptions and reports stay with the clinic that wrote them.'),
        ProsePart.part('You can'),
        ProsePart.points(['see everything that is kept about you', 'take it with you as a file']),
        ProsePart.quote('Nobody else sees a report until you say yes.'),
      ]),
    ],
  );
}

class _Beds extends StatelessWidget {
  const _Beds();

  @override
  Widget build(BuildContext context) => EmdPlaces([
    for (final (i, s) in PlaceState.values.indexed) EmdPlace('30${i + 1}', say: 'Bed 30${i + 1}, ${s.name}', state: s),
  ], onOpen: (_) {});
}

class _Samples extends StatelessWidget {
  const _Samples();

  @override
  Widget build(BuildContext context) => EmdTable<(String, String, String)>(
    label: 'Samples',
    columns: [
      EmdCol('Number', (s) => EmdCell(s.$1, strong: true)),
      EmdCol('Test', (s) => EmdCell(s.$2, sub: 'Serum'), flex: 3),
      EmdCol('State', (s) => EmdCell(s.$3, tone: Tone.warn), end: true),
    ],
    rows: const [('4471', 'Potassium', 'Call now'), ('4473', 'Lipids', 'On machine')],
    row: (s) => EmdRow(s.$2, sub: s.$1, value: s.$3, onPressed: () {}),
    isOpen: (s) => s.$1 == '4471',
    onOpen: (_) {},
  );
}
