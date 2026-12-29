import { h, Fragment, cx, yes, num, Tap, Ic, Obj, Pic, isFace, useLive } from './core.jsx';
import { qr } from './qr.js';

/** The red dome in a dish. It is held, not tapped: Play shows how it goes in. */
export function SosDome({ words = 'SOS', sub = 'Hold 3 seconds', small, href, say }) { return <div className={cx('e-dome-dish e-relief', yes(small) && 'sm')} style={yes(small) ? { '--size': '180px' } : undefined}><Tap className="e-dome e-relief" href={href} say={say}><b>{words}</b><span>{sub}</span></Tap></div>; }
/** A QR code on a light plaque, the same in light and dark so that every scanner reads it. */
export function Qr({ data, size = 190, onSlab, label }) {
  const m = qr(String(data || 'https://easemydisease.com')), n = m.length, s = num(size);
  const d = m.map((row, y) => row.map((on, x) => (on ? `M${x} ${y}h1v1h-1z` : '')).join('')).join('');
  return <div className={cx('e-plaque e-relief', yes(onSlab) && 'slab')} role="img" aria-label={label || 'QR code'}><svg width={s} height={s} viewBox={`0 0 ${n} ${n}`} shapeRendering="crispEdges"><path d={d} fill="var(--ink)" /></svg></div>;
}

/** A page as it leaves the printer: dark on white, also at night. lines: what stands under the name. Put the text inside. */
export function Paper({ name, lines, to, date, warn, code, signed, children }) {
  return (
    <article className="e-paper e-relief">
      <header><b>{name}</b>{lines && <span>{lines}</span>}</header>
      <div className="to"><span>{to}</span><span>{date}</span></div>
      {warn && <p className="warn">{warn}</p>}
      {children}
      {(code || signed) && <footer>{code && <Qr data={code} size={64} onSlab label="Code to check this page" />}<span>{signed}</span></footer>}
    </article>
  );
}
/** A board of places read at one look: a ward with its beds. wide: with names, for a computer. Put Place inside. */
export function Places({ wide, children }) { return <div className={cx('e-places', yes(wide) && 'wide')}>{children}</div>; }
const SIGN = { cleaning: 'droplet', held: 'lock', leaving: 'box-arrow-right', bad: 'exclamation-triangle' };
/** One place. state: taken, free, cleaning, held, leaving, bad. */
export function Place({ name, sub, state = 'taken', on, href, say }) { const icon = SIGN[state]; return <Tap className={cx('e-place', state, yes(on) && 'on')} href={href} say={say}><span>{name}{icon && <Ic name={icon} />}</span>{sub && <small>{sub}</small>}</Tap>; }

/** One message. Theirs is raised on the left, mine is pressed in on the right. */
export function Bubble({ words, mine, icon, note, children }) { return <div className={cx('e-bubble e-relief', yes(mine) && 'mine')}>{icon && <Fragment><Ic name={icon} /> </Fragment>}{words}{children}{note && <small>{note}</small>}</div>; }
/** A day or a remark between messages. */
export function When({ words }) { return <div className="e-when">{words}</div>; }
/** The line at the foot of a chat: keys before and after the field. */
export function TalkBar({ children }) { return <div className="e-talk-bar">{children}</div>; }

/** The other person in a call: a raised disc in a dish. */
export function Face({ initials, pic, size }) { return <div className="e-face e-relief" aria-hidden="true" style={size ? { '--size': `${num(size)}px` } : undefined}><span className="e-relief">{pic ? <Obj name={pic} /> : initials}</span></div>; }
/** The small picture of yourself in the corner of a call. */
export function Self({ initials, icon, label, children }) { return <div className="e-self e-relief" role="img" aria-label={label}>{children || (icon ? <Ic name={icon} size={24} /> : initials)}</div>; }
/** The view of the scanner, with a line that goes up and down while it looks. */
export function Finder({ looking = true, wide, label, children }) { return <div className={cx('e-finder e-relief', yes(wide) && 'wide')} role="img" aria-label={label}>{children}{yes(looking) && !yes(wide) && <i />}</div>; }

