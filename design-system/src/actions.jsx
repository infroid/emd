import { h, cx, px, yes, Tap, Ic, Obj, Pic, hush, useChosen, Whole } from './core.jsx';

/** A button with words: a verb and what it acts on. kind: primary (one a screen), danger, secondary, quiet. */
export function Button({ words, kind = 'primary', icon, iconAfter, small, red, wide, off, href, say, onClick, children }) {
  return (
    <Tap className={cx('e-btn e-relief', kind, yes(small) && 'sm', yes(red) && 'red', yes(wide) && 'wide')} href={href} off={off} say={say} onClick={onClick}>
      {icon && <Ic name={icon} />}<span>{words || children}</span>{iconAfter && <Ic name={iconAfter} />}
    </Tap>
  );
}
/** Buttons side by side, all equally wide. A round key keeps its size. */
export function Buttons({ children }) { return <div className="e-btns">{children}</div>; }
/** A round key with one icon. kind: raised, flat, solid (violet), end (red, hangs up). on: pressed in. news: a violet dot. */
export function Key({ icon, letters, say, kind = 'raised', on, news, size, off, href, onClick }) {
  const [own, turn] = useChosen(on, true), toggles = on != null && on !== '' && !href;
  return (
    <Tap {...hush} className={cx('e-key e-relief', kind, letters && 'letters', on != null && own && 'on')} style={size ? { '--size': px(size) } : undefined} href={href} off={off} say={say || letters || icon} aria-pressed={toggles ? own : undefined} onClick={onClick || (toggles ? turn : undefined)}>
      {letters || <Ic name={icon} />}{yes(news) && <span className="e-news" />}{say && <span className="e-tip" aria-hidden="true">{say}</span>}
    </Tap>
  );
}
/** Goes back one page. */
export function Back({ href, close, say = 'Back' }) { return <Key icon={yes(close) ? 'x-lg' : 'chevron-left'} href={href} say={say} />; }

/** Round keys with a word under each. The whole group counts as one raised part. Put KeyItem inside. */
export function Keys({ columns = 4, children }) { return <div className="e-grid" style={{ '--cols': columns }}>{children}</div>; }
/** One key with its word. big: an object you choose by sight, three to a row. */
export function KeyItem({ label, sub, tone, icon, obj, big, on, news, off, href, say }) {
  const [own, turn] = useChosen(on);
  const chosen = on != null && own;
  return (
    <Tap className={cx('e-key-item', yes(big) && 'big', chosen && 'on')} href={href} say={say} off={off} aria-pressed={on != null ? chosen : undefined} onClick={on != null && !href ? turn : undefined}>
      <span className="disc e-relief e-sinks"><Pic obj={obj} icon={icon} />{yes(news) && <span className="e-news" />}{chosen && <span className="e-chosen"><Ic name="check2" /></span>}</span>
      <Whole className={tone === 'bad' ? 'bad' : undefined}>{label}{sub && <small className={tone}>{sub}</small>}</Whole>
    </Tap>
  );
}
