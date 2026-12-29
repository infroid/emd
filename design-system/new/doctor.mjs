// Doctor app: the screens the audit found missing (AUDIT.md, D2 to D11 and D23), made of the parts of the system. Not in the app yet.
import { Foot, Keys, Page, Pills, Slab, Facts, Timeline, beside, button, fact, field, gap, gapS, gapSlab, head, key, keyItem, obj, pills, row, section, seg, small, status, text, toggle, Buttons, Numbers, Rings, Signs, TalkBar, Days } from './kit.mjs';
import { staff } from './staff.mjs';
const today = 'doctor/dxToday', patient = 'doctor/dxPatient', me = 'doctor/stMe';
const sunita = { pic: 'face-sunita' };

export const screens = [
  // ---- after signing
  { key: 'signed', title: 'Signed prescription', tree: (link) => [
    head('Prescription', link(patient), { sub: 'Signed 12 June, 1:12 PM' }, key('three-dots', 'More')),
    Page(
      row('Sunita Deshmukh, 52', { ...sunita, picSize: 48, sub: 'Penicillin allergy', subTone: 'bad' }), gap,
      Slab(
        row('Metformin 500 mg', { obj: 'tablet', sub: '1 after breakfast, 1 after dinner, 30 days' }),
        row('Glimepiride 1 mg', { obj: 'tablet', sub: '1 before breakfast, 30 days' }),
        row('Telmisartan 40 mg', { obj: 'tablet', sub: '1 in the morning, ongoing' }),
      ), gap,
      Slab(
        row('Type 2 diabetes', { obj: 'stethoscope', sub: 'Diagnosis' }),
        row('HbA1c, lipid profile', { obj: 'lab', sub: 'Tests, in 3 months' }),
        row('Next visit in 14 days', { obj: 'calendar', sub: '26 June' }),
      ),
      section('Versions'),
      Slab(row('Version 1', { icon: 'pen', sub: 'Signed by you' }, status('Now'))), gap,
      small('A signed prescription never changes. A correction makes version 2, and Sunita is told.'),
    ),
    Foot(Buttons(button('Correct it', { kind: 'secondary', icon: 'pencil', href: link('correct') }), button('Print', { icon: 'printer', href: link('print') }))),
  ] },
  { key: 'print', title: 'Print a prescription', tree: (link) => [
    head('Print', link('signed')),
    Page(
      ['Paper', { name: 'Dr. Meera Nair', lines: 'MBBS, MD Medicine, Reg. no. MMC 2009/04/1123', to: 'Sunita Deshmukh, 52, female', date: '12 June 2026', warn: 'Allergy: penicillin', code: 'https://example.com/rx/sample', signed: 'Signed 12 June 2026, 1:12 PM' },
        ['p', {}, 'BP 148/92, weight 68 kg'],
        ['ol', {}, ['li', {}, 'Metformin 500 mg, 1-0-1, after food, 30 days'], ['li', {}, 'Glimepiride 1 mg, 1-0-0, before food, 30 days'], ['li', {}, 'Telmisartan 40 mg, 1-0-0, ongoing']],
        ['p', {}, 'Tests: HbA1c, lipid profile, in 3 months'],
      ], gapSlab,
      seg('Paper', ['A5', 'A4', 'Small roll'], 'A5'), gap,
      Slab(row('Letterhead of the clinic', { icon: 'card-text' }, toggle('Letterhead of the clinic')), row('In Hindi too', { icon: 'translate' }, toggle('In Hindi too', false))),
    ),
    Foot(button('Print 1 page', { icon: 'printer', href: link('signed') })),
  ] },
  { key: 'correct', title: 'Correct a prescription', tree: (link) => [
    head('Correct it', link('signed')),
    Page(
      section('What was wrong?', { first: true }),
      pills('What was wrong?', ['Dose', 'Medicine', 'Days', 'Diagnosis', 'Tests', 'Other'], ['Dose']), gapSlab,
      Slab(
        row('Metformin 500 mg', { obj: 'tablet', sub: '1 after breakfast, 1 after dinner', press: true }),
        row('Glimepiride 1 mg', { obj: 'tablet', fact: 'Was 1 mg, now 2 mg', subTone: 'warn', sub: '1 before breakfast', press: true }),
        row('Telmisartan 40 mg', { obj: 'tablet', sub: '1 in the morning', press: true }),
      ), gapSlab,
      ['Note', { tone: 'warn', title: 'Version 1 was opened by a pharmacy', words: '12 June, 2:05 PM. Call Sunita, too.' }],
    ),
    Foot({ note: 'Sunita and the pharmacy see the new one' }, button('Sign version 2', { icon: 'pen', href: link('signed') })),
  ] },
  // ---- what the check knows and what it does not (D23), and one medicine on two lines (D7)
  { key: 'allergy', title: 'Stopped by an allergy', tree: (link) => [
    head('Prescription', link('doctor/dxRx')),
    Page(
      row('Imran Sheikh, 44', { initials: 'IS', picSize: 48, sub: 'Sulfa allergy', subTone: 'bad' }), gapSlab,
      ['Moment', { small: true, title: 'Cotrimoxazole is a sulfa medicine', words: 'Not added', obj: 'tablet' }], gapSlab,
      Slab(
        row('Sulfa allergy', { icon: 'exclamation-octagon', sub: 'Rash in 2019, told today', href: link(patient) }),
        row('Cotrimoxazole', { icon: 'capsule', sub: 'Family: sulfa' }),
      ), gap,
      ['Button', { words: 'Give it all the same', kind: 'quiet' }],
      small('Asks for your reason and keeps it in the record'),
    ),
    Foot(button('Choose another medicine', { icon: 'search', href: link('doctor/dxRx') })),
  ] },
  { key: 'checked', title: 'What was checked', tree: (link) => [
    head('What was checked', link('doctor/dxRx'), { sub: 'Imran Sheikh, 2 medicines' }),
    Page(
      section('Allergies', { first: true }),
      Slab(
        row('Sulfa', { icon: 'shield-check', sub: 'Family and brands' }, status('No clash', 'ok')),
        row('Contrast dye', { icon: 'exclamation-triangle', sub: 'Not on the list' }, status('Not checked', 'warn')),
      ),
      section('Medicines'),
      Slab(
        row('Same medicine twice', { icon: 'capsule' }, status('No', 'ok')),
        row('Clashes between medicines', { icon: 'exclamation-triangle' }, status('Not checked', 'warn')),
      ), gapSlab,
      Slab(['Check', { words: 'I looked at the two not checked', on: true }]),
    ),
    Foot(button('Go on to sign', { icon: 'pen', href: link('doctor/dxRx') })),
  ] },
  { key: 'twice', title: 'The same medicine twice', tree: (link) => [
    head('Prescription', link('doctor/dxRx'), { sub: 'Sunita Deshmukh' }),
    Page(
      ['Moment', { small: true, title: 'Metformin is on it twice', words: 'Together 2,000 mg a day', obj: 'tablet' }],
      section('Which one stays?'),
      Slab({ choice: true },
        row('Metformin 1,000 mg', { obj: 'tablet', sub: '1 after dinner, added now', picked: true, press: true }),
        row('Metformin 500 mg', { obj: 'tablet', sub: '1 after breakfast, 1 after dinner', picked: false, press: true }),
        row('Both, on purpose', { obj: 'pillbottle', sub: 'Shown to Sunita as one plan', picked: false, press: true }),
      ),
    ),
    Foot({ note: 'The other one stops today' }, button('Keep 1,000 mg', { href: link('doctor/dxRx') })),
  ] },
  // ---- in the visit
  { key: 'vitals', title: 'Vitals of today', tree: (link) => [
    head('Today', link('doctor/dxConsult'), { sub: 'Sunita Deshmukh' }),
    Page(
      beside(field('Upper BP, mmHg', { value: '148' }), field('Lower BP', { value: '92' })), gap,
      beside(field('Pulse', { value: '78' }), field('Oxygen, %', { hint: '98' })), gap,
      beside(field('Weight, kg', { value: '68' }), field('Height, cm', { value: '156' })), gap,
      beside(field('Sugar, mg/dL', { value: '164' }), field('Temperature, °F', { hint: '98.6' })), gapS,
      small('In grey: the last time'), gap,
      field('Complaint', { value: 'Dizzy in the morning for 5 days', lines: 2 }), gap,
      field('What I found', { hint: 'Feet, chest, belly', lines: 2 }), gap,
      ['Button', { words: 'Say it instead', kind: 'quiet', icon: 'mic' }],
    ),
    Foot(button('Save', { href: link('doctor/dxConsult') })),
  ] },
  { key: 'child', title: 'A child', tree: (link) => [
    head('Kavya Rao', link(today), { sub: '8 years, girl' }),
    Page(
      Slab(row('Asha Rao, mother', { initials: 'AR', sub: 'Agrees for Kavya', subTone: 'act' }, key('telephone', 'Call Asha', { kind: 'flat' }))), gapSlab,
      Rings({ columns: 3 },
        ['Ring', { label: 'Weight', number: '24.5', unit: 'kg', tone: 'ok', value: 24.5, lo: 20, hi: 31, min: 12, max: 40, under: 'Usual' }],
        ['Ring', { label: 'Height', number: '126', unit: 'cm', tone: 'ok', value: 126, lo: 117, hi: 137, min: 100, max: 155, under: 'Usual' }],
        ['Ring', { label: 'BMI', number: '15.4', tone: 'ok', value: 15.4, lo: 13, hi: 18, min: 10, max: 24, under: 'Usual' }],
      ),
      section('Growth, weight'),
      Slab({ pad: true }, ['Trend', { series: '15.8 17.6 19.4 21.7 24.5', label: 'Weight from 4 to 8 years, inside the usual range' }], small('From 4 to 8 years, in kg')),
      section('Vaccines', { action: 'All 14' }),
      Slab(
        row('Typhoid', { obj: 'injection', sub: 'Due since May', subTone: 'warn', href: link('vaccine') }, status('Give', 'act')),
        row('Tdap', { obj: 'injection', sub: 'At 10 years', value: '2028' }),
      ), gap,
      ['Note', { icon: 'info-circle', words: 'Dose by weight: 24.5 kg, today' }],
    ),
    Foot(button('Start the visit', { href: link('doctor/dxConsult') })),
  ] },
  { key: 'vaccine', title: 'Give a vaccine', tree: (link) => [
    head('Typhoid', link('child'), { sub: 'Kavya Rao, 24.5 kg' }),
    Page(
      obj('injection'), gapSlab,
      field('Batch', { value: 'TCV 2214' }), gap, field('Good until', { value: 'March 2028' }), gapSlab,
      section('Where?', { first: true }), seg('Where?', ['Left arm', 'Right arm', 'Thigh'], 'Left arm'), gapSlab,
      Slab(['Check', { words: 'Well today, no fever', on: true }], ['Check', { words: 'Asha Rao agrees', on: true }]),
    ),
    Foot({ note: 'Goes onto the vaccine card in the app' }, button('Given', { icon: 'check-lg', href: link('child') })),
  ] },
  { key: 'letters', title: 'Letters', tree: (link) => [
    head('Letters', link(patient), { sub: 'Sunita Deshmukh' }),
    Page(
      Slab(
        row('Sick note', { obj: 'bed', sub: 'Rest until a date', href: link('sickNote') }),
        row('Fitness certificate', { obj: 'shoe', sub: 'Fit for work or school', press: true, value: '₹200' }),
        row('Referral', { obj: 'letter', sub: 'To another doctor, with the summary', press: true }),
      ),
      section('Written before'),
      Slab(row('Referral, eye check', { icon: 'envelope', when: '2 Mar', press: true })),
    ),
  ] },
  { key: 'sickNote', title: 'Sick note', tree: (link) => [
    head('Sick note', link('letters'), { sub: 'Sunita Deshmukh, 52' }),
    Page(
      obj('bed'), gapSlab,
      Slab(row('Rest, days', { icon: 'moon' }, ['Stepper', { value: 3, min: 1, max: 30 }])), gap,
      Slab(row('From', { icon: 'calendar4', value: '12 June', press: true }), row('Back at work', { icon: 'calendar-check', value: '15 June' })), gapSlab,
      field('Reason', { value: 'Under treatment, needs rest', help: 'The illness is named only if Sunita asks for it', lines: 2 }),
    ),
    Foot(button('Sign and print', { icon: 'pen', href: link('letters') })),
  ] },
  // ---- people and time
  { key: 'write', title: 'Write to a patient', tree: (link) => [
    head('Sunita Deshmukh', link(patient), { sub: 'Visit of 12 June', pic: 'face-sunita' }, key('telephone', 'Call Sunita', { kind: 'flat' })),
    Page({ end: true },
      ['When', { words: 'Today' }], gapS,
      ['Bubble', { words: 'I feel dizzy when I get up. Should I stop the new tablet?', note: '4:10 PM, translated from Hindi' }], gapS,
      ['Bubble', { mine: true, words: 'Do not stop it today. Sit for a minute before you stand up. Please send your BP tonight.', note: '4:22 PM, read' }], gapS,
      ['Bubble', { words: '128 over 82, sitting', icon: 'heart-pulse', note: '9:05 PM' }],
      gap,
      Pills({ label: 'Quick answers', slide: true }, ['Pill', { words: 'Good, carry on' }], ['Pill', { words: 'Come tomorrow' }], ['Pill', { words: 'I will call you' }]),
    ),
    TalkBar(key('plus-lg', 'Add'), field('Message', { nameHidden: true, hint: 'Write to Sunita' }), key('send', 'Send', { kind: 'solid' })),
  ] },
  { key: 'block', title: 'Block time', tree: (link) => [
    head('Not in the clinic', link(today)),
    Page(
      seg('How long', ['I am late', 'Some hours', 'Days'], 'Some hours'), gapSlab,
      Days({ label: 'Day' }, ...[['Fri', 12], ['Sat', 13], ['Sun', 14], ['Mon', 15], ['Tue', 16], ['Wed', 17]].map(([weekday, date]) => ['Day', { weekday, date, on: date === 15 }])), gapSlab,
      Slab(row('From', { icon: 'clock', value: '11:00 AM', press: true }), row('To', { icon: 'clock', value: '1:00 PM', press: true })),
      section('4 people have a visit then'),
      Slab({ choice: true }, row('Offer them a new time', { obj: 'calendar', sub: 'They choose in the app or by phone', picked: true, press: true }), row('Move all to Tuesday', { obj: 'clock', sub: 'Same hours', picked: false, press: true })),
      section('They read'),
      ['Bubble', { words: 'Dr. Nair is away on Monday, 11 AM to 1 PM. Please pick another time.' }],
    ),
    Foot(button('Block and tell 4 people', { href: link(today) })),
  ] },
  // ---- what cannot wait
  { key: 'danger', title: 'A dangerous result', tree: (link) => [
    head('Now', link('notices')),
    Page(
      ['Dial', { size: 230, value: 6.2, min: 2.5, max: 7, lo: 3.5, hi: 5.1, tone: 'late', label: 'Potassium 6.2, usual 3.5 to 5.1' }, ['DiscSmall', { words: 'Potassium', tone: 'bad' }], ['DiscNumber', { words: '6.2' }], ['DiscSmall', { words: 'mmol/L' }]], gap,
      row('Rohit Joshi, 61', { pic: 'face-raj', picSize: 48, sub: 'Kidney disease, takes telmisartan' }), gap,
      Keys({ columns: 3 }, keyItem('Test again', { icon: 'eyedropper', press: true }), keyItem('Medicines', { icon: 'capsule', press: true }), keyItem('Ambulance', { icon: 'ambulance', press: true })), gapSlab,
      Slab(row('Lab called', { icon: 'telephone', when: '12:24 PM' }), row('You saw it', { icon: 'eye', when: '12:31 PM' })), gap,
      small('It stays on Today until you write what you did.'),
    ),
    Foot(button('Call Rohit', { icon: 'telephone', kind: 'danger', href: link('dangerDone') })),
  ] },
  { key: 'dangerDone', title: 'What was done', tree: (link) => [
    head('What was done', link('danger'), { sub: 'Rohit Joshi, potassium 6.2' }),
    Page(
      pills('What was done', ['Sent to emergency', 'Test again today', 'Stopped a medicine', 'Nobody answered'], ['Sent to emergency', 'Stopped a medicine'], { many: true }), gapSlab,
      Slab(row('Telmisartan 40 mg', { obj: 'tablet', sub: 'Stopped by you, now', subTone: 'warn', press: true })), gapSlab,
      field('One line', { hint: 'What you told Rohit', lines: 2 }),
    ),
    Foot({ note: 'Rohit, the lab and the record get it' }, button('Close the alert', { href: link(today) })),
  ] },
  { key: 'targets', title: 'Targets and the day 3 question', tree: (link) => [
    head('Follow-up plan', link('doctor/dxRx'), { sub: 'Sunita Deshmukh' }),
    Page(
      section('Targets', { first: true }),
      Slab(
        row('Fasting sugar', { obj: 'glucose', value: 'under 130', press: true }),
        row('BP', { obj: 'cuff', value: 'under 130/80', press: true }),
        row('Add a target', { icon: 'plus', press: true, opens: false }),
      ),
      section('We ask Sunita'),
      Slab(
        row('How are you?', { obj: 'chat', sub: 'On day 3, 15 June', press: true }, toggle('Ask on day 3')),
        row('Sugar log', { obj: 'report', sub: 'Every morning' }, toggle('Sugar log')),
      ), gap,
      small('Only you see the answers. A red flag comes to Now.'),
    ),
    Foot(button('Save', { href: link('doctor/dxRx') })),
  ] },
  ...staff({
    from: today, me, name: 'Dr. Meera Nair', pic: 'face-meera', job: 'Own practice', phone: '+91 90000 01123',
    extra: [field('Registration number', { value: 'MMC 2009/04/1123', readOnly: true, help: 'Checked. To change it, call us' })],
    now: [['Potassium 6.2, Rohit Joshi', 'Lab called, 12:24 PM', { pic: 'face-raj', act: 'Look at it', to: 'danger' }]],
    today: [
      ['Arjun Mehta answered', 'Fever, day 3', { pic: 'face-rohan', subTone: 'warn', news: true, when: '12:40 PM', to: 'doctor/dxInbox' }],
      ['Sunita wrote', 'About the new tablet', { ...sunita, news: true, when: '11:20 AM', to: 'write' }],
      ['2 reports came', 'All in range', { obj: 'lab', news: false, when: '10:40 AM', to: 'doctor/dxReports' }],
      ['Monday is blocked', '4 people chose a new time', { obj: 'calendar', news: false, when: '9:05 AM', to: 'block' }],
    ],
    kinds: [['Dangerous results', 'exclamation-triangle', true, 'Always on'], ['Answers from patients', 'chat-heart'], ['Messages', 'chat-dots'], ['Reports', 'file-medical'], ['Changes in my day', 'calendar4', false]],
    asks: [['Correct a prescription', 'pencil'], ['Print on my letterhead', 'printer'], ['Add my helper', 'person-plus'], ['Take my data with me', 'download']],
  }),
];