const OUTLINE = 'M171 15.3C161.3 15.3 152.3 19.8 145.8 26.8C132.3 41.4 134.3 56.4 139.1 73.2C140.3 77.2 141.3 81.8 143.2 85.5C145.9 90.8 149.8 94.1 151.4 99.7C152.7 104.5 152.8 118 150.8 122.5C147.2 131 126.1 139.6 117.4 141.8C111.3 143.3 105.5 142.3 100.1 144.2C96.3 145.5 93 148 90.6 151.3C88.5 154.2 87.1 157.8 86.1 161.2C83.6 169.7 81.7 180.3 79.9 189C69 241.6 61.7 293.8 53.9 346.8C51.8 360.8 47.3 387.3 47.1 400.3L85.7 400C92.1 358.7 97.3 317.4 104 275.9C104.9 270.7 108.7 244.8 112.1 242.6C117 239.4 118.4 255.7 118.6 258.2C120.4 281 116.7 302.4 110.8 324.4C109.4 329.9 107.1 336.8 106.4 342.3C105.3 351.4 106 388.9 106 400.8H171.5V15.3Z';
const FORMS = {  // those of BodyShape in emd_ui
  brain: ['M168.5 30.4C163.6 26.6 156.4 27.6 153.4 32.6C146.6 32.4 143 39 145 44.6C141.8 49.6 144 56.8 151 58C155 63.4 163.4 64 168.5 58.8ZM157.4 32.4C158.2 38.6 154.8 44 148.6 46C152.4 42.6 155.4 38 157.4 32.4ZM164 39.4C165.2 46.8 160.8 53.4 152.6 55.2C157.8 51.4 161.6 46 164 39.4Z', 2],
  throat: ['M163 104C168.3 106 173.7 106 179 104L176 115V131C172.7 133 169.3 133 166 131V115Z'],
  lungs: ['M156 146C149 145 141 153 135 164C131 171 128 178 126 186L160.5 184C162 175 163 160 162 151C162 147 159 146 156 146ZM125.2 189.5L160.6 187.5C161.6 196 162 204 161.5 211C157 211.5 153 212.3 149.5 213.3C141 207 131 199 124 195C124.3 193 124.7 191.3 125.2 189.5ZM123.2 199C131 203 139 209 145.5 214.6C138 216.5 130 219 124.5 219.5C119 219.5 119.5 209 123.2 199ZM186 146C193 145 201 153 207 164C212 172 215 181 217 189.5C209 196 200 205 193.5 213.5C190 213.8 187.5 213 187 211C190 205 193 199 192 193C190 186 182 183 180 176C179 168 179.5 158 180 151C180 147 183 146 186 146ZM218.2 193.5C222 205 223.5 219.5 217.5 219.5C211 219 204 216.5 197.5 214.8C203.5 207 210.5 200 218.2 193.5Z'],
  heart: ['M173.5 181.5H178.7V190.5H181.2V186C181.2 180 185.3 176.6 190 176.6C195 176.6 198.8 180.2 199 185.4L206.5 183.4L208 188.6L200.6 190.8C205.5 194.5 209 201 211.5 208C214.5 216 213 223.5 206 223.5C196 223.5 184 218 178 212C172 206.5 171.5 199 173.5 195Z'],
  liver: ['M120 236C121 227 137 221.5 153 222.5C154.5 231 153.5 240 150.5 247.5C143 254 133 260 126 261.5C119 262.5 118 246 120 236ZM156.5 222.7C165 223 173 224 179 226.5C183 228.5 181.5 232 177 234.5C170 238.5 162 242.5 154.5 246C157 238.5 157.8 230.5 156.5 222.7Z'],
  stomach: ['M188.5 224H194.5C195 228 196.5 230.5 199 231C202 226.5 208 224 214 226C223 229 226 238.5 224 248C221.5 260 211 267.5 199.5 266.5C194 266 190 263.8 186.5 262C183 260.5 182 257.5 183.5 255C185 252.5 188 252.5 191 253.8C197 256 203 253 204 247C205 241 200 238.5 195 236.5C190.5 234.5 189 230 188.5 224Z'],
  kidneys: ['M139 274C129 273 123 283 123.5 293C124 303 130 310.5 138 310C144 309.5 147 304 144.5 299C142.5 295.5 142.5 290.5 145 287C148.5 281.5 145.5 274.5 139 274ZM203 269C213 268 219 278 218.5 288C218 298 212 305.5 204 305C198 304.5 195 299 197.5 294C199.5 290.5 199.5 285.5 197 282C193.5 276.5 196.5 269.5 203 269Z'],
  gut: ['M140 353V321.5A4 4 0 0 1 144 317.5H198A4 4 0 0 1 202 321.5V346A5 5 0 0 1 197 351H180A5 5 0 0 0 175 356V361M150 326H188A3.8 3.8 0 0 1 188 333.6H154A3.8 3.8 0 0 0 154 341.2H190', 0, 5.5],
  upperArm: ['M100.6 174C93.5 178 86 189.5 82 203C78.4 215.5 77.8 226 79.8 231.4C85.8 225.6 90.4 213 94.2 200.4C97.4 190 100.6 182 100.6 174ZM103.6 176C103.8 184 101 192.6 97.8 202.6C94 215 89 226.6 82.8 233.4C91 232.4 98.6 222.4 102.8 210C106.8 198 108 184 103.6 176Z'],
  elbow: ['M250.6 232H261.8C262 238.4 264.4 241 268 244C271.4 248.6 267.4 253.8 262 252.8C259 252 257 251.8 254 252.8C248.6 254 244 250.6 246 245.8C249.2 241.8 251 238 250.6 232ZM247 256.2C251 257 254 255.4 257 255.4C261 255.4 264 256.8 267.8 256C269.2 261 266.4 264.4 265.8 270L265.4 278H253.6C253.4 271.4 252.2 266.4 249.4 263C247.2 260.8 246.4 258.8 247 256.2Z'],
};
const FLIP = 'translate(342 0) scale(-1 1)';
/** The upper body from the front, raised out of the sheet. parts: which to show. watch: those to keep an eye on. on: the chosen one. */
export function BodyMap({ parts = 'brain throat lungs heart liver stomach kidneys gut', watch = '', on, label }) {
  const words = (s) => String(s || '').split(/[\s,]+/).filter(Boolean), [at, pick] = useLive(on), w = words(watch);
  return (
    <svg className="e-body" viewBox="0 10 342 376" width="342" height="376" role="group" aria-label={label}>
      <defs>
        <linearGradient id="e-fade" x1="0" y1="303" x2="0" y2="384" gradientUnits="userSpaceOnUse"><stop offset="0" stopColor="#fff" /><stop offset="1" stopColor="#fff" stopOpacity="0" /></linearGradient>
        <mask id="e-bust" maskUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="420"><rect x="-20" y="-20" width="382" height="420" fill="url(#e-fade)" /></mask>
        <filter id="e-skin" filterUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="450" colorInterpolationFilters="sRGB"><feOffset in="SourceAlpha" dx="-9" dy="-9" /><feGaussianBlur stdDeviation="8" result="lit" /><feFlood floodColor="var(--shade)" /><feComposite in2="lit" operator="out" /><feComposite in2="SourceAlpha" operator="in" result="dark" /><feDropShadow in="SourceGraphic" dx="8" dy="8" stdDeviation="9" floodColor="var(--shade)" result="low" /><feDropShadow in="SourceGraphic" dx="-7" dy="-7" stdDeviation="8" floodColor="var(--light)" result="high" /><feMerge><feMergeNode in="high" /><feMergeNode in="low" /><feMergeNode in="dark" /></feMerge></filter>
        <filter id="e-inlay" x="-20%" y="-20%" width="140%" height="140%" colorInterpolationFilters="sRGB"><feOffset in="SourceAlpha" dx="2.5" dy="2.5" /><feGaussianBlur stdDeviation="2.5" result="floor" /><feFlood floodColor="var(--shade)" /><feComposite in2="floor" operator="out" /><feComposite in2="SourceAlpha" operator="in" result="wall" /><feMerge><feMergeNode in="SourceGraphic" /><feMergeNode in="wall" /></feMerge></filter>
      </defs>
      <g mask="url(#e-bust)"><g filter="url(#e-skin)" fill="var(--bg)"><path d={OUTLINE} /><path d={OUTLINE} transform={FLIP} /></g></g>
      {words(parts).filter((p) => FORMS[p]).map((p) => {
        const [d, pair, line] = FORMS[p], both = (cls, sw) => <Fragment><path className={cls} d={d} strokeWidth={sw} />{pair ? <path className={cls} d={d} transform={FLIP} strokeWidth={sw} /> : null}</Fragment>;
        return <g key={p} role="button" aria-label={p} aria-pressed={at === p} className={cx('e-spot', w.includes(p) && 'watch', at === p && 'on', line && 'line')} onClick={() => pick(p)}>{p === 'heart' && <path d={d} fill="none" stroke="var(--bg)" strokeWidth="6" />}{both('rim', (line || 0) + 7)}{both('rim inner', (line || 0) + 3)}<g filter="url(#e-inlay)">{both('form', line || 0)}</g></g>;
      })}
    </svg>
  );
}
