import { h, Fragment, cx, yes, list, Tap, Ic, Obj, Pic, OneOf, useChosen, useLive } from './core.jsx';
import { Avatar } from './lists.jsx';
import { Key } from './actions.jsx';

/** A whole screen: sets the sheet, light or dark, and the letters. clear: "Clear edges", a line round all that can be pressed. Everything else goes inside. */
export function Screen({ dark, clear, lang, bar = true, over, children }) {
  return (
    <div className="e-screen" data-theme={dark == null ? undefined : yes(dark) ? 'dark' : 'light'} data-edges={yes(clear) ? 'clear' : undefined} lang={lang}>
      {bar !== false && bar !== 'false' && <div className="e-status-bar" aria-hidden="true"><b>9:41</b><span><Ic name="broadcast" size={14} /><Ic name="wifi" size={14} /><Ic name="battery-full" size={16} /></span></div>}
      {children}{over}
    </div>
  );
}
/** The part of a screen that scrolls. end: the newest at the bottom, for a chat. */
export function Page({ end, center, children }) { return <div className={cx('e-page', yes(end) && 'end', yes(center) && 'mid')}>{children}</div>; }

/** The top of a page: back on the left, its name in the middle, at most two keys on the right (as children). */
export function Head({ title, sub, back, close, backSay = 'Back', pic, initials, leading, children }) {
  const left = back != null && back !== false;
  return (
    <header className="e-head">
      <div className="side">{leading}{left && <Key icon={yes(close) ? 'x-lg' : 'chevron-left'} say={backSay} href={typeof back === 'string' && back !== '' && back !== 'true' ? back : undefined} />}</div>
      <div className="mid"><h1>{(pic || initials) && <Avatar pic={pic} initials={initials} size={34} />}<span>{title}</span></h1>{sub && <small>{sub}</small>}</div>
      <div className="side">{children}</div>
    </header>
  );
}
/** The top of a page that is the root of a tab: a large name, and one key or avatar (as children). */
export function BigHead({ title, over, children }) {
  return <header className="e-big-head"><div>{over && <p>{over}</p>}<h1>{title}</h1></div><div className="side">{children}</div></header>;
}
/** Long words: terms, a notice, an article. Write h2, h3, p, ul, ol and blockquote inside, nothing else. */
export function Prose({ lang, children }) { return <article className="e-prose" lang={lang}>{children}</article>; }
/** The name of a group on the page, with an optional word to tap. */
export function Section({ title, action, href, first }) {
  return <div className={cx('e-section', action && 'has-action', yes(first) && 'first')}><h2>{title}</h2>{action && <Link href={href}>{action}</Link>}</div>;
}
/** Words that do something when you tap them. */
export function Link({ href, say, words, children }) { return <Tap className="e-link" href={href} say={say}>{words || children}</Tap>; }
/** The line under a dial that opens the list behind it. */
export function Under({ words, href, say, children }) { return <Tap className="e-under" href={href} say={say}><span>{words || children}</span><Ic name="chevron-right" /></Tap>; }
/** The actions of a screen, in reach under the page. */
export function Foot({ note, children }) { return <div className="e-foot">{children}{note && <small>{note}</small>}</div>; }

/** The bar at the bottom of a phone. Put Tab inside. */
export function TabBar({ sunk, children }) { return <div className={cx('e-tab-bar', yes(sunk) && 'sunk')}><nav className="e-relief e-up" aria-label="Main">{children}</nav></div>; }
/** One place in a TabBar or a Rail. dome: the red SOS in the middle. */
export function Tab({ label, icon, on, news, dome, href }) {
  const open = yes(on);
  return (
    <Tap className={cx('e-tab', !yes(dome) && 'e-relief', yes(dome) && 'dome', open && 'on')} href={href} aria-current={open ? 'page' : undefined}>
      {yes(dome) ? <span className="e-dome-well e-relief"><span className="e-dome-tab e-relief">{label}</span></span> : <Fragment><Ic name={icon} on={open} /><span>{label}</span>{yes(news) && <span className="e-news" />}</Fragment>}
    </Tap>
  );
}

/** A screen on a computer: put a Rail and a WideMain inside. */
export function Wide({ children }) { return <div className="e-wide">{children}</div>; }
export function WideMain({ children }) { return <main className="e-wide-main">{children}</main>; }
/** The bottom bar of a phone, stood up at the side of a computer. Put Tab inside. */
export function Rail({ name, obj, children }) { return <aside className="e-rail"><Obj name={obj} /><p>{name}</p><nav className="e-relief e-up" aria-label="Main">{children}</nav></aside>; }
/** The top of a page on a computer. Put Count and keys inside. */
export function WideHead({ title, sub, back, children }) {
  return <header className="e-wide-head">{back != null && back !== false && <Key icon="chevron-left" say="Back" href={typeof back === 'string' ? back : undefined} />}<div className="mid"><h1>{title}</h1>{sub && <p>{sub}</p>}</div>{children}</header>;
}
/** A number of the day with its word, in a WideHead. */
export function Count({ value, word }) { return <div className="e-number"><b>{value}</b>{word}</div>; }
/** Columns next to each other on a computer. Put Pane inside. */
export function Panes({ children }) { return <div className="e-panes">{children}</div>; }
export function Pane({ flex = 1, width, children }) { return <section className="e-pane" style={width ? { flex: `0 0 ${parseFloat(width)}px` } : { flex: `${flex} 1 0` }}><div className="in">{children}</div></section>; }

/** What lifts out of the bottom edge and asks one thing. Its buttons go into SheetFoot. */
export function Sheet({ title, sub, middle, children }) {
  return <div className={cx('e-over', yes(middle) && 'middle')}><section className="e-sheet" role="dialog" aria-label={title}><div className="handle" /><h2>{title}</h2>{sub && <p>{sub}</p>}<div className="body">{children}</div></section></div>;
}
export function SheetFoot({ children }) { return <div className="e-sheet-foot">{children}</div>; }
/** More actions behind the key with three dots. Put MenuItem inside. */
export function Menu({ top, children }) { return <div className="e-menu" role="menu" style={top ? { top: parseFloat(top) } : undefined}>{children}</div>; }
export function MenuItem({ words, icon, danger, href }) { return <Tap className={cx('e-menu-item e-relief', yes(danger) && 'danger')} href={href} role="menuitem"><Ic name={icon} /><span>{words}</span></Tap>; }
/** One message at the top: what worked, what is news, what failed. */
export function Toast({ words, kind = 'done', icon, action, href, inline }) {
  const box = <div className={cx('e-toast', kind)} role="status">{kind === 'done' ? <Done /> : <Ic name={icon || (kind === 'failed' ? 'exclamation-circle' : 'info-circle')} />}<span>{words}</span>{action && <Link href={href}>{action}</Link>}</div>;
  return yes(inline) ? box : <div className="e-toast-slot">{box}</div>;
}
/** A tick that draws itself: something was done. */
export function Done({ size = 28 }) { return <svg className="e-done" style={{ '--size': `${size}px` }} viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="12" /><path pathLength="1" d="m7 12.500 3.500 3.500L17 9" /></svg>; }
