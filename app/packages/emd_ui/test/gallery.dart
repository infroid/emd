import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'gallery_work.dart';

/// Every shared part, laid out as small screens. `gallery_test.dart` opens each; the pictures script draws them.
final Map<String, WidgetBuilder> gallery = {
  'home': (_) => const _Home(),
  'rows': (_) => const _Rows(),
  'choose': (_) => const _Choose(),
  'typing': (_) => const _Typing(),
  'charts': (_) => const _Charts(),
  'rings': (_) => const _RingsPage(),
  'body': (_) => const _Body(),
  'ways': (_) => const _Ways(),
  'moments': (_) => const _Moments(),
  'sos': (_) => const _Sos(),
  'talk': (_) => const _Talk(),
  'states': (_) => const _States(),
  'work': (_) => const WorkPage(),
  'papers': (_) => const PapersPage(),
  'camera': (_) => const EmdNight(child: _Camera()),
  'call': (_) => const EmdNight(child: _Call()),
};

void _nothing() {}

class _Home extends StatelessWidget {
  const _Home();
  @override
  Widget build(BuildContext context) => TabBarRoom(
    room: 80,
    child: Stack(
      children: [
        const EmdPage(
          head: EmdBigHead(
            'Friday',
            over: 'Good afternoon, Asha',
            trailing: EmdKey(EmdIcons.bell, label: 'Notifications, 2 new', news: true, onPressed: _nothing),
          ),
          children: [
            EmdSearch('Search records, doctors, medicines', onOpen: _nothing),
            Gap(),
            EmdDial.parts(
              [RingPart.done, RingPart.done, RingPart.todo],
              label: 'Metformin, 500 mg at 9 PM. 2 of 3 taken. Mark taken',
              onPressed: _nothing,
              children: [
                EmdObject(Obj.capsule, size: 54),
                DiscTitle('Metformin'),
                DiscSmall('500 mg, 9 PM'),
                DiscAction('Mark taken'),
              ],
            ),
            Gap.group(),
            EmdKeys([
              KeyItem('Upload', icon: EmdIcons.upload, onPressed: _nothing),
              KeyItem('Book', icon: EmdIcons.calendarPlus, onPressed: _nothing),
              KeyItem('Refill', icon: EmdIcons.capsule, onPressed: _nothing, news: true),
              KeyItem('ABHA', icon: EmdIcons.qrCode, onPressed: _nothing, on: true),
            ]),
            EmdSection('Next', action: 'All 3', onAction: _nothing),
            EmdSlab(
              children: [
                EmdRow(
                  'Dr Rao',
                  sub: 'Video visit',
                  lead: EmdAvatar('VR', size: 42),
                  value: 'Mon',
                  unit: '10:30',
                  onPressed: _nothing,
                ),
                EmdRow(
                  'Lipid panel',
                  sub: 'LDL above range',
                  subTone: Tone.warn,
                  icon: EmdIcons.fileEarmarkMedical,
                  onPressed: _nothing,
                ),
              ],
            ),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: EmdTabBar(
            at: 0,
            onChanged: (_) {},
            items: const [
              TabItem('Home', icon: EmdIcons.house),
              TabItem('Records', icon: EmdIcons.folder2),
              TabItem('SOS'),
              TabItem('Doctors', icon: EmdIcons.stethoscope, news: true),
              TabItem('You', icon: EmdIcons.person),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Rows extends StatelessWidget {
  const _Rows();
  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead(
      'Medicines',
      sub: '4 active',
      leading: EmdBack(label: 'Back'),
      trailing: [EmdKey(EmdIcons.plusLg, label: 'Add', onPressed: _nothing)],
    ),
    foot: const EmdFoot(
      note: 'Free to cancel until 9 AM',
      children: [
        EmdButtons([EmdButton.secondary('Change', onPressed: _nothing), EmdButton('Pay ₹549', onPressed: _nothing)]),
      ],
    ),
    children: [
      EmdSlab(
        children: [
          const EmdRow(
            'Metformin',
            sub: '500 mg, twice a day',
            obj: Obj.capsule,
            value: '12',
            unit: 'left',
            onPressed: _nothing,
          ),
          EmdRow(
            'Reminders',
            icon: EmdIcons.bell,
            end: EmdSwitch(on: true, onChanged: (_) {}, label: 'Reminders'),
          ),
          EmdRow(
            'Marketing',
            icon: EmdIcons.envelope,
            end: EmdSwitch(on: false, onChanged: (_) {}, label: 'Marketing'),
          ),
          const EmdRow('Lipid panel', icon: EmdIcons.fileMedical, when: '9:02 AM', onPressed: _nothing),
          const EmdRow('Refill now', icon: EmdIcons.bag, acts: true, onPressed: _nothing),
          const EmdRow(
            'Dr Menon',
            fact: 'Today, 4:30 PM',
            sub: 'Heart, ₹600',
            lead: EmdAvatar('SM'),
            onPressed: _nothing,
          ),
          const EmdRow('Two kinds of record', end: EmdStatus('New'), opens: true, onPressed: _nothing),
          const EmdRow('Delete account', icon: EmdIcons.trash, danger: true, onPressed: _nothing),
          const EmdRow(
            'Vitamin D',
            sub: 'Overdue since 8 AM',
            subTone: Tone.bad,
            end: EmdStatus('Late', tone: Tone.bad),
          ),
        ],
      ),
      const Gap.slab(),
      const EmdSlab(
        choice: true,
        label: 'Payment',
        children: [
          EmdRow('UPI', sub: 'asha@okbank', icon: EmdIcons.upi, picked: true, onPressed: _nothing),
          EmdRow('Cash', value: '₹120', valueSub: 'lowest', icon: EmdIcons.cash, picked: false, onPressed: _nothing),
          EmdRow('Card', icon: EmdIcons.creditCard, picked: false, onPressed: _nothing),
        ],
      ),
      const Gap.slab(),
      const EmdSlab.pad(
        children: [
          EmdFactLines([
            FactLine('Visit', '₹500'),
            FactLine('Platform fee', '₹49'),
            FactLine('Total', '₹549'),
          ], total: true),
        ],
      ),
      const Gap(),
      const EmdMore('Details', children: [Words.small('Order 1042')]),
      const EmdMore('Fees show before you pay', obj: Obj.receipt, children: [Words.small('Refunds too')]),
      const EmdMore(
        'More',
        open: true,
        icon: EmdIcons.infoCircle,
        children: [Words.small('Order 1042, packed by Maple Pharmacy.')],
      ),
    ],
  );
}

class _Choose extends StatelessWidget {
  const _Choose();
  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead('Book', leading: EmdBack(label: 'Back')),
    children: [
      EmdSeg<int>(
        label: 'Kind',
        chosen: 1,
        onChanged: (_) {},
        options: const [(0, 'Clinic'), (1, 'Video'), (2, 'Home')],
      ),
      const Gap.slab(),
      EmdDays<int>(
        label: 'Day',
        chosen: 1,
        onChanged: (_) {},
        days: const [
          DayItem(0, weekday: 'Fri', date: '12', say: 'Friday 12 June, nothing free', off: true),
          DayItem(1, weekday: 'Sat', date: '13', say: 'Saturday 13 June'),
          DayItem(2, weekday: 'Mon', date: '15', say: 'Monday 15 June'),
          DayItem(3, weekday: 'Tue', date: '16', say: 'Tuesday 16 June'),
          DayItem(4, weekday: 'Wed', date: '17', say: 'Wednesday 17 June'),
        ],
      ),
      const Gap.slab(),
      EmdTimes<int>(
        label: 'Time',
        chosen: 2,
        onChanged: (_) {},
        partOf: (n) => n < 5 ? DayPart.morning : DayPart.midday,
        times: const [
          (value: 1, words: '9:00', off: false),
          (value: 2, words: '9:30', off: false),
          (value: 3, words: '10:00', off: true),
          (value: 4, words: '10:30', off: false),
          (value: 5, words: '12:00', off: false),
        ],
      ),
      const Gap(),
      EmdPills<String>(
        label: 'Filter',
        slide: true,
        chosen: const {'Labs'},
        onChanged: (_) {},
        options: const [('All', 'All'), ('Labs', 'Labs'), ('Scans', 'Scans'), ('Notes', 'Notes'), ('Bills', 'Bills')],
      ),
      EmdPills<String>(
        label: 'Signs',
        chosen: const {'Fever', 'Cough'},
        onChanged: (_) {},
        options: const [('Fever', 'Fever'), ('Cough', 'Cough'), ('Headache', 'Headache'), ('Tired', 'Tired')],
      ),
      const Gap(),
      EmdPills<String>(
        label: 'Topics',
        chosen: null,
        onChanged: (_) {},
        options: const [('A visit', 'A visit'), ('A payment', 'A payment')],
      ),
      const Gap(),
      const Words.small('Works for 9:41', digits: true),
      const Gap.slab(),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          EmdStepper(value: 2, onChanged: (_) {}, less: 'Less', more: 'More'),

          EmdStepper(value: 0, onChanged: (_) {}, less: 'Less', more: 'More'),
        ],
      ),
      const Gap(),
      EmdSlider(value: 4, onChanged: (_) {}, label: 'Pain', say: (v) => '$v of 10'),
      EmdCheck('Share my allergies with this doctor', on: true, onChanged: (_) {}),
      EmdCheck('I agree to the notice', note: 'Needed to go on', wrong: true, on: false, onChanged: (_) {}),
      EmdPillsOff(
        label: 'Allergies',
        options: const [('Penicillin', 'Penicillin'), ('Peanuts', 'Peanuts')],
        say: (words) => 'Remove $words',
        onOff: (_) {},
      ),
    ],
  );
}

class _Typing extends StatelessWidget {
  const _Typing();
  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead('You', leading: EmdBack(label: 'Back')),
    foot: const EmdFoot(
      children: [
        EmdButton('Save', onPressed: null),
        EmdButton.quiet('Not now', onPressed: _nothing),
      ],
    ),
    children: [
      const EmdWho(initials: 'AK', name: 'Asha Kulkarni', small: true),
      const Gap(),
      const EmdSearch('Search'),
      const Gap(),
      const EmdField('Name', start: 'Asha Menon'),
      const Gap(),
      const EmdField('Mobile number', hint: '98765 43210', help: 'We send a code to it'),
      const Gap(),
      const EmdField('Email', start: 'asha@', error: 'Add the part after @'),
      const Gap(),
      const EmdPicker('Blood group', value: 'B+', onPressed: _nothing),
      const Gap(),
      const EmdField('Note', lines: 3, hint: 'Anything the doctor should know'),
      const Gap(),
      EmdOtp(
        label: '6 digit code',
        autofocus: false,
        onChanged: (_) {},
        controller: TextEditingController(text: '482'),
      ),
    ],
  );
}

class _Charts extends StatelessWidget {
  const _Charts();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('Blood pressure', leading: EmdBack(label: 'Back')),
    children: [
      EmdBig('128/84', unit: 'mmHg', over: 'A little high', tone: Tone.warn),
      Gap(),
      EmdBig('1:40', unit: 'PM', over: 'Estimated time', center: true),
      Gap(),
      EmdTrend([122, 126, 124, 131, 129, 133, 128], lo: 110, hi: 130, label: 'Seven days'),
      Gap.group(),
      EmdFacts([('6,240', 'steps'), ('7 h 10', 'sleep'), ('72', 'pulse')]),
      Gap.slab(),
      EmdTrack(.3, label: '30 percent', low: true),
      Gap(),
      EmdTrack(.7, label: '70 percent'),
      Gap.slab(),
      EmdBars([5, 7, 8, 4, 6, 9, 7], goal: 6, label: 'Steps', height: 90),
      Gap.slab(),
      EmdBeads([1, 1, .5, 1, 0, null, null], words: ['M', 'T', 'W', 'T', 'F', 'S', 'S'], label: 'This week'),
    ],
  );
}

class _Moments extends StatelessWidget {
  const _Moments();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('Order', leading: EmdBack(label: 'Close', close: true)),
    foot: EmdFoot(children: [EmdButton('Track the order', onPressed: _nothing)]),
    children: [
      EmdSteps(at: 2, of: 4, label: 'Step 2 of 4'),
      EmdMoment('On its way', obj: Obj.scooter, words: 'Maple Pharmacy brings it between 5 and 6 PM.'),
      Gap(),
      EmdWait('Waiting for the answer', center: true),
      Gap(),
      EmdSlab.pad(
        children: [
          EmdTimeline([
            Stop('Packed', sub: '12:40 PM'),
            Stop('On the road', sub: 'Ravi, 2 km away', state: StopState.now),
            Stop('At your door', state: StopState.todo),
          ]),
        ],
      ),
      Gap(),
      EmdQr('https://example.org/card/91-0000-0000-0000', label: 'QR code', size: 130),
      Gap(),
      EmdDone(size: 72),
    ],
  );
}

class _Sos extends StatelessWidget {
  const _Sos();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdBigHead('Emergency'),
    children: [
      Gap(),
      SosDome(
        words: 'SOS',
        sub: 'Hold 3 seconds',
        subHeld: 'Let go to cancel',
        label: 'SOS',
        onHeld: _nothing,
        onTapped: _nothing,
        onAsked: _nothing,
      ),
      Gap.group(),
      EmdSlab.pad(tone: SlabTone.red, children: [Words.title('Ambulance in 6 min'), Words.small('KA 01 AB 1234')]),
      Gap.slab(),
      EmdNote(
        'Location is off. We cannot tell the ambulance where you are.',
        title: 'Turn on location',
        tone: Tone.bad,
      ),
      Gap(),
      EmdNote('Your card shows your blood group on the lock screen.', tone: Tone.warn),
      Gap(),
      EmdPoints([
        (EmdIcons.telephone, 'Calls 108'),
        (EmdIcons.geoAlt, 'Shares where you are'),
        (EmdIcons.people, 'Tells your family'),
      ]),
    ],
  );
}

