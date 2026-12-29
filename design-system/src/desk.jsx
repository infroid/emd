// What a computer needs and a phone does not: a mouse has no finger to feel with, and there is room for long tables and files.
import { h, cx, yes, num, Tap, Ic, Obj, hush } from './core.jsx';
import { Button, Key } from './actions.jsx';
import { Avatar } from './lists.jsx';

/** A short word with its meaning, shown on mouse over, on focus and on a tap. Never the only place for something that matters. open: shown now. */
export function Tip({ term, words, open }) {
  return <span className={cx('e-tip-on e-tap', yes(open) && 'open')} tabIndex={0} aria-label={`${term}: ${words}`} {...hush}><span aria-hidden="true">{term}</span><span className="e-tip" aria-hidden="true">{words}</span></span>;
}
/** Under a long table: what is shown of how many, and a page back or on. size: how many on a page. */
export function Pager({ from = 1, size = 25, of, less = 'Page before', more = 'Next page', lessHref, moreHref, words }) {
  const a = num(from), total = num(of, 0), b = Math.min(a + num(size) - 1, total);
  return <nav className="e-pager" aria-label="Pages"><span aria-live="polite">{words || `${a} to ${b} of ${total}`}</span><Key icon="chevron-left" kind="flat" say={less} off={a <= 1} href={lessHref} /><Key icon="chevron-right" kind="flat" say={more} off={b >= total} href={moreHref} /></nav>;
}
/** A place to let go of a file with the mouse, and a button for those who do not drag. over: a file hangs above it. */
export function Drop({ words, sub, obj = 'upload', action = 'Choose a file', over, off, href }) {
  return <div className={cx('e-drop', yes(over) && 'over', yes(off) && 'off')}><Obj name={obj} /><div className="m"><b>{words}</b>{sub && <small>{sub}</small>}</div><Button kind="secondary" small words={action} off={off} href={href} /></div>;
}
/** One file: on its way (share: 0 to 1), there (state done) or not (state failed). words: what to say about it, always. retry: only when trying again can help. */
export function Upload({ name, words, obj = 'pdf', share, state = 'going', retry, stop = 'Take it out' }) {
  const failed = state === 'failed';
  return (
    <div className={cx('e-upload', state)}>
      <Avatar pic={obj} />
      <div className="m"><span className="t">{name}</span><span className={cx('s', failed && 'bad')} role="status">{state === 'done' && <Ic name="check-lg" />}{words}</span>{failed && retry && <Tap className="e-link">{retry}</Tap>}{state === 'going' && <div className="e-groove e-relief e-track" aria-hidden="true"><i style={{ width: `${Math.max(0, Math.min(1, num(share, 0))) * 100}%` }} /></div>}</div>
      <Key icon="x-lg" kind="flat" say={stop} />
    </div>
  );
}
