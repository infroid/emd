// main.jsx — screen registry + mount. Loaded last.

window.SCREENS = {
  // auth
  splash:       { comp: ScreenSplash },
  login:        { comp: ScreenLogin },
  signup:       { comp: ScreenSignup },
  otp:          { comp: ScreenOtp },

  // tab roots (persistent bottom bar)
  home:         { comp: ScreenHome,    tab: 'home',    tabs: true },
  ehr:          { comp: ScreenEhr,     tab: 'records', tabs: true },
  sos:          { comp: ScreenSos,     tab: 'sos',     tabs: true },
  doctors:      { comp: ScreenDoctors, tab: 'doctors', tabs: true },
  profile:      { comp: ScreenProfile, tab: 'profile', tabs: true },

  // sos
  sosActive:    { comp: ScreenSosActive, bleed: true },
  contacts:     { comp: ScreenContacts },
  medical:      { comp: ScreenMedical },

  // ehr
  catDetail:    { comp: ScreenCat },
  labDetail:    { comp: ScreenLabDetail },
  upload:       { comp: ScreenUpload },
  share:        { comp: ScreenShare },
  anatomy:      { comp: ScreenAnatomy },
  organ:        { comp: ScreenOrgan, bleed: true },

  // doctor
  docProfile:   { comp: ScreenDocProfile },
  booking:      { comp: ScreenBooking },
  bookingDone:  { comp: ScreenBookingDone },
  video:        { comp: ScreenVideoCall, bleed: true, dark: true },
  chat:         { comp: ScreenChat },
  appointments: { comp: ScreenAppointments },

  // meds + diet
  rx:           { comp: ScreenRx },
  rxDetail:     { comp: ScreenRxDetail },
  dietSheet:    { comp: ScreenDietSheet },

  // profile / settings
  account:      { comp: ScreenAccount },
  family:       { comp: ScreenFamily },
  insurance:    { comp: ScreenInsurance },
  notifPrefs:   { comp: ScreenNotifPrefs },
  language:     { comp: ScreenLanguage },
  privacy:      { comp: ScreenPrivacy },
  notifications:{ comp: ScreenNotifications },
};

// Slice-1 (solo-clinic) screens — see docs/prd/first-slice-solo-clinic.md
Object.assign(window.SCREENS, {
  dxToday:   { comp: ScreenDxToday,   tab: 'today', tabs: true, tabbar: DxTabBar },
  dxInbox:   { comp: ScreenDxInbox,   tab: 'inbox', tabs: true, tabbar: DxTabBar },
  dxConsult: { comp: ScreenDxConsult },
  dxRx:      { comp: ScreenDxRx },
  waBook:    { comp: ScreenWaBook,    bleed: true },
  waFollow:  { comp: ScreenWaFollow,  bleed: true },
  pxVisit:   { comp: ScreenPxVisit },
  pxCheckin: { comp: ScreenPxCheckin },
  pxConsent: { comp: ScreenPxConsent },
});

// Deep link for screenshots/reviews: ?s=<screenKey>&p=<json params>&t=dark
const _q = new URLSearchParams(location.search);
window.INITIAL_SCREEN = _q.get('s') || 'splash';
window.INITIAL_PARAMS = null;
if (_q.get('s')) {
  try { window.INITIAL_PARAMS = JSON.parse(_q.get('p') || '{}'); }
  catch (e) { console.warn('Ignoring malformed ?p= params', e); window.INITIAL_PARAMS = {}; }
}
window.INITIAL_THEME = _q.get('t') === 'dark' ? 'dark' : 'light';

ReactDOM.createRoot(document.getElementById('root')).render(<App />);
