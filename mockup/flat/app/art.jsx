// art.jsx: flat pictograms in two tones, on a grid of 48. They stand in for the 3D objects of ../../neu/assets/obj
// under the same names. Colours come from tokens: --art, --art-soft and --art-hole (kit.css), so they follow light and dark.
const A = 'var(--art)', T = 'var(--art-soft)', W = 'var(--art-hole)';
const line = (w = 3, c = A) => ({ fill: 'none', stroke: c, strokeWidth: w, strokeLinecap: 'round', strokeLinejoin: 'round' });
const mirror = 'matrix(-1 0 0 1 48 0)';
const tube = (tip) => <><path d="M15 6h18l-2.6 27H17.600z" fill={T} /><rect x="13" y="4" width="22" height="5" rx="2.5" fill={A} /><path d="M18 33h12l1 9a2 2 0 0 1-2 2H19a2 2 0 0 1-2-2z" fill={A} />{tip}</>;
const DROP = 'M24 5c7 9 12.5 15.5 12.5 23a12.5 12.5 0 0 1-25 0C11.5 20.5 17 14 24 5z';
const HEART = 'M24 42C10 32.5 4.5 25.5 4.5 17.5 4.5 11 9.3 6.5 15 6.500c3.8 0 7 2 9 5.3 2-3.3 5.2-5.3 9-5.3 5.7 0 10.5 4.5 10.5 11C43.5 25.5 38 32.5 24 42z';
const EAR = <path d="M12 21C12 12 17.5 6 25 6s13 5.5 13 13c0 6-3 8.5-5.5 11.500S30 42 23 42c-4 0-6.5-2.5-6.5-6 0-5-4.5-7-4.5-15z" fill={T} />;
const doneTick = <path d="m17.5 30.5 5 5 9-10" className="art-tick" pathLength="1" {...line(3.6)} />;

