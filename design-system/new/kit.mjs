// Short words for the trees of new screens: [part, props, ...inside]. The parts are those of src/.
const part = (name) => (props, ...inside) => (Array.isArray(props) || typeof props === 'string' ? [name, {}, props, ...inside] : [name, props || {}, ...inside]);
export const [Page, Foot, Slab, Facts, Keys, Signs, Buttons, Numbers, Rings, Pills, Seg, Days, Timeline, Points, Moment, Who, More, TalkBar, TabBar, Places] =
  ['Page', 'Foot', 'Slab', 'Facts', 'Keys', 'Signs', 'Buttons', 'Numbers', 'Rings', 'Pills', 'Seg', 'Days', 'Timeline', 'Points', 'Moment', 'Who', 'More', 'TalkBar', 'TabBar', 'Places'].map(part);
export const head = (title, back, more = {}, ...keys) => ['Head', { title, back: true, href: back, ...more }, ...keys];
export const row = (title, more = {}, ...end) => ['Row', { title, ...more }, ...end];
export const fact = (name, value, more = {}) => ['Fact', { name, value, ...more }];
export const field = (name, more = {}) => ['Field', { name, ...more }];
export const section = (title, more = {}) => ['Section', { title, ...more }];
export const button = (words, more = {}) => ['Button', { words, ...more }];
export const key = (icon, say, more = {}) => ['Key', { icon, say, ...more }];
export const keyItem = (label, more = {}) => ['KeyItem', { label, ...more }];
export const status = (words, tone) => ['Status', { words, tone }];
export const pills = (label, words, on = [], more = {}) => ['Pills', { label, ...more }, ...words.map((w) => ['Pill', { words: w, on: on.includes(w) }])];
export const seg = (label, words, on) => ['Seg', { label }, ...words.map((w) => ['SegItem', { words: w, on: w === on }])];
export const toggle = (label, on = true) => ['Switch', { label, on }];
export const obj = (name, size = 92) => ['div', { style: { display: 'grid', justifyItems: 'center' } }, ['Obj', { name, size }]];
export const small = (words, cls = 'small muted center') => ['p', { className: cls }, words];
export const text = (words, cls = '') => ['p', { className: cls }, words];
export const gap = ['div', { className: 'gap' }], gapS = ['div', { className: 'gap-s' }], gapSlab = ['div', { className: 'gap-slab' }];
/** Two or three things side by side, equally wide. */
export const beside = (...kids) => ['div', { style: { display: 'grid', gridTemplateColumns: `repeat(${kids.length}, minmax(0, 1fr))`, gap: 12 } }, ...kids];