class _Talk extends StatelessWidget {
  const _Talk();
  @override
  Widget build(BuildContext context) => const EmdPage(
    fromEnd: true,
    head: EmdHead(
      'Dr Rao',
      face: EmdAvatar('VR', size: 34),
      sub: 'Usually answers in 2 h',
      leading: EmdBack(label: 'Back'),
    ),
    foot: EmdTalkBar(
      before: [EmdKey(EmdIcons.paperclip, label: 'Attach', onPressed: _nothing)],
      field: EmdField('Message', nameHidden: true, hint: 'Message'),
      after: [EmdKey(EmdIcons.send, label: 'Send', kind: KeyKind.solid, onPressed: _nothing)],
    ),
    children: [
      EmdWho(initials: 'VR', name: 'Dr Vikram Rao', sub: 'Cardiologist, Lakeside Clinic'),
      Gap(),
      EmdWhen('Today'),
      Gap(),
      EmdBubble('How is the new dose?', note: '9:10 AM'),
      Gap(),
      EmdBubble('Fine, no dizziness since Monday.', mine: true, note: '9:12 AM, seen'),
      Gap(),
      EmdBubble('readings.pdf', icon: EmdIcons.paperclip, mine: true, note: '9:13 AM, sent'),
    ],
  );
}

class _States extends StatelessWidget {
  const _States();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('States', leading: EmdBack(label: 'Back')),
    children: [
      EmdStateLine.offline('Offline. Saved copy from 9:40 AM', action: 'Try again', onAction: _nothing),
      EmdLoading('Loading your medicines…', slow: 'Taking longer than usual', rows: 2),
      Gap.slab(),
      EmdError(
        'Payment did not go through',
        words: 'No money was taken.',
        retry: 'Try again',
        onRetry: _nothing,
        back: 'Back',
        onBack: _nothing,
      ),
      EmdEmpty(
        'No bills yet',
        icon: EmdIcons.receipt,
        words: 'Bills from your visits show up here.',
        action: 'Add a bill',
        onAction: _nothing,
      ),
    ],
  );
}

