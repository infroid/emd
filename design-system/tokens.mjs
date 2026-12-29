// The one list of colours, letters, spaces, corners and shadows for Claude Design.
// The same numbers as app/packages/emd_ui/lib/src/tokens/*.dart: `node design-system/check.mjs` compares the colours.
const c = (name, light, dark, usage) => ({ name, value: dark ? { light, dark } : light, usage });

export const color = {
  themes: [{ id: 'light', name: 'Light' }, { id: 'dark', name: 'Dark' }],
  note: 'Violet acts or is chosen. Amber: keep an eye on this. Red: emergency, overdue, or destroys something. When all is well there is no colour at all.',
  tokens: [
    c('bg', '#f1f1f3', '#29292e', 'The sheet, and every part that rises out of it.'),
    c('well', '#e9e9ec', '#222226', 'Floor of a part that is pressed in: fields, grooves, dishes.'),
    c('face-hi', '#f8f8f9', '#35353b', 'Light end of a knob or a disc.'),
    c('face-lo', '#ebebee', '#28282d', 'Shaded end of a knob or a disc.'),
    c('light', '#ffffff', 'rgba(255, 255, 255, 0.06)', 'The lit side of a raised part, top left.'),
    c('shade', 'rgba(152, 152, 166, 0.42)', 'rgba(6, 6, 9, 0.55)', 'The shaded side of a raised part, bottom right.'),
    c('light-in', '#ffffff', 'rgba(255, 255, 255, 0.055)', 'The lit side inside a pressed part.'),
    c('shade-in', 'rgba(142, 142, 158, 0.42)', 'rgba(6, 6, 9, 0.6)', 'The shaded side inside a pressed part.'),
    c('edge', '#817f8e', '#8b8a98', 'Edge of fields and switches, 3:1 against the sheet.'),
    c('scrim', 'rgba(84, 83, 98, 0.28)', 'rgba(7, 7, 10, 0.55)', 'Behind an open sheet.'),
    c('fg', '#25223a', '#f3f1fa', 'Words and numbers.'),
    c('muted', '#56516d', '#b4aeca', 'Second lines and icons.'),
    c('faint', '#817f8e', '#8b8a98', 'Arrows and empty marks, never words.'),
    c('action', '#6a3de0', '#7a52f0', 'What you press, what is chosen, what is done.'),
    c('action-hi', '#7a4fea', '#8159f0', 'Light end of violet.'),
    c('action-lo', '#5b31cc', '#6238d8', 'Shaded end of violet.'),
    c('action-text', '#5527c2', '#c0aeff', 'Violet words.'),
    c('amber', '#c67c08', '#eda935', 'A mark that says: keep an eye on this.'),
    c('amber-text', '#7a4600', '#f7c873', 'Words of a warning.'),
    c('red', '#d0243d', '#d22a43', 'Emergency, overdue, destroys something.'),
    c('red-hi', '#ea6477', '#ea6477', 'Light end of red.'),
    c('red-lo', '#ae1930', '#b01c33', 'Shaded end of red.'),
    c('red-text', '#a8142c', '#ff9dab', 'Red words.'),
    c('on', '#ffffff', null, 'Words on a filled part.'),
    c('ink', '#221f33', null, 'Modules of a QR code.'),
    c('plaque', '#fafafb', null, 'Behind a QR code, the same in light and dark.'),
    c('camera', '#17171b', null, 'The view of the scanner.'),
  ],
};

const s = (name, fontSize, lineHeight, fontWeight, letterSpacing, usage, sample) => ({ name, fontSize, lineHeight, fontWeight, letterSpacing, usage, sample });
export const type = {
  fonts: [
    ...[500, 600, 700, 800].map(w => ({ family: 'Plus Jakarta Sans', file: `fonts/PlusJakartaSans-${w}.ttf`, weight: String(w), style: 'normal' })),
    ...[500, 600, 700].map(w => ({ family: 'Noto Sans Devanagari', file: `fonts/NotoSansDevanagari-${w}.ttf`, weight: String(w), style: 'normal' })),
    { family: 'EMD Icons', file: 'fonts/emd-icons.ttf', weight: '400', style: 'normal' },
  ],
  families: { sans: "'Plus Jakarta Sans', 'Noto Sans Devanagari', system-ui, sans-serif" },
  groups: [{
    name: 'Words', family: 'sans',
    styles: [
      s('hero', '48px', 1.05, 700, '-2.2px', 'The one number a screen is about.', '124/79'),
      s('page', '28px', 1.2, 700, '-0.78px', 'The title of a page, the name of a moment.', 'Good morning, Asha'),
      s('title', '20px', 1.25, 700, '-0.4px', 'The title of a sheet, a person, the one sentence.', 'Dr. Kavya Rao'),
      s('head', '17px', 1.35, 700, '-0.25px', 'The name of a group.', 'Medicines today'),
      s('text', '16px', 1.4, 500, '0', 'Everything you read.', 'Metformin 500 mg, after breakfast'),
      s('small', '14px', 1.4, 500, '0', 'Second lines.', 'Taken 8:05 AM'),
      s('tab', '11.5px', 1.2, 600, '0', 'The names in the bottom bar.', 'Home'),
      s('code', '16px', 1.5, 600, '0.3px', 'Id numbers.', '91-2345-6789-0123'),
    ],
  }],
};

