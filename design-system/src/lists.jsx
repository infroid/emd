import { h, Fragment, cx, px, yes, Tap, Ic, Obj, Pic, isFace, OneOf, useChosen, useLive } from './core.jsx';

/** One raised group. What lies in it is flat: rows, facts, a chart. pad: for anything but rows. tone: violet, red. choice: one of its rows is picked. */
export function Slab({ pad, tone, choice, label, href, children }) {
  const cls = cx('e-slab e-relief', yes(pad) && 'pad', tone !== 'plain' && tone), body = yes(choice) ? <OneOf>{children}</OneOf> : children;
  return href ? <Tap className={cls} href={href} say={label}>{body}</Tap> : <div className={cls} role={yes(choice) ? 'radiogroup' : label ? 'group' : undefined} aria-label={label}>{body}</div>;
}

/** One line of a list, in a Slab. In front: icon, obj, a face or a place (pic, initials, avatar) or a day (day, month). At the end: value and unit, when, or children (a Switch, a Status). */
export function Row({ title, fact, sub, subTone, icon, obj, pic, picSize, initials, avatar, day, month, value, unit, valueSub, valueTone, when, press, href, acts, opens, danger, picked, many, news, say, lang, off, children }) {
  const choice = picked != null && picked !== '', [on, turn] = useChosen(picked, yes(many));
  const pressed = href || yes(press) || choice || yes(acts);
  const arrow = opens != null ? yes(opens) : pressed && !children && !choice && !yes(acts);
  const Box = pressed ? Tap : 'div';
  const front = day ? <Leaf day={day} month={month} /> : pic || initials || avatar ? <Avatar pic={pic} initials={initials} icon={avatar} size={picSize} /> : obj ? <Obj name={obj} /> : icon ? <span className="icon"><Ic name={icon} /></span> : null;
  const right = value != null || when || children || choice || arrow;
  return (
    <Box className={cx('e-row', pressed && 'press', yes(acts) && !choice && 'acts', choice && on && 'picked', yes(danger) && 'danger', yes(off) && 'off', news != null && news !== '' && (yes(news) ? 'news' : 'seen'))} {...(pressed ? { href, say, off, role: choice ? (yes(many) ? 'checkbox' : 'radio') : undefined, 'aria-checked': choice ? on : undefined, onClick: choice && !href ? turn : undefined } : {})}>
      {front}
      <span className="m">
        <span className="t" lang={lang}>{title}</span>
        {fact && <span className={cx('f', subTone)}>{fact}</span>}
        {sub && <span className={cx('s', !fact && subTone)}>{sub}</span>}
      </span>
      {right && (
        <span className="r">
          {value != null && <span className={cx('v', valueTone)}>{value}{unit && <small> {unit}</small>}{valueSub && <Fragment><br /><small>{valueSub}</small></Fragment>}</span>}
          {when && <span className="w">{when}</span>}
          {children}
          {choice && <Tick on={on} square={many} />}
          {arrow && <Ic name="chevron-right" style={{ fontSize: 14, color: 'var(--faint)' }} />}
        </span>
      )}
    </Box>
  );
}
/** The mark of a choice: round for one of several, square for any number. */
export function Tick({ on, square, wrong }) { return <span aria-hidden="true" className={cx('e-tick e-relief', yes(square) && 'square', yes(on) && 'on', yes(wrong) && 'wrong')}><Ic name="check-lg" /></span>; }

/** Name and value lines. Put Fact inside. */
export function Facts({ children }) { return <dl className="e-list">{children}</dl>; }
export function Fact({ name, value, tone, total }) { return <div className={cx('e-fact', yes(total) && 'total')}><dt>{name}</dt><dd className={tone}>{value}</dd></div>; }