class _Camera extends StatelessWidget {
  const _Camera();
  @override
  Widget build(BuildContext context) => const EmdPage.whole(
    head: EmdHead('Scan', leading: EmdBack(label: 'Back')),
    body: Center(child: EmdFinder(label: 'Camera')),
    foot: EmdFoot(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 14,
          children: [
            EmdKey(EmdIcons.mic, label: 'Mute', on: false, size: 56, onPressed: _nothing),
            EmdKey(EmdIcons.cameraVideo, label: 'Camera', on: true, size: 56, onPressed: _nothing),
            EmdKey(EmdIcons.telephoneX, label: 'Hang up', kind: KeyKind.end, size: 56, onPressed: _nothing),
          ],
        ),
      ],
    ),
  );
}

class _Call extends StatelessWidget {
  const _Call();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead('Call', leading: EmdBack(label: 'Back')),
    children: [
      Center(child: EmdFace('AR', pic: Obj.faceAmita, size: 200)),
      Gap(),
      Center(child: EmdFace('AR', size: 128)),
      Gap(),
      EmdFinder.wide(
        label: 'Your camera picture',
        child: EmdAvatar.large('AS', pic: Obj.faceAarav),
      ),
      Gap(),
      Center(
        child: EmdSelf(label: 'Your camera is off', child: Ic(EmdIcons.cameraVideoOff)),
      ),
    ],
  );
}