const n = (name, value, usage) => ({ name, value, usage });
export const spacing = {
  note: 'One rhythm: 24 at the sides, 16 inside a group, 32 between groups.',
  tokens: [n('gap-s', '8px', 'Between things that belong together.'), n('gap', '16px', 'Inside a group.'), n('gap-slab', '24px', 'Between two raised groups, and at the sides of a phone.'), n('gap-group', '32px', 'Between groups.'), n('target', '48px', 'The least height of anything you press.'), n('tab-bar', '68px', 'Height of the bottom bar.')],
};
export const radius = {
  tokens: [n('radius-pill', '99px', 'Buttons, keys, search, switches.'), n('radius-sheet', '38px', 'Top corners of a sheet.'), n('radius-slab', '32px', 'A raised group.'), n('radius-bubble', '26px', 'A message.'), n('radius-row', '24px', 'A pressed row, a day.'), n('radius-field', '22px', 'A field.'), n('radius-leaf', '16px', 'A calendar leaf, a bed.')],
};
export const shadow = {
  note: 'One sheet of soft material, lit from the top left. A part is raised or pressed in. The components make these from light and shade, so a press turns a bump into a dent.',
  tokens: [
    { name: 'shadow-up', value: { light: '5px 5px 12px rgba(152, 152, 166, 0.42), -5px -5px 12px #ffffff', dark: '5px 5px 12px rgba(6, 6, 9, 0.55), -5px -5px 12px rgba(255, 255, 255, 0.06)' }, usage: 'A button.' },
    { name: 'shadow-slab', value: { light: '10px 10px 24px rgba(152, 152, 166, 0.42), -10px -10px 24px #ffffff', dark: '10px 10px 24px rgba(6, 6, 9, 0.55), -10px -10px 24px rgba(255, 255, 255, 0.06)' }, usage: 'A raised group.' },
    { name: 'shadow-in', value: { light: 'inset 4px 4px 9.6px rgba(142, 142, 158, 0.42), inset -4px -4px 9.6px #ffffff', dark: 'inset 4px 4px 9.6px rgba(6, 6, 9, 0.6), inset -4px -4px 9.6px rgba(255, 255, 255, 0.055)' }, usage: 'A field, a groove, a dish.' },
    { name: 'shadow-float', value: { light: '0 -10px 40px rgba(152, 152, 166, 0.42)', dark: '0 -10px 40px rgba(6, 6, 9, 0.55)' }, usage: 'A sheet over the page.' },
  ],
};

// tokens.css in the exact shape that the page of the design system compiles from tokens.json
export function css(title) {
  const val = (t, id) => (typeof t.value === 'string' ? t.value : t.value[id] ?? t.value.light);
  const block = (sel, list, id, only) => `${sel} {\n${list.filter(t => !only || typeof t.value === 'object').map(t => `  --${t.name}: ${val(t, id)};`).join('\n')}\n}`;
  const both = [...color.tokens, ...shadow.tokens];
  return [
    `/* ${title} — generated from tokens.json */`,
    ...type.fonts.map(f => `@font-face { font-family: '${f.family}'; src: url('${f.file}') format('truetype'); font-weight: ${f.weight}; font-style: normal; font-display: swap; }`),
    block(':root, [data-theme="light"]', both, 'light'),
    block('[data-theme="dark"]', both, 'dark', true),
    `:root {\n${[...spacing.tokens, ...radius.tokens].map(t => `  --${t.name}: ${t.value};`).join('\n')}\n  --font-sans: ${type.families.sans};\n}`,
    ...type.groups.flatMap(g => g.styles.map(t => `.${t.name} { font-family: var(--font-${g.family}); font-size: ${t.fontSize}; line-height: ${t.lineHeight}; font-weight: ${t.fontWeight}; letter-spacing: ${t.letterSpacing}; }`)),
  ].join('\n') + '\n';
}
export const json = (meta) => JSON.stringify({ name: meta.title, meta, color, type, spacing, radius, shadow }, null, 2);
