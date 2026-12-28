// main.jsx — screen registry + mount. Loaded last.

// hi: the screen can speak Hindi. tab, tabs, tabSet: the bar under it. dark: always night. sample: what it shows when opened without params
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
  sosPending:   { comp: ScreenSosRequest },
  sosActive:    { comp: ScreenSosActive },
  contacts:     { comp: ScreenContacts },
  medical:      { comp: ScreenMedical },

  // ehr
  catDetail:    { comp: ScreenCat, sample: { id: 'labs' } },
  labDetail:    { comp: ScreenLabDetail, sample: { id: 'lipid' } },
  upload:       { comp: ScreenUpload },
  share:        { comp: ScreenShare, sample: { what: 'Lipid Panel' } },
  anatomy:      { comp: ScreenAnatomy },
  organ:        { comp: ScreenOrgan, sample: { key: 'heart' } },

  // doctor
  docProfile:   { comp: ScreenDocProfile, sample: { id: 'rao' } },
  docResults:   { comp: ScreenDocResults },
  booking:      { comp: ScreenBooking, sample: { id: 'rao' } },
  bookingDone:  { comp: ScreenBookingDone, sample: { id: 'rao', paid: 549 } },
  video:        { comp: ScreenVideoCall, dark: true, sample: { id: 'rao' } },
  chat:         { comp: ScreenChat, sample: { id: 'rao' } },
  appointments: { comp: ScreenAppointments },
  pcpPicker:    { comp: ScreenPcpPicker },

  // meds + diet
  rx:           { comp: ScreenRx },
  rxNew:        { comp: ScreenRxNew },
  rxDetail:     { comp: ScreenRxDetail, sample: { id: 1 } },
  dietSheet:    { comp: ScreenDietSheet },

  // profile / settings
  account:      { comp: ScreenAccount },
  family:       { comp: ScreenFamily },
  insurance:    { comp: ScreenInsurance },
  notifPrefs:   { comp: ScreenNotifPrefs },
  language:     { hi: true, comp: ScreenLanguage },
  privacy:      { comp: ScreenPrivacy },
  notifications:{ comp: ScreenNotifications },

  // global search
  search:        { comp: ScreenSearch },

  // vault drill-ins
  recGroup:      { comp: ScreenRecGroup },
  recordDetail:  { comp: ScreenRecordDetail, sample: { cat: 'notes', i: 1 } },
  activity:      { comp: ScreenActivity },
  accessLog:     { comp: ScreenAccessLog },
  vitalDetail:   { comp: ScreenVitalDetail, sample: { metric: 'bp' } },
  vitals:        { comp: ScreenVitals },

  // doctors & booking
  specialties:   { comp: ScreenSpecialties },
  specialtyDocs: { comp: ScreenSpecialtyDocs, sample: { spec: 'Cardiology' } },
  payment:       { comp: ScreenPayment, sample: { id: 'rao' } },
  apptDetail:    { comp: ScreenApptDetail, sample: { id: 1 } },

  // sos extras
  incidents:     { comp: ScreenIncidents },
  incidentDetail:{ comp: ScreenIncidentDetail },
  addContact:    { comp: ScreenAddContact },
  editMedical:   { comp: ScreenEditMedical },

  // care, family, claims
  helpCenter:    { comp: ScreenHelpCenter },
  supportChat:   { comp: ScreenSupportChat, sample: { topic: 'Pharmacy order' } },
  familyMember:  { comp: ScreenFamilyMember },
  sharedRecords: { comp: ScreenSharedRecords },
  emergencyAuth: { comp: ScreenEmergencyAuth },
  claims:        { comp: ScreenClaims },

  // pharmacy & orders
  pharmacy:         { comp: ScreenPharmacy },
  refillCart:       { comp: ScreenRefillCart },
  pharmacyPick:     { comp: ScreenPharmacyPick, sample: { items: [1, 2] } },
  pharmacyCheckout: { comp: ScreenPharmacyCheckout, sample: { items: [1, 2], pharmacy: 'maple' } },
  orderDone:        { comp: ScreenOrderDone, sample: { items: [1, 2], pharmacy: 'Maple Pharmacy', total: 149 } },
  orderTrack:       { comp: ScreenOrderTrack },
  orders:           { comp: ScreenOrders },

  // trust
  compliance:       { comp: ScreenCompliance },
  consentArtefact:  { hi: true, comp: ScreenConsentArtefact, sample: { id: 'c1', kind: 'consent' } },
  privacyNotice:    { hi: true, comp: ScreenPrivacyNotice },
  dataRights:       { comp: ScreenDataRights },
  grievance:        { comp: ScreenGrievance },

  // abha (Ayushman Bharat Health Account)
  abhaHub:           { hi: true, comp: ScreenAbhaHub },
  abhaCreate:        { hi: true, comp: ScreenAbhaCreate },
  abhaCard:          { hi: true, comp: ScreenAbhaCard },
  abhaProfile:       { hi: true, comp: ScreenAbhaProfile },
  abhaConsent:       { hi: true, comp: ScreenAbhaConsent },
  abhaConsentReq:    { hi: true, comp: ScreenAbhaConsentReq, sample: { id: 'q1' } },
  abhaConsentDetail: { hi: true, comp: ScreenAbhaConsentDetail, sample: { id: 'c1' } },
  abhaScan:          { hi: true, comp: ScreenAbhaScan, dark: true },
  abhaRecords:       { hi: true, comp: ScreenAbhaRecords },
  abhaFacilities:    { hi: true, comp: ScreenAbhaFacilities },
  abhaDependents:    { hi: true, comp: ScreenAbhaDependents },
  abhaEmergency:     { hi: true, comp: ScreenAbhaEmergency },

  // solo clinic, first slice
  dxToday:   { comp: ScreenDxToday, tab: 'today', tabs: true, tabSet: 'clinic' },
  dxInbox:   { comp: ScreenDxInbox, tab: 'inbox', tabs: true, tabSet: 'clinic' },
  dxConsult: { comp: ScreenDxConsult },
  dxRx:      { comp: ScreenDxRx },
  pxBook:    { hi: true, comp: ScreenPxBook },
  pxChat:    { comp: ScreenPxChat },
  pxVisit:   { hi: true, comp: ScreenPxVisit },
  pxCheckin: { hi: true, comp: ScreenPxCheckin },
  pxConsent: { hi: true, comp: ScreenPxConsent },

  // tracking, the morning brief, research, AI access
  brief:          { comp: ScreenBrief },
  briefAsk:       { comp: ScreenBriefAsk },
  track:          { comp: ScreenTrack },
  trackTopic:     { comp: ScreenTrackTopic },
  measure:        { comp: ScreenMeasure },
  trackPlan:      { comp: ScreenTrackPlan },
  reminders:      { comp: ScreenReminders },
  sources:        { comp: ScreenSources },
  todo:           { comp: ScreenTodo },
  weekly:         { comp: ScreenWeekly },
  doctorView:     { comp: ScreenDoctorView },
  dxPatientTrack: { comp: ScreenDxPatientTrack },
  research:       { comp: ScreenResearch },
  researchDetail: { comp: ScreenResearchDetail },
  aiAccess:       { comp: ScreenAiAccess },
  onPhone:        { comp: ScreenOnPhone },
};

// Deep links for screenshots and for links from docs/plan: ?s=<screen key>&p=<JSON params>&t=dark. `sample` is what a screen shows when it is opened without params
const deepLink = new URLSearchParams(location.search);
window.INITIAL_SCREEN = Object.hasOwn(window.SCREENS, deepLink.get('s')) ? deepLink.get('s') : 'splash';
window.INITIAL_PARAMS = window.SCREENS[window.INITIAL_SCREEN].sample || {};
try { window.INITIAL_PARAMS = JSON.parse(deepLink.get('p')) || window.INITIAL_PARAMS; } catch (e) { /* a cut link opens the sample */ }

ReactDOM.createRoot(document.getElementById('root')).render(<AbhaProvider><PatientProvider><App /></PatientProvider></AbhaProvider>);
