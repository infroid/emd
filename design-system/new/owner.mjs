// Hospital Owner app: the screens the audit found missing (AUDIT.md, O1 to O6), made of the parts of the system. Not in the app yet.
import { Buttons, Facts, Foot, Keys, Numbers, Page, Slab, beside, button, fact, field, gap, gapS, gapSlab, head, key, keyItem, obj, pills, row, section, seg, small, status, toggle } from './kit.mjs';
import { staff } from './staff.mjs';
const day = 'owner/owDay', yes = 'owner/owApprove', me = 'owner/stMe', people = 'owner/owStaff';
const num = (value, word) => ['Num', { value, word }];

export const screens = [
  { key: 'taken', title: 'Behind a number', tree: (link) => [
    head('Taken', link(day), {}, key('download', 'Save as a file', { href: link('export') })),
    Page(
      seg('How long', ['Day', 'Week', 'Month'], 'Day'), gap,
      ['div', { style: { display: 'grid', gridTemplateColumns: '48px 1fr 48px', alignItems: 'center' } }, key('chevron-left', 'The day before'), ['p', { className: 'strong center' }, 'Friday, 12 June'], key('chevron-right', 'The day after', { off: true })], gap,
      ['Big', { value: '₹14,700', center: true, over: '₹900 more than last Friday', tone: 'act' }], gapSlab,
      Slab(
        row('UPI', { obj: 'mobile', sub: '19 times', value: '₹9,500', press: true }),
        row('Cash', { obj: 'cash', sub: '10 times', value: '₹5,200', press: true }),
      ),
      section('Who took it'),
      Slab(row('Sana Shaikh', { initials: 'SS', sub: 'Front desk', value: '₹12,100', press: true }), row('Tara Gokhale', { initials: 'TG', sub: 'Billing', value: '₹2,600', press: true })),
      section('Each payment'),
      Slab(row('Farhan Qureshi', { initials: 'A13', sub: 'Visit, 12:41 PM', value: '₹500', press: true }), row('Vikas Shinde', { initials: 'A11', sub: 'Visit, ECG, 12:02 PM', value: '₹800', press: true }), row('27 more', { icon: 'three-dots', press: true })),
    ),
  ] },
  { key: 'due', title: 'Still due', tree: (link) => [
    head('Still due', link(day)),
    Page(
      ['Big', { value: '₹2,200', center: true, over: '4 people', tone: 'warn' }], gapSlab,
      Slab(...[['Sushma Kadam', 'SK', 'Visit, today', '₹500'], ['Ramesh Thorat', 'RT', 'Visit, 3 days', '₹500'], ['Kavita Joshi', 'KJ', 'ECG, dressing, 9 days', '₹700'], ['Mohan Kale', 'MK', 'Visit, 16 days', '₹500']].map(([t, initials, sub, value], i) => row(t, { initials, sub, subTone: i > 1 ? 'warn' : undefined, value, press: true }))), gap,
      small('The desk calls. You only see it.'),
    ),
    Foot(button('Remind all 4', { kind: 'secondary', icon: 'telephone', href: link(day) })),
  ] },
  { key: 'month', title: 'In and out', tree: (link) => [
    head('June', link(day), { sub: '12 days so far' }, key('download', 'File for the accountant', { href: link('export') })),
    Page(
      ['Big', { value: '₹68,400', center: true, over: 'Left over so far' }], gap,
      Numbers(num('₹1,62,300', 'came in'), num('₹93,900', 'went out')), gap,
      Slab({ pad: true }, ['Bars', { series: '14 13 15 2 12 16 14 13 15 14 1 15', goal: 12, label: 'Thousand rupees a day' }], small('Thousand rupees a day')),
      section('Went out', { action: 'Add', href: link('spend') }),
      Slab(...[['Pay of the staff', 'people', '₹52,000'], ['Rent', 'home', '₹25,000'], ['Medicines and supplies', 'box', '₹14,200'], ['Small things', 'wallet', '₹2,700']].map(([t, o, value]) => row(t, { obj: o, value, press: true }))),
      section('Share of each doctor'),
      Slab(row('Dr. Neha Sheikh', { initials: 'NS', sub: '70% of 41 visits', value: '₹20,090', press: true }), row('Dr. Priya Joseph', { pic: 'face-amita', sub: '70% of 18 visits', value: '₹8,820', press: true })),
    ),
  ] },
  { key: 'spend', title: 'Add an expense', tree: (link) => [
    head('Add an expense', link('month')),
    Page(
      obj('wallet'), gapSlab, field('Rupees', { value: '1,450' }),
      section('For what?'), pills('For what?', ['Supplies', 'Rent', 'Pay', 'Electricity', 'Repair', 'Other'], ['Electricity']), gapSlab,
      Slab(row('Day', { icon: 'calendar4', value: '12 June', press: true }), row('Photo of the bill', { icon: 'camera', press: true })),
    ),
    Foot(button('Save', { href: link('month') })),
  ] },
  { key: 'decided', title: 'Decided', tree: (link) => [
    head('Decided', link(yes)),
    Page(
      pills('Kind', ['All', 'Money', 'Records', 'Stock'], ['All'], { slide: true }), gapSlab,
      section('Today', { first: true }),
      Slab(row('Refund, ₹500', { obj: 'cash', fact: 'Yes, 11:15 AM', subTone: 'act', sub: 'Tara Gokhale asked', href: link('decidedOne') }), row('Price of ECG, ₹300', { obj: 'pricetag', fact: 'No, 10:02 AM', sub: 'Vaishali More asked', press: true })),
      section('Yesterday'),
      Slab(row('Record copy', { obj: 'records', fact: 'Yes, 5:40 PM', subTone: 'act', sub: 'Sana Shaikh asked', press: true }), row('Stock correction', { obj: 'box', fact: 'Yes, 4:12 PM', subTone: 'act', sub: 'Vaishali More asked', press: true })),
    ),
  ] },
  { key: 'decidedOne', title: 'One decision', tree: (link) => [
    head('Refund', link('decided'), { sub: '12 June' }),
    Page(
      ['Big', { value: '₹500', center: true, over: 'Farhan Qureshi' }], gapSlab,
      Slab({ pad: true }, ['Timeline', {}, ['Stop', { title: 'Tara Gokhale asked', sub: '11:09 AM, did not see the doctor' }], ['Stop', { title: 'You said yes', sub: '11:15 AM' }], ['Stop', { title: 'Money went back', sub: '11:16 AM, UPI' }]]), gap,
      small('It cannot be undone. A mistake is a new entry.'),
    ),
  ] },
  { key: 'pay', title: 'Pay for the plan', tree: (link) => [
    head('Your plan', link('owner/owPlan')),
    Page(
      ['Moment', { small: true, title: 'Clinic, 3 doctors', words: 'Next month from 1 July', obj: 'card' }], gap,
      seg('How often', ['Each month', 'Each year'], 'Each month'), gapSlab,
      Slab({ choice: true, label: 'Pay by' }, row('UPI', { obj: 'mobile', sub: 'Goes by itself each month', picked: true, press: true }), row('Card', { obj: 'card', picked: false, press: true }), row('Bank transfer', { obj: 'bank', picked: false, press: true })), gap,
      Slab({ pad: true }, Facts(fact('Plan', 'Price to be set', { tone: 'warn' }), fact('GST', '18%'))),
    ),
    Foot({ note: 'Stop at any time. Your data stays yours.' }, button('Go on to pay', { href: link('owner/owPlan') })),
  ] },
  { key: 'export', title: 'Take all your data', tree: (link) => [
    head('Take your data', link(me)),
    Page(
      ['Moment', { small: true, title: 'All of it, in files you can open', words: 'Ready in about an hour', obj: 'records' }], gap,
      Slab(
        row('Patients and visits', { icon: 'people', many: true, picked: true, press: true, sub: 'FHIR and Excel' }),
        row('Prescriptions and reports', { icon: 'file-medical', many: true, picked: true, press: true, sub: 'PDF' }),
        row('Money', { icon: 'cash', many: true, picked: true, press: true, sub: 'Excel, for the accountant' }),
        row('Who did what', { icon: 'clock-history', many: true, picked: false, press: true, sub: 'Excel' }),
      ), gap,
      ['Note', { icon: 'shield-lock', words: 'The file opens only with your passkey. It is gone after 7 days.' }],
    ),
    Foot(button('Make the files', { icon: 'download', href: link(me) })),
  ] },
  { key: 'member', title: 'One of the staff', tree: (link) => [
    head('Sana Shaikh', link(people), { sub: 'Front desk' }, key('telephone', 'Call Sana', { kind: 'flat' })),
    Page(
      ['Who', { name: 'Here since 8:55 AM', initials: 'SS', small: true }], gap,
      ['Beads', { values: '1 1 1 .5 1 - -', words: 'M T W T F S S', label: 'This week: 5 days here, one of them half' }], gapSlab,
      Slab(
        row('Hours', { obj: 'clock', sub: 'Monday to Friday, 9 to 5', press: true }),
        row('Leave', { obj: 'calendar', sub: '18 and 19 June, asked', subTone: 'warn', press: true }, status('Say yes', 'act')),
        row('Job', { obj: 'deskbell', sub: 'Front desk', press: true }),
        row('What Sana may do', { obj: 'rulebook', href: link('owner/owRole') }),
      ), gapSlab,
      button('Sana leaves the clinic', { kind: 'quiet', red: true }),
    ),
  ] },
  { key: 'price', title: 'Change a price', tree: (link) => [
    head('ECG', link('owner/owPrices')),
    Page(
      obj('pricetag'), gapSlab, field('Rupees', { value: '350', help: 'Now ₹300' }), gapSlab,
      Slab(row('From', { icon: 'calendar4', value: '15 June', press: true }), row('Show on the web page', { icon: 'eye' }, toggle('Show on the web page'))), gap,
      button('Take ECG off the list', { kind: 'quiet', red: true }),
    ),
    Foot(button('Save', { href: link('owner/owPrices') })),
  ] },
  ...staff({
    from: day, me, name: 'Dr. Arjun Kulkarni', pic: 'face-arjun', job: 'Owner, Asha Clinic', phone: '+91 90000 04410',
    now: [['4 things wait for your yes', 'Refund, stock, record, EMD', { obj: 'tick', act: 'Decide', to: yes }]],
    today: [
      ['Looked up 31 people', 'Omkar Jadhav, worth a look', { obj: 'people', subTone: 'warn', news: true, when: '12:30 PM', to: 'owner/owLog' }],
      ['Sana asks for leave', '18 and 19 June', { obj: 'calendar', news: true, when: '11:40 AM', to: 'member' }],
      ['The day of yesterday', '₹13,800, 21 seen', { obj: 'report', news: false, when: '8:30 AM', to: 'taken' }],
    ],
    kinds: [['Waits for my yes', 'check-circle', true, 'Always on'], ['Something odd', 'exclamation-triangle'], ['Close of the day', 'cash'], ['Staff', 'people', false]],
    asks: [['Add a doctor', 'person-plus'], ['Change a price', 'tag'], ['Who may do what', 'key'], ['Take my data with me', 'download']],
  }),
];
