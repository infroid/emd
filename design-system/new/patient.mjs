// Patient app: the screens the audit found missing (AUDIT.md, A1, A2, P1 to P5), made of the parts of the system. Not in the app yet.
import { Buttons, Facts, Foot, Keys, Numbers, Page, Pills, Points, Slab, Timeline, beside, button, fact, field, gap, gapS, gapSlab, head, key, keyItem, obj, pills, row, section, seg, small, status, toggle } from './kit.mjs';
const num = (value, word) => ['Num', { value, word }];

export const screens = [
  // ---- from the clinic into the app
  { key: 'code', title: 'I have a code', tree: (link) => [
    head('I have a code', link('home')),
    Page(
      ['Finder', { label: 'Camera, looking for a code' }], gap,
      ['p', { className: 'title center' }, 'Scan the code from your clinic'], gapS, small('It is on the screen of the doctor, or on paper'), gapSlab,
      field('Or type it', { hint: 'K7Q2 48', icon: 'key' }),
    ),
    Foot(button('Go on', { href: link('codeFound') })),
  ] },
  { key: 'codeFound', title: 'What the code brings', tree: (link) => [
    head('Asha Clinic', link('code')),
    Page(
      ['Who', { name: 'Dr. Arjun Kulkarni', sub: 'Visit of 12 June', pic: 'face-arjun', small: true }], gap,
      Slab(row('Prescription', { obj: 'prescription', sub: '3 medicines' }), row('Tests', { obj: 'lab', sub: 'HbA1c, in 3 months' }), row('Next visit', { obj: 'calendar', sub: '26 June' })),
      section('Whose is it?'),
      ['Slab', { choice: true, label: 'Whose is it?' }, row('Mine', { pic: 'face-aarav', picked: true, press: true }), row('Someone I look after', { obj: 'people', picked: false, press: true })], gapSlab,
      field('Year of birth of the patient', { hint: '1980', help: 'So that nobody else can open it' }),
    ),
    Foot({ note: 'The clinic sees that you have it' }, button('Put it into my records', { href: link('note') })),
  ] },
  // ---- the live queue
  { key: 'queue', title: 'My place in the queue', tree: (link) => [
    head('Asha Clinic', link('clinicVisit'), { sub: 'Dr. Arjun Kulkarni' }, key('telephone', 'Call the clinic', { kind: 'flat' })),
    Page(
      ['Dial', { size: 270, parts: 'done done done now todo todo', label: 'A15: 2 people before you' }, ['DiscSmall', { words: 'You are' }], ['DiscNumber', { words: 'A15' }], ['DiscSmall', { words: 'About 32 minutes', tone: 'act' }]], gap,
      Numbers(num('A12', 'inside now'), num('2', 'before you'), num('1:35 PM', 'about then')), gapSlab,
      Slab(row('The doctor is 25 min late', { obj: 'clock', sub: 'Time above counts it in', subTone: 'warn' }), row('Call me when I am next', { obj: 'bell', sub: '10 minutes before' }, toggle('Call me when I am next'))), gapSlab,
      Keys({ columns: 3 }, keyItem('Way there', { icon: 'geo-alt', press: true }), keyItem('I am here', { icon: 'check-lg', press: true }), keyItem('Cannot come', { icon: 'x-lg', press: true })),
    ),
  ] },
  { key: 'queueWeb', title: 'The queue on the web, without the app', tree: (link) => [
    head('Asha Clinic', undefined, { back: undefined, sub: 'Friday, 12 June' }, key('translate', 'In Hindi', { kind: 'flat' })),
    Page(
      ['Dial', { size: 270, parts: 'done done done now todo todo', label: 'A15: 2 people before you' }, ['DiscSmall', { words: 'You are' }], ['DiscNumber', { words: 'A15' }], ['DiscSmall', { words: 'About 32 minutes', tone: 'act' }]], gap,
      Numbers(num('A12', 'inside now'), num('2', 'before you')), gapSlab,
      ['Note', { tone: 'warn', words: 'Dr. Kulkarni is 25 min late' }], gapSlab,
      Slab(row('Call the clinic', { icon: 'telephone', press: true }), row('Way there', { icon: 'geo-alt', press: true })), gap,
      small('No name stands on this page. It is gone tonight.'),
    ),
    Foot(button('Get the app', { kind: 'quiet', href: link('code') })),
  ] },
  // ---- care for others, and booking
  { key: 'who', title: 'Who is it for?', tree: (link) => [
    head('Who is it for?', link('booking'), { sub: 'Dr. Amita Rao, 16 June' }),
    Page(
      ['Slab', { choice: true, label: 'Who is it for?' }, row('Me', { pic: 'face-aarav', picSize: 48, picked: true, press: true }), row('Ira, 6', { initials: 'IP', picSize: 48, sub: 'Daughter', picked: false, press: true }), row('Raj Patel, 68', { pic: 'face-raj', picSize: 48, sub: 'Father', picked: false, press: true })], gap,
      button('Add someone', { kind: 'quiet', icon: 'person-plus', href: link('addPerson') }), gapSlab,
      section('What is it about?', { first: true }),
      pills('What is it about?', ['Follow-up', 'New problem', 'Report', 'Medicine'], ['Follow-up']), gap,
      field('In your words', { hint: 'May stay empty', lines: 2 }),
    ),
    Foot(button('Go on', { href: link('payment') })),
  ] },
  { key: 'addPerson', title: 'Someone I look after', tree: (link) => [
    head('Add someone', link('who')),
    Page(
      Keys({ columns: 3 }, keyItem('My child', { obj: 'teddy', big: true, on: true, press: true }), keyItem('My parent', { obj: 'people', big: true, press: true }), keyItem('Other', { obj: 'user', big: true, press: true })), gapSlab,
      field('Name', { value: 'Ira Patel' }), gap,
      beside(field('Born', { value: '4 Mar 2020' }), ['div', {}, ['p', { className: 'small' }, 'Sex'], gapS, seg('Sex', ['Girl', 'Boy'], 'Girl')]), gapSlab,
      ['Check', { words: 'I am a parent or guardian of Ira', note: 'You decide about the records until Ira is 18' }],
    ),
    Foot({ note: 'A grown-up with a phone is asked first' }, button('Add Ira', { href: link('person') })),
  ] },
  { key: 'person', title: 'One place for each person', tree: (link) => [
    head('Ira Patel', link('family'), { sub: '6 years' }, key('three-dots', 'More')),
    Page(
      Keys({ columns: 3 }, keyItem('Book a visit', { obj: 'calendar', big: true, href: link('who') }), keyItem('Records', { obj: 'records', big: true, press: true }), keyItem('Medicines', { obj: 'pillbottle', big: true, press: true })), gapSlab,
      Slab({ tone: 'violet' }, row('Typhoid vaccine', { obj: 'injection', sub: 'Due since May', href: link('who') })),
      section('Growing'),
      ['Rings', { columns: 2 }, ['Ring', { label: 'Weight', number: '19.6', unit: 'kg', tone: 'ok', value: 19.6, lo: 16, hi: 25, min: 10, max: 32, under: 'Usual' }], ['Ring', { label: 'Height', number: '114', unit: 'cm', tone: 'ok', value: 114, lo: 106, hi: 123, min: 95, max: 135, under: 'Usual' }]],
      section('So far'),
      Slab(row('Fever, Dr. Joseph', { obj: 'stethoscope', when: '2 Apr', press: true }), row('Vaccine card', { obj: 'vial', sub: '11 of 14 given', press: true })),
    ),
  ] },
  // ---- the visit
  { key: 'clinicVisit', title: 'A visit at the clinic', tree: (link) => [
    head('', link('appointments'), {}, key('three-dots', 'More')),
    Page(
      ['Who', { name: 'Dr. Arjun Kulkarni', sub: 'Asha Clinic, Kothrud', pic: 'face-arjun' }], gap,
      Numbers(num('26 Jun', 'Friday'), num('10:15 AM', 'come at 10:05'), num('A6', 'your number')), gapSlab,
      Keys({ columns: 3 }, keyItem('Way there', { obj: 'pin', big: true, press: true }), keyItem('Call the clinic', { obj: 'phone', big: true, press: true }), keyItem('Move or cancel', { obj: 'calendar', big: true, press: true })), gapSlab,
      Slab(row('12 Paud Road, Kothrud', { icon: 'geo-alt', sub: '2.4 km, first floor, lift' }), row('₹500, at the clinic', { icon: 'upi', sub: 'UPI, card or cash' })), gapSlab,
      ['Signs', {}, ['Sign', { words: 'Old reports', obj: 'report' }], ['Sign', { words: 'Your medicines', obj: 'pillbottle' }], ['Sign', { words: 'ABHA card', obj: 'abha' }]],
    ),
    Foot(button('See the queue', { href: link('queue') })),
  ] },
  { key: 'note', title: "The doctor's note", tree: (link) => [
    head('Your visit', link('ehr'), { sub: '12 June, Dr. Arjun Kulkarni' }, key('share', 'Share')),
    Page(
      ['Moment', { small: true, title: 'Sugar is still too high', words: 'One new tablet. Come again in 14 days.', obj: 'glucose' }], gapSlab,
      section('What to do', { first: true }),
      Slab(row('New: Glimepiride 1 mg', { obj: 'tablet', sub: '1 before breakfast', subTone: 'act', href: link('rx') }), row('Fasting sugar', { obj: 'glucose', sub: 'Every morning, target under 130', href: link('track') }), row('HbA1c, lipid profile', { obj: 'lab', sub: 'In 3 months', press: true })),
      section('What the doctor wrote'),
      ['Slab', { pad: true }, Facts(fact('Complaint', 'Dizzy, 5 days'), fact('BP', '148/92', { tone: 'warn' }), fact('Weight', '68 kg'), fact('Diagnosis', 'Type 2 diabetes'))], gap,
      ['Note', { tone: 'bad', title: 'Go to a hospital', words: 'if you faint, or sugar is under 70 and food does not help' }], gapSlab,
      Slab(row('As a PDF, signed', { obj: 'pdf', press: true, acts: true })),
    ),
    Foot(button('Ask about this visit', { kind: 'secondary', icon: 'chat-dots', href: link('chat') })),
  ] },
  { key: 'near', title: 'Doctors near me', tree: (link) => [
    head('Doctors near me', link('doctors')),
    Page(
      ['Search', { hint: 'Name, problem or clinic' }], gap,
      Pills({ label: 'Choose', slide: true }, ['Pill', { words: 'Pune', icon: 'geo-alt', iconAfter: 'chevron-down' }], ['Pill', { words: 'Today', on: true }], ['Pill', { words: 'Marathi', on: false }], ['Pill', { words: 'Woman', on: false }]), gap,
      Slab(
        row('Dr. Arjun Kulkarni', { pic: 'face-arjun', picSize: 72, fact: 'Today, 6:00 PM', subTone: 'act', sub: 'General, Asha Clinic, 2.4 km\nHindi, Marathi, English', value: '₹500', href: link('docProfile') }),
        row('Dr. Meera Nair', { pic: 'face-meera', picSize: 72, fact: 'Today, 5:15 PM', subTone: 'act', sub: 'General, Nair Family Clinic, 3.1 km\nHindi, Malayalam', value: '₹400', href: link('docProfile') }),
        row('Dr. Amita Rao', { pic: 'face-amita', picSize: 72, fact: 'Tomorrow, 4:30 PM', subTone: 'act', sub: 'Heart, 5.8 km\nHindi, Kannada', value: '₹600', href: link('docProfile') }),
      ), gap,
      small('Nearest first. No stars, no paid places.'),
    ),
  ] },
];