class _RingsPage extends StatelessWidget {
  const _RingsPage();
  @override
  Widget build(BuildContext context) => const EmdPage(
    head: EmdHead(
      'Medicines',
      leading: EmdBack(label: 'Back', onPressed: _nothing),
      trailing: [EmdKey.letters('EN', label: 'Show in English', onPressed: _nothing)],
    ),
    children: [
      EmdDoseDay(
        {DayPart.morning: '1', DayPart.night: '1'},
        label: 'One in the morning, one at night',
        names: {
          DayPart.morning: 'Morning',
          DayPart.midday: 'Midday',
          DayPart.evening: 'Evening',
          DayPart.night: 'Night',
        },
      ),
      EmdUnder('2 of 3 taken', onPressed: _nothing),
      EmdDial.gauge(
        124,
        min: 80,
        max: 160,
        lo: 90,
        hi: 130,
        size: 236,
        label: 'Blood pressure, 124/79',
        children: [DiscNumber('124/79'), DiscSmall('mmHg')],
      ),
      Gap.group(),
      EmdDial.plain(
        label: 'Add a medicine',
        onPressed: _nothing,
        children: [EmdObject(Obj.pillbottle, size: 84), DiscAction('Add a medicine')],
      ),
      EmdDial.plain(label: '18 tablets left', children: [DiscNumber('18'), DiscSmall('tablets left')]),
      Gap.group(),
      EmdRings([
        RingItem(
          'Oxygen',
          number: '97',
          unit: '%',
          fill: RingGauge(97, min: 80, max: 100, lo: 94),
          onPressed: _nothing,
        ),
        RingItem('Taken', obj: Obj.calendar, fill: RingShare(.9), onPressed: _nothing),
        RingItem('Order', number: '12', unit: 'days'),
        RingItem('Metformin', sub: '9 PM', obj: Obj.pillbottle, onPressed: _nothing),
        RingItem('Glucose', number: '118', unit: 'mg/dL', tone: RingPart.watch, onPressed: _nothing),
        RingItem('Heart rate', number: '72', unit: 'bpm', onPressed: _nothing),
        RingItem('Steps', number: '4,210', onPressed: _nothing),
        RingItem('Heart', sub: '76', subTone: Tone.muted, tone: RingPart.watch, obj: Obj.heart, onPressed: _nothing),
      ]),
      Gap.group(),
      EmdSlab(
        children: [
          EmdRow(
            'Dr. Asha Menon',
            sub: '4:30 PM, video',
            lead: EmdAvatar('AM'),
            end: EmdLeaf(day: '12', month: 'Jun'),
            news: true,
            onPressed: _nothing,
          ),
          EmdRow('Sugar test', sub: 'Pending', lead: EmdLeaf.icon(EmdIcons.hourglassSplit), onPressed: _nothing),
          EmdRow(
            'Metformin 500 mg',
            obj: Obj.tablet,
            under: [
              WordParts.small([WordPart('1 tablet, '), WordPart('new dose', strong: true, tone: Tone.warn)]),
            ],
            onPressed: _nothing,
          ),
          EmdRow(
            'Cholesterol',
            obj: Obj.lab,
            end: EmdMiniDial.end(tone: RingPart.watch),
            onPressed: _nothing,
          ),
          EmdRow(
            'Lakeside Hospital',
            sub: 'Lipid panel',
            lead: EmdAvatar('LH'),
            end: EmdObject(Obj.lab, size: 32),
            opens: true,
            onPressed: _nothing,
          ),
          EmdRow(
            'Maple',
            sub: 'Fastest',
            lead: EmdMiniDial(flat: true, size: 64, number: '45', unit: 'min', fill: RingShare(.3)),
            onPressed: _nothing,
          ),
        ],
      ),
    ],
  );
}

