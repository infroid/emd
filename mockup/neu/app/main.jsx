// main.jsx — screen registry + mount. Loaded last.

window.SCREENS = {
  // auth (sign-in choices + OTP are bottom sheets raised over the splash/confirm)
  splash:       { comp: ScreenSplash },
  confirm:      { comp: ScreenConfirm },

  // tab roots (persistent bottom bar)
  home:         { comp: ScreenHome,    tab: 'home',    tabs: true },
  ehr:          { comp: ScreenEhr,     tab: 'records', tabs: true },
  sos:          { comp: ScreenSos,     tab: 'sos',     tabs: true },
  doctors:      { comp: ScreenDoctors, tab: 'doctors', tabs: true },
  profile:      { comp: ScreenProfile, tab: 'profile', tabs: true },

  // sos
  sosPending:   { comp: ScreenSosRequest, bleed: true },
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
  docResults:   { comp: ScreenDocResults },
  booking:      { comp: ScreenBooking },
  bookingDone:  { comp: ScreenBookingDone },
  video:        { comp: ScreenVideoCall, bleed: true, dark: true },
  chat:         { comp: ScreenChat },
  appointments: { comp: ScreenAppointments },
  pcpPicker:    { comp: ScreenPcpPicker },

  // meds + diet
  rx:           { comp: ScreenRx },
  rxNew:        { comp: ScreenRxNew },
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

  // global search
  search:        { comp: ScreenSearch },

  // vault drill-ins
  recGroup:      { comp: ScreenRecGroup },
  recordDetail:  { comp: ScreenRecordDetail },
  activity:      { comp: ScreenActivity },
  accessLog:     { comp: ScreenAccessLog },
  vitalDetail:   { comp: ScreenVitalDetail },
  vitals:        { comp: ScreenVitals },

  // doctors & booking
  specialties:   { comp: ScreenSpecialties },
  specialtyDocs: { comp: ScreenSpecialtyDocs },
  payment:       { comp: ScreenPayment },
  apptDetail:    { comp: ScreenApptDetail },

  // sos extras
  incidents:     { comp: ScreenIncidents },
  incidentDetail:{ comp: ScreenIncidentDetail },
  addContact:    { comp: ScreenAddContact },
  editMedical:   { comp: ScreenEditMedical },

  // care, family, claims
  helpCenter:    { comp: ScreenHelpCenter },
  supportChat:   { comp: ScreenSupportChat },
  familyMember:  { comp: ScreenFamilyMember },
  sharedRecords: { comp: ScreenSharedRecords },
  emergencyAuth: { comp: ScreenEmergencyAuth },
  claims:        { comp: ScreenClaims },

  // pharmacy & orders
  pharmacy:         { comp: ScreenPharmacy },
  refillCart:       { comp: ScreenRefillCart },
  pharmacyPick:     { comp: ScreenPharmacyPick },
  pharmacyCheckout: { comp: ScreenPharmacyCheckout },
  orderDone:        { comp: ScreenOrderDone },
  orderTrack:       { comp: ScreenOrderTrack },
  orders:           { comp: ScreenOrders },

  // trust
  compliance:       { comp: ScreenCompliance },
  consentArtefact:  { comp: ScreenConsentArtefact },
  privacyNotice:    { comp: ScreenPrivacyNotice },
  dataRights:       { comp: ScreenDataRights },
  grievance:        { comp: ScreenGrievance },

  // abha (Ayushman Bharat Health Account)
  abhaHub:           { comp: ScreenAbhaHub },
  abhaCreate:        { comp: ScreenAbhaCreate },
  abhaCard:          { comp: ScreenAbhaCard },
  abhaProfile:       { comp: ScreenAbhaProfile },
  abhaConsent:       { comp: ScreenAbhaConsent },
  abhaConsentReq:    { comp: ScreenAbhaConsentReq },
  abhaConsentDetail: { comp: ScreenAbhaConsentDetail },
  abhaScan:          { comp: ScreenAbhaScan, bleed: true, dark: true },
  abhaRecords:       { comp: ScreenAbhaRecords },
  abhaFacilities:    { comp: ScreenAbhaFacilities },
  abhaDependents:    { comp: ScreenAbhaDependents },
  abhaEmergency:     { comp: ScreenAbhaEmergency, bleed: true },

  // solo clinic, first slice
  dxToday:   { comp: ScreenDxToday, tab: 'today', tabs: true, tabSet: 'clinic' },
  dxInbox:   { comp: ScreenDxInbox, tab: 'inbox', tabs: true, tabSet: 'clinic' },
  dxConsult: { comp: ScreenDxConsult },
  dxRx:      { comp: ScreenDxRx },
  waBook:    { comp: ScreenWaBook, bleed: true },
  waFollow:  { comp: ScreenWaFollow, bleed: true },
  pxVisit:   { comp: ScreenPxVisit },
  pxCheckin: { comp: ScreenPxCheckin },
  pxConsent: { comp: ScreenPxConsent },
};

// Deep links for screenshots and for links from docs/plan: ?s=<screen key>&p=<JSON params>&t=dark
const deepLink = new URLSearchParams(location.search);
window.INITIAL_SCREEN = window.SCREENS[deepLink.get('s')] ? deepLink.get('s') : 'splash';
window.INITIAL_PARAMS = JSON.parse(deepLink.get('p') || '{}');

ReactDOM.createRoot(document.getElementById('root')).render(<AbhaProvider><PatientProvider><App /></PatientProvider></AbhaProvider>);
