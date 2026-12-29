// Nurse app: the screens the audit found missing (AUDIT.md, N1, N2, N12), made of the parts of the system. Not in the app yet.
import { Foot, Keys, Page, Slab, beside, button, field, gap, gapS, gapSlab, head, key, keyItem, obj, pills, row, section, seg, small, status, toggle, Timeline } from './kit.mjs';
import { staff } from './staff.mjs';
const queue = 'clinicNurse/nuQueue', me = 'clinicNurse/stMe';

export const screens = [
  { key: 'measure', title: 'Vitals that were asked for', tree: (link) => [
    head('Kabir Sawant', link(queue), { sub: 'C9, weight and height' }),
    Page(
      ['Dial', { plain: true, size: 190 }, ['Obj', { name: 'scale', size: 104 }]], gapSlab,
      beside(field('Weight, kg', { value: '71.5' }), field('Height, cm', { value: '172' })), gapS,
      small('In grey: the last time'), gapSlab,
      ['Slab', {}, ['More', { title: 'Measure more', icon: 'plus' }, beside(field('Upper BP, mmHg', { hint: '124' }), field('Lower BP', { hint: '80' })), gap, beside(field('Sugar, mg/dL', { hint: '110' }), field('Temperature, °C', { hint: '36.8' }))]], gap,
      ['Note', { icon: 'info-circle', words: 'BMI 24.2' }],
    ),
    Foot(button('Save, next patient', { href: link(queue) })),
  ] },
  { key: 'high', title: 'Very high BP', tree: (link) => [
    head('Lata Pawar', link(queue), { sub: 'A14, 67' }),
    Page(
      ['Dial', { size: 230, value: 182, min: 80, max: 200, lo: 100, hi: 140, tone: 'late', label: 'BP 182 over 120' }, ['DiscSmall', { words: 'BP', tone: 'bad' }], ['DiscNumber', { words: '182/120' }], ['DiscSmall', { words: 'mmHg' }]], gap,
      ['p', { className: 'title center' }, 'Tell the doctor now'], gapS, small('Lata sits down and does not walk.'), gapSlab,
      Slab(row('Headache or chest pain?', { icon: 'question-circle' }, toggle('Headache or chest pain', false)), row('Measure again in 5 min', { icon: 'clock' }, toggle('Measure again in 5 min'))),
    ),
    Foot(button('Tell Dr. Kulkarni', { kind: 'danger', icon: 'telephone', href: link('highTold') })),
  ] },
  { key: 'highTold', title: 'The doctor is coming', tree: (link) => [
    head('Lata Pawar', link(queue), { sub: 'A14, 182/120' }),
    Page(
      ['Way', { start: 'You', startInitials: 'RP', end: 'Dr. Kulkarni', endPic: 'face-arjun', ride: 'phone', at: .5, label: 'The call is with Dr. Kulkarni' }], gap,
      ['p', { className: 'title center' }, 'Dr. Kulkarni is coming'], gapS, small('Seen 1:06 PM'), gapSlab,
      Slab({ pad: true }, Timeline(['Stop', { title: 'BP 182/120', sub: '1:04 PM' }], ['Stop', { title: 'Doctor told', sub: '1:05 PM' }], ['Stop', { title: 'Measure again', sub: '1:10 PM', state: 'now' }])), gap,
      ['Note', { icon: 'arrow-up', words: 'Lata is next in Room 1' }],
    ),
    Foot(button('Measure again', { href: link('measure') })),
  ] },
  { key: 'todo', title: 'To do in the clinic', tree: (link) => [
    head('To do', link(queue), { sub: '3 left' }),
    Page(
      ['DayBar', { parts: 'done done now later later', label: '2 of 5 done' }], gap,
      Slab(
        row('Tetanus injection', { obj: 'injection', fact: 'Farhan Qureshi, A13', sub: 'Asked by Dr. Kulkarni', href: link('give') }),
        row('Dressing, left foot', { obj: 'bandage', fact: 'Sushma Kadam, A15', sub: 'Asked by Dr. Kulkarni', href: link('give') }),
        row('Typhoid vaccine', { obj: 'vial', fact: 'Tanvi More, 6', sub: 'With her mother', href: link('give') }),
      ),
      section('Done'),
      Slab(row('ECG', { obj: 'heartmonitor', sub: 'Vikas Shinde', when: '12:20 PM' }), row('Stitches out', { obj: 'suture', sub: 'Meena Joshi', when: '11:45 AM' })),
    ),
  ] },
  { key: 'give', title: 'Give an injection', tree: (link) => [
    head('Tetanus injection', link('todo'), { sub: 'Farhan Qureshi, 28' }),
    Page(
      obj('injection'), gapSlab,
      Slab(['Check', { words: 'Name and age asked', on: true }], ['Check', { words: 'No allergy known', on: true }], ['Check', { words: 'Batch T118, March 2028', note: 'Scanned', on: true }]),
      section('Where?'), seg('Where?', ['Left arm', 'Right arm', 'Hip'], 'Left arm'),
      section('Used'),
      Slab(row('Syringe 5 ml', { obj: 'injection' }, ['Stepper', { value: 1 }]), row('Gloves, pair', { obj: 'gloves' }, ['Stepper', { value: 1 }])),
    ),
    Foot({ note: 'Farhan waits 15 minutes' }, button('Given', { icon: 'check-lg', href: link('todo') })),
  ] },
  ...staff({
    from: queue, me, name: 'Reshma Pawar', initials: 'RP', job: 'Clinic nurse, Asha Clinic', phone: '+91 90000 02245',
    extra: [field('Council number', { value: 'MNC 44120', readOnly: true, help: 'Checked. To change it, call us' })],
    now: [['BP 182/120, Lata Pawar', 'Measured 1:04 PM', { obj: 'cuff', act: 'Open it', to: 'high' }]],
    today: [
      ['Dressing for Sushma', 'From Dr. Kulkarni', { obj: 'bandage', news: true, when: '12:55 PM', to: 'todo' }],
      ['Gloves are on the way', 'From the store', { obj: 'gloves', news: true, when: '12:10 PM', to: 'clinicNurse/nuAsk' }],
      ['Duty next week', 'Monday to Friday, 9 to 5', { obj: 'roster', news: false, when: '10:00 AM', to: me }],
    ],
    kinds: [['Calls to a patient', 'bell', true, 'Always on'], ['New things to do', 'clipboard-check'], ['Supplies', 'box-seam'], ['Duty', 'calendar4']],
    asks: [['Measure BP again', 'heart-pulse'], ['Tell the doctor', 'telephone'], ['Write down what was used', 'box-seam'], ['Change my duty', 'calendar4']],
  }),
];