class _Body extends StatelessWidget {
  const _Body();
  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead('Body map'),
    foot: EmdFoot(
      children: [
        EmdViews(
          [
            for (final view in const ['Skin', 'Muscles', 'Bones', 'Organs', 'Vessels', 'Nerves', 'Lymph'])
              ViewItem(
                view,
                picture: AssetImage('assets/obj/${Obj.heart.file}', package: 'emd_ui'),
                watch: view == 'Organs',
              ),
          ],
          chosen: 3,
          onChosen: (_) {},
          label: 'Ways to see the body',
        ),
      ],
    ),
    children: [
      EmdBody([
        for (final shape in BodyShape.values)
          BodySpot(
            shape,
            say: shape.name,
            on: shape == BodyShape.lungs,
            watch: shape == BodyShape.heart,
            onPressed: _nothing,
          ),
      ], label: 'Body, front view'),
    ],
  );
}

class _Ways extends StatefulWidget {
  const _Ways();
  @override
  State<_Ways> createState() => _WaysState();
}

class _WaysState extends State<_Ways> {
  int _hour = 8;

  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead(
      'Share',
      leading: EmdBack(label: 'Back', onPressed: _nothing),
    ),
    children: [
      const EmdWay(
        from: WayEnd('You', initials: 'AS'),
        to: WayEnd('Dr. Menon', initials: 'AM', sub: 'Not checked', tone: Tone.warn),
        ride: Obj.report,
        label: 'Three reports go from you to Dr. Menon',
      ),
      const Gap.group(),
      const EmdSigns([
        SignItem('View only', obj: Obj.lock),
        SignItem('24 hours', obj: Obj.clock),
        SignItem('Stop any time', obj: Obj.shield),
      ]),
      const Gap.group(),
      EmdWheels([
        Wheel(
          label: 'Hour',
          items: [for (var h = 1; h <= 12; h++) '$h'],
          at: _hour,
          onChanged: (at) => setState(() => _hour = at),
        ),
        Wheel(label: 'Minute', items: const ['00', '15', '30', '45'], at: 1, onChanged: (_) {}),
      ]),
    ],
  );
}