/** Many of the same, on a computer. Put a TableHead and Line inside. */
export function Table({ label, children }) { return <div className="e-table e-slab e-relief" role="table" aria-label={label}>{children}</div>; }
export function TableHead({ children }) { return <div className="line top" role="row">{children}</div>; }
export function Line({ href, press, on, say, children }) {
  const cls = cx('line', (href || yes(press)) && 'press', yes(on) && 'on');
  return href || yes(press) ? <Tap className={cls} href={href} say={say}>{children}</Tap> : <div className={cls} role="row">{children}</div>;
}
const TURN = { up: 'ascending', down: 'descending' };
/** Words or a number in a Line, with a quiet second line. flex: how wide next to the others. head: the name of the column. sort: up, down, or can (a press sorts by it). */
export function Cell({ words, sub, tone, subTone, strong, end, flex = 2, head, sort, children }) {
  const [way, turn] = useLive(sort);
  if (sort) return <div className={cx('e-cell top', yes(end) && 'end')} style={{ '--flex': flex }} role="columnheader" aria-sort={TURN[way] || 'none'}><Tap className={cx('e-sort', TURN[way] && 'on')} onClick={() => turn(way === 'up' ? 'down' : 'up')}><span>{words}</span><Ic name={way === 'up' ? 'arrow-up' : 'arrow-down'} /></Tap></div>;
  return <div className={cx('e-cell', tone, yes(strong) && 'strong', yes(end) && 'end', yes(head) && 'top')} style={{ '--flex': flex }} role={yes(head) ? 'columnheader' : 'cell'}>{words}{sub && <small className={subTone}>{sub}</small>}{children}</div>;
}

/** A person or a place in a round dish: a face, an object, an icon, or first letters. */
export function Avatar({ pic, icon, initials, size, large }) {
  const s = size ? parseFloat(size) : yes(large) ? (pic ? 116 : 92) : 46;
  return <span aria-hidden="true" className={cx('e-av e-relief', s > 60 && 'large')} style={{ '--size': `${s}px` }}>{pic ? <Obj name={pic} /> : icon ? <Ic name={icon} /> : initials}</span>;
}
/** A few faces that overlap: "shared with 2". pics: names of faces, initials: letters. */
export function Faces({ pics, initials, label }) {
  const p = pics ? String(pics).trim().split(/[\s,]+/) : [], i = initials ? String(initials).trim().split(/[\s,]+/) : [];
  return <span className="e-faces" role="img" aria-label={label}>{p.map((x) => <Avatar key={x} pic={x} size={38} />)}{i.map((x, n) => <Avatar key={x + n} initials={x} size={38} />)}</span>;
}
/** The person or the place a screen is about. */
export function Who({ name, sub, pic, initials, small, children }) { return <div className="e-who">{yes(small) ? <Avatar pic={pic} initials={initials} size={92} /> : <Avatar pic={pic} initials={initials} large />}<h2>{name}</h2>{sub && <p>{sub}</p>}{children}</div>; }
/** A leaf of a calendar: day and month, or an icon. */
export function Leaf({ day, month, icon }) { return <span className="e-leaf e-relief" aria-hidden="true">{icon ? <Ic name={icon} /> : <Fragment><b>{day}</b>{month}</Fragment>}</span>; }
/** Folded away until someone asks. */
export function More({ title, icon, obj, open, quiet, children }) {
  return <details className={cx('e-more', yes(quiet) && 'quiet', obj && 'pic')} open={yes(open)}><summary>{obj && <Obj name={obj} />}{icon && <Ic name={icon} />}<span>{title}</span><i className="go"><Ic name="chevron-down" size={14} /></i></summary><div>{children}</div></details>;
}
/** Events one under the other on one line. Put Stop inside. */
export function Timeline({ children }) { return <div className="e-timeline">{children}</div>; }
export function Stop({ title, sub, state = 'done' }) { return <div className={cx('e-stop', state)} aria-current={state === 'now' ? 'step' : undefined}><b>{title}</b>{sub && <small>{sub}</small>}</div>; }

/** A state in one or two words. Fine needs no colour. tone: warn, bad, act. news: a violet dot. */
export function Status({ words, tone, news, children }) { return <span className={cx('e-status', tone, yes(news) && 'news')}>{words || children}</span>; }
/** A sentence with a sign in front, never a box. tone warn and bad bring their own sign. */
export function Note({ words, title, tone, icon, action, href, children }) {
  const sign = icon || { warn: 'exclamation-triangle', bad: 'exclamation-octagon' }[tone];
  return <div className={cx('e-note', tone)}>{sign && <Ic name={sign} />}<div>{title && <b>{title}</b>}{words}{children}{action && <div><Tap className="e-link" href={href}>{action}</Tap></div>}</div></div>;
}
/** Three or four short lines, an icon for each. Put Point inside. */
export function Points({ children }) { return <div className="e-points">{children}</div>; }
export function Point({ words, icon, children }) { return <div className="e-point"><Ic name={icon} /><span>{words || children}</span></div>; }
/** One line above saved data: offline, old, being updated. */
export function StateLine({ words, icon = 'cloud-slash', tone, action, href }) { return <div className={cx('e-state-line', tone)}><Ic name={icon} /><span>{words}</span>{action && <Tap className="e-link" href={href}>{action}</Tap>}</div>; }