const ART = {
  // medicines, one shape for each form, so they are told apart without reading
  tablet: <><circle cx="19" cy="20" r="14" fill={T} /><path d="M10 25.5 28 14.5" {...line(2.6)} /><circle cx="35" cy="35" r="9" fill={A} /><path d="m30 37.5 10-5" {...line(2.2, W)} /></>,
  capsule: <g transform="rotate(45 24 24)"><path d="M14.5 24V14a9.5 9.5 0 0 1 19 0v10z" fill={A} /><path d="M14.5 24v10a9.5 9.5 0 0 0 19 0V24z" fill={T} /><path d="M19 13.500v6" {...line(2.4, W)} /></g>,
  syrup: <><rect x="17" y="3" width="14" height="8" rx="2.5" fill={A} /><path d="M19 11h10v3c0 2.5 6 3.5 6 9v17a5 5 0 0 1-5 5H18a5 5 0 0 1-5-5V23c0-5.5 6-6.5 6-9z" fill={T} /><path d="M13 27h22v11H13z" fill={A} /><path d="M20 32.500h8" {...line(2.4, W)} /></>,
  pillbottle: <><rect x="11" y="4" width="26" height="9" rx="3" fill={A} /><path d="M14 15h20v24a5 5 0 0 1-5 5H19a5 5 0 0 1-5-5z" fill={T} /><rect x="14" y="21" width="20" height="14" fill={W} /><path d="M20 28h8M24 24v8" {...line(2.6)} /></>,
  lozenge: <><path d="M24 5 42 15.500v17L24 43 6 32.500v-17z" fill={T} strokeLinejoin="round" stroke={T} strokeWidth="3" /><path d="M24 14.5 33.5 20v8.500L24 34l-9.5-5.500V20z" fill={A} /></>,
  tongue: <><path d="M5 15c6-5 12-6 19-2.500C31 9 37 10 43 15c-2 4-9 6-19 6S7 19 5 15z" fill={T} /><path d="M13 23c3 1 7 1.5 11 1.500S32 24 35 23v8a11 11 0 0 1-22 0z" fill={A} /><circle cx="24" cy="31" r="4" fill={W} /></>,
  nose: <><path d="M20 4h8l1.5 12h-11z" fill={A} /><path d="M14 19a3 3 0 0 1 3-3h14a3 3 0 0 1 3 3v20a5 5 0 0 1-5 5H19a5 5 0 0 1-5-5z" fill={T} /><path d="M14 27h20v8H14z" fill={A} /><path d="M37 5l4-2M38 10h5M37 15l4 2" {...line(2.2)} /></>,
  eyedrop: <><g transform="rotate(40 26 18)"><rect x="19.5" y="-3" width="13" height="13" rx="6" fill={A} /><rect x="17.5" y="9" width="17" height="4.5" rx="2" fill={A} /><path d="M21 13.500h10V25l-3 5h-4l-3-5z" fill={T} /></g><path d="M11 32c3 4 5 6.2 5 9a5 5 0 0 1-10 0c0-2.8 2-5 5-9z" fill={A} /></>,
  ear: <>{EAR}<path d="M18.5 20c0-4.5 3-7.5 6.7-7.5 3.8 0 6.3 2.7 6.3 6.5 0 5-6.5 5.5-6.5 11" {...line(3.2)} /></>,
  suppository: <g transform="rotate(35 24 24)"><path d="M24 3c6 6 9.5 13 9.5 21h-19C14.5 16 18 9 24 3z" fill={A} /><path d="M14.5 26h19v13a5 5 0 0 1-5 5h-9a5 5 0 0 1-5-5z" fill={T} /></g>,
  cream: tube(<path d="M20 15h8M19.8 21h8.4" {...line(2.6)} />),
  ointment: <><rect x="6" y="10" width="36" height="10" rx="3.5" fill={A} /><path d="M9 22h30v13a7 7 0 0 1-7 7H16a7 7 0 0 1-7-7z" fill={T} /><path d="M24 26v10M19 31h10" {...line(3)} /></>,
  gel: tube(<path d="M24 12.500c3 4 5 6.2 5 9a5 5 0 0 1-10 0c0-2.8 2-5 5-9z" fill={A} />),
  patch: <g transform="rotate(-45 24 24)"><rect x="2" y="14" width="44" height="20" rx="10" fill={T} /><rect x="15.5" y="14" width="17" height="20" fill={A} /><path d="M21 20.500h.01M27 20.500h.01M21 27.500h.01M27 27.500h.01" {...line(3, W)} /></g>,
  inhaler: <><g transform="rotate(8 24 18)"><rect x="20" y="3" width="13" height="15" rx="3" fill={A} /></g><path d="M17 15h18l-2.5 21a6 6 0 0 1-6 5H9a4 4 0 0 1-4-4v-3a4 4 0 0 1 4-4h6.500z" fill={T} /><rect x="3" y="28" width="7" height="15" rx="2.5" fill={A} /></>,
  nebulizer: <><path d="M10 9c5-4 23-4 28 0 3 8 0 20-7 24H17C10 29 7 17 10 9z" fill={T} /><path d="M17 19c4-2.5 10-2.5 14 0" {...line(2.8)} /><rect x="18" y="31" width="12" height="9" rx="3" fill={A} /><path d="M24 40v2c0 3 4 3 7 2" {...line(2.8)} /></>,
  injection: <g transform="rotate(45 24 24)"><path d="M24 38v9" {...line(2.4)} /><rect x="17" y="13" width="14" height="22" rx="2.5" fill={T} /><path d="M17 22h14v10.500a2.5 2.5 0 0 1-2.5 2.500h-9a2.5 2.5 0 0 1-2.5-2.500z" fill={A} /><path d="M21.5 35h5v4h-5zM22.5 5h3v8h-3z" fill={A} /><path d="M17.5 4h13" {...line(3.4)} /></g>,
  iv: <><path d="M24 2.500v4" {...line(3)} /><rect x="12" y="6" width="24" height="27" rx="6" fill={T} /><path d="M12 18h24v9a6 6 0 0 1-6 6H18a6 6 0 0 1-6-6z" fill={A} /><path d="M24 33v5c0 6 9 6 9 0" {...line(2.8)} /></>,

  // body
  heart: <><path d={HEART} fill={A} /><path d="M12 18c0-2.5 1.7-4.3 4-4.3" {...line(3, W)} /></>,
  lungs: <><path d="M24 5v14" {...line(3.4)} />{[0, 1].map(i => <path key={i} transform={i ? mirror : undefined} d="M20.5 15c-1.2-3.5-5-2.5-8 1.500C8 22.5 5 30.5 5 37c0 4 3.5 5 7 3.800l5.5-2c2.2-.8 3-2 3-4.300z" fill={i ? T : A} />)}</>,
  brain: <>{[0, 1].map(i => <path key={i} transform={i ? mirror : undefined} d="M22.5 7.500c-2.7-2.5-8-2-9.3 1.7-4 .3-6.7 4-5.5 7.8-3.5 2.5-3.7 8-.5 10.7-.8 4.3 2.5 7.8 6.5 7.6 1.8 4 6.3 5.2 8.8 3z" fill={i ? T : A} />)}</>,
  liver: <><path d="M5 17C12 9 30 8 42 11c2.5.700 2 3.5 0 5-7 5-10 10-18 14-6 3.5-8 9-13 8-6-1.5-8-14-6-21z" fill={T} /><path d="M27 9.700C36 9 40 10.5 42 11c2.5.700 2 3.5 0 5-4.5 3.2-7.3 6.5-11 9.5-1-5-3-10-4-15.800z" fill={A} /></>,
  kidney: <>{[0, 1].map(i => <path key={i} transform={i ? mirror : undefined} d="M14 9C7.5 9 4 15.5 4 23.500S7.5 39 13.5 39c4.5 0 6-4 4-7.5-2-3-2-6 .5-9C21.5 18 20 9 14 9z" fill={i ? T : A} />)}</>,
  stomach: <><path d="M17 5v8c0 6-9 7-9 17 0 8 6 13 14 13 11 0 19-8 19-19 0-8-5-13-11-13-5 0-7 3-7.5 6V5z" fill={T} /><path d="M9 26c-.6 1.2-1 2.5-1 4 0 8 6 13 14 13 9 0 16-5.3 18.3-13.300C32 34 28 24 20 24c-4 0-8 .5-11 2z" fill={A} /></>,
  gut: <><rect x="4" y="5" width="40" height="38" rx="12" fill={T} /><path d="M13 15h20a4.5 4.5 0 0 1 0 9H15a4.5 4.5 0 0 0 0 9h20" {...line(5)} /></>,
  blood: <><path d={DROP} fill={A} /><path d="M17.5 28.500a6.5 6.5 0 0 0 5 6.3" {...line(3, W)} /></>,
  artery: <><path d="M24 44V27M24 27 11 8M24 27 37 8" {...line(11, T)} /><path d="M24 44V27M24 27 11 8M24 27 37 8" {...line(3.6)} /></>,
  bone: <g transform="rotate(45 24 24)"><path d="M20 12a5.5 5.5 0 1 0-4-9.500A5.5 5.5 0 0 0 20 12zM28 12a5.5 5.5 0 1 1 4-9.500A5.5 5.5 0 0 1 28 12z" fill={A} /><rect x="19.5" y="7" width="9" height="34" fill={T} /><circle cx="18.5" cy="41" r="5.5" fill={A} /><circle cx="29.5" cy="41" r="5.5" fill={A} /><circle cx="18.5" cy="7" r="5.5" fill={A} /><circle cx="29.5" cy="7" r="5.5" fill={A} /></g>,
  joint: <><path d="M17 3h14v11a9 9 0 0 1-14 0z" fill={T} /><path d="M17 45h14V34a9 9 0 0 0-14 0z" fill={T} /><circle cx="24" cy="24" r="8" fill={A} /></>,
  muscle: <><path d="M6 30c0-9 5-20 11-23 3-1.5 6 1 5 4l-2.5 6c7-2 21 0 22 12 .5 8-7 12-16 12C14 41 6 38 6 30z" fill={T} /><path d="M22 26c4-3 11-2 13 3" {...line(3.4)} /></>,
  eye: <><path d="M3 24C9 14 16 10 24 10s15 4 21 14c-6 10-13 14-21 14S9 34 3 24z" fill={T} /><circle cx="24" cy="24" r="8.5" fill={A} /><circle cx="27" cy="21" r="2.6" fill={W} /></>,
  jaw: <><path d="M24 10c-4-3.5-9-5-13-2.500S6 17 8 22c2 5 2 8 3 13 .8 4.5 2 8 5 8 4.5 0 3-12 8-12s3.5 12 8 12c3 0 4.2-3.5 5-8 1-5 1-8 3-13 2-5 1-12-3-14.500S28 6.5 24 10z" fill={T} /><path d="M15 14c-2.5.500-3.5 3-2.5 6" {...line(3)} /></>,
  larynx: <><path d="M15 5h18l-3.5 13v20a5.5 5.5 0 0 1-11 0V18z" fill={T} /><path d="M19 23h10M19 29h10M19 35h10" {...line(3)} /></>,
  lymph: <><path d="M24 24 10 11M24 24l15-10M24 24l-8 16M24 24l13 12" {...line(3, T)} /><circle cx="24" cy="24" r="8" fill={A} /><circle cx="10" cy="11" r="5" fill={T} /><circle cx="39" cy="14" r="5" fill={T} /><circle cx="16" cy="40" r="5" fill={T} /><circle cx="37" cy="36" r="5" fill={T} /></>,
  neuron: <><path d="M20 19 8 7M18 22 4 24M20 27 10 40M27 25l16 13M25 17l3-13M28 22l14-6" {...line(3, T)} /><circle cx="23" cy="22" r="9" fill={A} /><circle cx="23" cy="22" r="3" fill={W} /></>,
  cell: <><circle cx="24" cy="24" r="19" fill={T} /><circle cx="21" cy="26" r="8.5" fill={A} /><path d="M33 15h.01M35 27h.01M30 35h.01" {...line(4.5)} /></>,
  dopamine: <><path d="M14 16v14l12 7 11-7V16l-11-7z" {...line(3.2, T)} /><path d="M37 16l7-5" {...line(3.2, T)} /><circle cx="14" cy="16" r="5" fill={A} /><circle cx="26" cy="37" r="5" fill={A} /><circle cx="37" cy="16" r="5" fill={A} /></>,
  gallbladder: <><path d="M27 5c-1 7-3 9-8 13-6 5-9 10-7 17 2 6 9 9 16 6s11-11 8-19c-2-5-5-8-4-16" fill={T} /><path d="M12 31c0 7 7 13 16 10 7-2.7 10-9 9.3-15.500C30 30 20 26 12 31z" fill={A} /></>,

  // moments
  calendar: <><rect x="6" y="9" width="36" height="34" rx="7" fill={T} /><path d="M6 19v-3a7 7 0 0 1 7-7h22a7 7 0 0 1 7 7v3z" fill={A} /><path d="M16 5v8M32 5v8" {...line(3.4)} />{doneTick}</>,
  bag: <><path d="M9 15h30l2.5 23a5 5 0 0 1-5 5.500h-25a5 5 0 0 1-5-5.500z" fill={T} /><path d="M17 20v-7a7 7 0 0 1 14 0v7" {...line(3.2)} />{doneTick}</>,
  tick: <><circle cx="24" cy="24" r="19" fill={T} /><path d="m15.5 24.5 6 6 11.5-12" className="art-tick" pathLength="1" {...line(4)} /></>,
  report: <><path d="M10 9a5 5 0 0 1 5-5h13l11 11v24a5 5 0 0 1-5 5H15a5 5 0 0 1-5-5z" fill={T} /><path d="M28 4l11 11h-8a3 3 0 0 1-3-3z" fill={A} /><path d="M16 23h12M16 29.500h16M16 36h9" {...line(2.8)} /></>,
  scooter: <><path d="M30 8h6l5 22M4 17h13v10" {...line(3.2)} /><rect x="3" y="8" width="16" height="13" rx="3" fill={A} /><path d="M4 31c0-5 4-8 9-8h9c1 5 3 7 9 7l3-7 7 8v3H4z" fill={T} /><circle cx="13" cy="36" r="6.5" fill={A} /><circle cx="37" cy="36" r="6.5" fill={A} /><circle cx="13" cy="36" r="2" fill={W} /><circle cx="37" cy="36" r="2" fill={W} /></>,
  idcard: <><rect x="4" y="9" width="40" height="30" rx="6" fill={T} /><circle cx="16" cy="21" r="5" fill={A} /><path d="M8.5 34c0-5 3.5-7.5 7.5-7.500s7.5 2.5 7.5 7.500z" fill={A} /><path d="M29 20h9M29 27h9" {...line(2.8)} /></>,
  chat: <><path d="M5 13a6 6 0 0 1 6-6h20a6 6 0 0 1 6 6v10a6 6 0 0 1-6 6H18l-8 7v-7a5.5 5.5 0 0 1-5-6z" fill={T} /><path d="M20 24a5 5 0 0 1 5-5h13a5 5 0 0 1 5 5v8a5 5 0 0 1-4 5v5l-6-5h-8a5 5 0 0 1-5-5z" fill={A} /><path d="M27 28h.01M32 28h.01M37 28h.01" {...line(3.4, W)} /></>,
  // two people, one leaning on the other: the mark of the brand, drawn flat
  care: <><circle cx="17" cy="11" r="6.5" fill={A} /><path d="M6 44V29c0-7 4.5-11 11-11 5 0 8 3 9.5 7.500L31 36l-5 2.500L22 31v13z" fill={A} /><circle cx="34.5" cy="19" r="5.5" fill={T} /><path d="M25 44v-4.500l7-3.5-3-8.500c1.5-1.5 3.5-2 5.5-2 5 0 8.5 3.5 8.5 9V44z" fill={T} /></>,
};
Object.assign(ART, { skeleton: ART.bone, suspension: ART.pillbottle });

function Obj({ src, name, size = 40, style }) {
  const key = name || (src || '').split('/').pop().replace(/\.\w+$/, '');
  if (!ART[key]) return <img className="obj" src={`../neu/${src || `assets/obj/${name}.webp`}`} alt="" width={size} height={size} style={style} />;
  return <svg className="obj" viewBox="0 0 48 48" width={size} height={size} style={style} aria-hidden="true">{ART[key]}</svg>;
}
Object.assign(window, { ART, Obj });
