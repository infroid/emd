// Reception app: the screens the audit found missing (AUDIT.md, R1 to R16), made of the parts of the system. Not in the app yet.
import { Buttons, Days, Facts, Foot, Keys, Page, Pills, Slab, Seg, beside, button, fact, field, gap, gapS, gapSlab, head, key, keyItem, obj, pills, row, section, seg, small, status, toggle } from './kit.mjs';
import { staff } from './staff.mjs';
const queue = 'desk/fdToday', week = 'desk/fdWeek', person = 'desk/fdPerson', me = 'desk/stMe';
const arjun = { pic: 'face-arjun', picSize: 48 };

export const screens = [
  // ---- people
  { key: 'find', title: 'Find a patient', tree: (link) => [
    head('Find a patient', link(queue)),
    Page(
      ['Search', { value: '04417', hint: 'Name, phone or token' }],
      section('2 people on this phone'),
      Slab(row('Sushma Kadam, 52', { initials: 'SK', sub: 'Last visit 12 Nov', href: link(person) }, status('A15', 'act')), row('Rohan Kadam, 24', { initials: 'RK', sub: 'Last visit 2 Aug', href: link(person) })),
      section('Looked up before'),
      Slab(row('Meena Joshi, 44', { initials: 'MJ', sub: 'In the queue, A12', href: link(person) }), row('Lata Pawar, 67', { initials: 'LP', sub: 'In the queue, A14', href: link(person) })), gap,
      small('Every search is written down.'),
    ),
    Foot(button('Add a new person', { kind: 'secondary', icon: 'person-plus', href: link('newPerson') })),
  ] },
  { key: 'newPerson', title: 'New person', tree: (link) => [
    head('New person', link('find')),
    Page(
      field('Phone number', { value: '90000 07731' }), gap, field('Name', { value: 'Tanvi More' }), gap,
      beside(field('Age', { value: '6' }), ['div', {}, ['p', { className: 'small' }, 'Sex'], gapS, seg('Sex', ['Girl', 'Boy'], 'Girl')]),
      section('Under 18: who is with them?'),
      Slab(row('Pooja More, mother', { initials: 'PM', sub: 'Same phone number', press: true }, status('Agrees', 'act'))), gap,
      field('Why are they here?', { value: 'Fever since yesterday' }),
    ),
    Foot({ note: 'Name, phone, age and sex are enough' }, button('Give a token', { href: link('desk/fdToken') })),
  ] },
  // ---- bookings
  { key: 'calendar', title: 'Book for a later day', tree: (link) => [
    head('Book a visit', link(week), { sub: 'Lata Pawar' }),
    Page(
      row('Dr. Arjun Kulkarni', { ...arjun, sub: 'Asked for: in 14 days', subTone: 'act' }), gap,
      ['Slab', { pad: true }, ['Month', { name: 'June 2026', first: 0, days: 30, today: 12, on: 26, full: '19 24', off: '14 21 28' }]], gapSlab,
      section('Friday, 26 June', { first: true }),
      ['Slab', { pad: true, choice: true, label: 'Time' }, ['Times', { part: 'sun' }, ...['10:00 AM', '10:15 AM', '11:30 AM'].map((w, i) => ['Time', { words: w, on: i === 1 }])], ['Times', { part: 'sunset' }, ...['5:15 PM', '6:00 PM', '6:45 PM'].map((w) => ['Time', { words: w }])]],
    ),
    Foot(button('Book 10:15 AM', { href: link('booked') })),
  ] },
  { key: 'booked', title: 'Booked, with a slip', tree: (link) => [
    head('Booked', link(week)),
    Page(
      ['Moment', { title: '26 June, 10:15 AM', words: 'Lata Pawar, with Dr. Kulkarni', obj: 'calendar', small: true }], gap,
      Slab(row('+91 90000 05520', { icon: 'telephone', sub: 'We call this number if it changes' }, key('pencil', 'Change the number', { kind: 'flat' }))), gapSlab,
      Keys({ columns: 3 }, keyItem('Print a slip', { obj: 'printer', big: true, press: true }), keyItem('Show the code', { obj: 'scan', big: true, press: true }), keyItem('Move or cancel', { obj: 'calendar', big: true, press: true })), gap,
      ['Note', { icon: 'info-circle', words: 'One open booking for each person' }],
    ),
    Foot(button('Done', { href: link(week) })),
  ] },
  // ---- money
  { key: 'receipt', title: 'Receipt', tree: (link) => [
    head('Receipt', link(queue), { sub: 'No. 2214' }),
    Page(
      ['Big', { value: '₹500', over: 'Farhan Qureshi, A13', center: true }], gap,
      Slab({ pad: true }, Facts(fact('Visit, Dr. Arjun Kulkarni', '₹500'), fact('Paid by UPI', '12 June, 12:41 PM'), fact('Reference', '4471 0092'), fact('Paid', '₹500', { total: true }))), gapSlab,
      Slab(row('Send it to the app', { icon: 'phone', sub: 'Farhan has the app' }, toggle('Send it to the app'))),
    ),
    Foot(Buttons(button('Give back', { kind: 'secondary', href: link('refund') }), button('Print', { icon: 'printer', href: link(queue) }))),
  ] },
  { key: 'refund', title: 'Give money back', tree: (link) => [
    head('Give money back', link('receipt'), { sub: 'Farhan Qureshi, ₹500 by UPI' }),
    Page(
      ['Big', { value: '₹500', center: true, over: 'All of it' }], gap, seg('How much', ['All', 'Half', 'Other'], 'All'),
      section('Why?'), pills('Why?', ['Did not see the doctor', 'Paid twice', 'Wrong amount', 'Other'], ['Did not see the doctor']), gapSlab,
      ['Note', { icon: 'info-circle', words: 'Over ₹300, the owner says yes first' }],
    ),
    Foot(button('Ask the owner', { href: link('receipt') })),
  ] },
  { key: 'newBill', title: 'New bill', tree: (link) => [
    head('New bill', link('hospitalDesk/blBills')),
    Page(
      row('Vikas Patil, 68', { initials: 'VP', picSize: 48, sub: 'File 0311', href: link('find') }), gap,
      Slab(
        row('Visit, first', { obj: 'stethoscope', value: '₹600' }, key('x-lg', 'Take out', { kind: 'flat' })),
        row('ECG', { obj: 'heartmonitor', value: '₹350' }, key('x-lg', 'Take out', { kind: 'flat' })),
        row('Dressing, small', { obj: 'bandage', value: '₹250' }, key('x-lg', 'Take out', { kind: 'flat' })),
        row('Add from the price list', { icon: 'plus', opens: false, href: link('priceList') }),
      ), gap,
      Slab({ pad: true }, Facts(fact('Discount', 'None', { tone: 'act' }), fact('Total', '₹1,200', { total: true }))),
    ),
    Foot(button('Take ₹1,200', { href: link('hospitalDesk/blBill') })),
  ] },
  { key: 'priceList', title: 'Add from the price list', tree: (link) => [
    head('Price list', link('newBill')),
    Page(
      ['Search', { hint: 'Test, visit or care' }], gap,
      pills('Kind', ['Visits', 'Tests', 'Care', 'Papers'], ['Tests'], { slide: true }), gap,
      Slab(...[['HbA1c', 'lab', '₹450'], ['Lipid profile', 'lab', '₹600'], ['Sugar, fasting', 'glucose', '₹80'], ['Chest X-ray', 'xray', '₹500']].map(([t, o, v], i) => row(t, { obj: o, value: v, picked: i === 0, many: true, press: true }))),
    ),
    Foot(button('Add 1, ₹450', { href: link('newBill') })),
  ] },
  { key: 'sale', title: 'Counter sale', tree: (link) => [
    head('Counter sale', link('pharmacy/pmQueue')),
    Page(
      ['Search', { hint: 'Name or scan the box' }], gap,
      Slab(
        row('ORS sachets', { obj: 'water', sub: '₹22 each' }, ['Stepper', { value: 2, min: 0 }]),
        row('Paracetamol', { obj: 'tablet', sub: '₹18 a strip' }, ['Stepper', { value: 1, min: 0 }]),
      ), gap,
      ['Note', { tone: 'warn', words: 'Antibiotics and sleeping tablets need a prescription' }], gap,
      Slab({ pad: true }, Facts(fact('With GST', '₹62', { total: true }))),
    ),
    Foot(button('Take ₹62', { href: link('receipt') })),
  ] },
  { key: 'expense', title: 'Small expenses', tree: (link) => [
    head('Paid out today', link('desk/fdClose')),
    Page(
      ['Big', { value: '₹340', over: 'From the drawer', center: true }], gapSlab,
      Slab(row('Tea and milk', { obj: 'wallet', sub: '11:10 AM, Sana', value: '₹120' }), row('Courier to the lab', { obj: 'wallet', sub: '12:30 PM, Sana', value: '₹220' })),
      section('Add one'),
      beside(field('For what', { hint: 'Tea' }), field('Rupees', { hint: '120' })),
    ),
    Foot({ note: 'Counted when you close the day' }, button('Add', { href: link('desk/fdClose') })),
  ] },
  { key: 'dayThree', title: 'Day 3 call', tree: (link) => [
    head('Meena Joshi', link('desk/fdCalls'), { sub: 'Day 3 after the visit' }),
    Page(
      obj('phone'), gapSlab,
      section('How is Meena?', { first: true }),
      Keys({ columns: 3 }, keyItem('Better', { obj: 'smile', big: true, press: true }), keyItem('Same', { obj: 'neutral', big: true, press: true }), keyItem('Worse', { obj: 'sad', big: true, press: true, on: true })), gapSlab,
      field('In their words', { hint: 'Fever is back since last night', lines: 2 }), gap,
      ['Note', { tone: 'bad', words: 'Worse goes to Dr. Kulkarni now' }],
    ),
    Foot(button('Tell the doctor', { href: link('desk/fdCalls') })),
  ] },
  ...staff({
    from: queue, me, name: 'Sana Shaikh', initials: 'SS', job: 'Front desk, Asha Clinic', phone: '+91 90000 03310',
    now: [['Dr. Kulkarni needs you', 'Room 1, 1:02 PM', { obj: 'deskbell', act: 'I am coming', to: queue }]],
    today: [
      ['Lata Pawar moved her visit', 'Now 26 June, 10:15 AM', { obj: 'calendar', news: true, when: '12:50 PM', to: 'booked' }],
      ['₹500 came in', 'Farhan Qureshi, UPI', { obj: 'mobile', news: true, when: '12:41 PM', to: 'receipt' }],
      ['Refund allowed', '₹500, by the owner', { obj: 'cash', news: false, when: '11:15 AM', to: 'receipt' }],
      ['3 calls for today', 'Day 3 and missed', { obj: 'phone', news: false, when: '9:00 AM', to: 'desk/fdCalls' }],
    ],
    kinds: [['Calls from a doctor', 'bell', true, 'Always on'], ['Bookings that change', 'calendar4'], ['Money that comes in', 'upi'], ['Follow-up calls', 'telephone']],
    asks: [['Give a token without a phone', 'person-plus'], ['Say that a doctor is late', 'clock'], ['Give money back', 'arrow-counterclockwise'], ['Close the day', 'cash']],
  }),
];
