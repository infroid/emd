// What every staff app needs and none has yet: one list of notices, and help with the own details. Only the words differ.
import { Foot, Page, Slab, button, gap, gapSlab, head, key, row, section, small, status, toggle, field, seg, obj } from './kit.mjs';

/** now: one or two things that cannot wait: [title, sub, {obj or pic, to}]. today: the rest. */
export const notices = ({ from, me, now, today }) => ({
  key: 'notices', title: 'Notices', tree: (link) => [
    head('Notices', link(from), {}, key('gear', 'Which notices', { href: link('noticesSet') })),
    Page(
      section('Now', { first: true }),
      ...now.flatMap(([title, sub, { act, to, ...more }]) => [Slab(row(title, { sub, subTone: 'bad', ...more }), ['div', { style: { padding: '0 16px 16px' } }, button(act, { href: link(to), wide: true })]), gap]),
      section('Today'),
      Slab(...today.map(([title, sub, { to, ...more }]) => row(title, { sub, href: link(to), ...more }))),
      gap, small('Kept for 30 days'),
    ),
  ],
});
export const noticesSet = ({ kinds }) => ({
  key: 'noticesSet', title: 'Which notices', tree: (link) => [
    head('Which notices', link('notices')),
    Page(
      Slab(...kinds.map(([title, icon, on = true, sub]) => row(title, { icon, sub }, toggle(title, on)))),
      section('Quiet hours'),
      Slab(row('Off duty', { obj: 'moon', sub: '9:00 PM to 7:00 AM' }, toggle('Quiet when off duty'))),
      gap, small('An urgent call rings at any time.'),
    ),
  ],
});
export const own = ({ from, name, pic, initials, job, phone, extra = [] }) => ({
  key: 'own', title: 'My details', tree: (link) => [
    head('My details', link(from)),
    Page(
      ['Who', { name, sub: job, pic, initials, small: true }], gapSlab,
      field('Name', { value: name }), gap,
      field('Phone number', { value: phone, help: 'Only your clinic sees it' }), gap,
      field('Email', { value: `${name.replace(/^Dr\. /, '').split(' ')[0].toLowerCase()}@example.com` }),
      ...extra.flatMap((f) => [gap, f]),
    ),
    Foot(button('Save', { href: link(from) })),
  ],
});
export const help = ({ from, asks }) => ({
  key: 'help', title: 'Help', tree: (link) => [
    head('Help', link(from)),
    Page(
      ['Search', { hint: 'Ask how something works' }],
      section('Often asked'),
      Slab(...asks.map(([title, icon]) => row(title, { icon, press: true }))),
      section('Talk to a person'),
      Slab(
        row('Call EaseMyDisease', { obj: 'headset', sub: '9 AM to 8 PM, every day', press: true }),
        row('Write to us', { obj: 'chat', sub: 'Answer within a day', press: true }),
        row('Something is broken', { obj: 'wrench', sub: 'Sends what you see, without names', press: true }),
      ),
    ),
  ],
});
/** The four of them, for one app. */
export const staff = (o) => [notices(o), noticesSet(o), own({ ...o, from: o.me }), help({ ...o, from: o.me })];
