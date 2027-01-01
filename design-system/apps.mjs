// The five canvases: what stands on which page, and in which order. Screens come from the apps themselves; nothing about how they look is said here.
// `only` takes the screens of a place whose name fits: a page with more than about forty screens opens slowly.
/** Not on a canvas: the list of all sample apps, the PIN of a shared computer, which only the reception app has, and the video visit, which is switched off. */
export const leftOut = (app, id) => id === 'stApps' || (id === 'stPin' && app !== 'reception') || (id === 'video' && app === 'patient');
/** Screens that show a face or a picture where others have a title. */
export const named = { specialtyDocs: 'Doctors for the heart', docProfile: 'One doctor', apptDetail: 'One visit' };
/** On a computer these have no menu beside them: a patient opens them from a link, or they hang on the wall of the waiting room. */
export const alone = /^(px|fdTv$)/;
/** What only the version with made-up data says, and what stands there instead. What has no words left goes. */
export const onlySample = [
  [/No email is sent\. The sample code is [\d ]+\./, ''],
  [/Sample PIN: \d+/, ''],
  [/ ?This demo sends nothing\./, ''],
  [/A simulated sample, not a real emergency\./, ''],
  [/^Demo controls$/, ''],
  [/^Sample chat$/, ''],
  [/^Pretend it is paid$/, 'It is paid'],
];
/** One screen that is seen in several ways: a board for each, read by apps/patient/test/design_test.dart as `anatomy-bones`. `own` is what the screen itself shows. `out`: a part that comes out in the same place, and the board that shows it. `near`, `chamber` and `which`: gone near with a key, a piece of the heart that is lit, and the question whose body to show. `pieces`: the pill that lights it, on the page of its part. */
export const ways = { anatomy: { own: 'organs', others: ['skin', 'muscles', 'bones', 'vessels', 'nerves', 'lymph', 'woman', 'near', 'chamber', 'which'], out: { Heart: 'organ' }, pieces: { 'Left main chamber': { of: 'organ', way: 'chamber' } } } };
const signIn = { name: 'Sign in', from: ['door'] };
export const apps = {
  patient: {
    title: 'EaseMyDisease, patient app', first: 'home',
    pages: [
      { name: 'Home', from: ['home', 'brief', 'start'] },
      { name: 'Medicines', from: ['medicines', 'pharmacy'] },
      { name: 'Track and reminders', from: ['track', 'reminders'] },
      { name: 'Records', from: ['records', 'research'] },
      { name: 'SOS and Medical ID', from: ['emergency'] },
      { name: 'Doctors and visits', from: ['doctors', 'visits'] },
      { name: 'ABHA', from: ['abha'] },
      { name: 'You and family', from: ['profile', 'family', 'insurance'] },
      { name: 'Help and privacy', from: ['help', 'privacy'] },
    ],
    dark: ['home', 'rx', 'rxDetail', 'track', 'ehr', 'anatomy', 'sos', 'doctors', 'chat', 'medical', 'abhaCard'],
  },
  owner: {
    title: 'EaseMyDisease, owner app', first: 'owner/owDay',
    pages: [{ name: 'Clinic', from: ['owner'] }, { name: 'Hospital', from: ['hospitalOwner'] }, { name: 'Head office of a chain', from: ['headOffice'] }, { name: 'Running the hospital', from: ['hospital'] }, { name: 'Store', from: ['store'] }, signIn],
    dark: ['owner/owDay', 'owner/owApprove', 'owner/owStaff', 'hospitalOwner/owHouse', 'hospitalOwner/mgBeds', 'headOffice/chBoard', 'hospital/mgHome', 'store/skStock'],
  },
  reception: {
    title: 'EaseMyDisease, reception app', first: 'desk/fdToday',
    pages: [{ name: 'Clinic desk', from: ['desk'] }, { name: 'Hospital desk', from: ['hospitalDesk'] }, { name: 'Billing', from: ['billing'] }, { name: 'Pharmacy counter', from: ['pharmacy'] }, signIn],
    dark: ['desk/fdToday', 'desk/fdWeek', 'desk/fdToken', 'hospitalDesk/blStays', 'hospitalDesk/blBill', 'pharmacy/pmQueue'],
  },
  doctor: {
    title: 'EaseMyDisease, doctor app', first: 'doctor/dxToday',
    pages: [{ name: 'Own practice', from: ['doctor'], only: /^(dx|st)/ }, { name: 'Running the clinic', from: ['doctor'], only: /^ow/ }, { name: 'Setting up', from: ['doctor'], only: /^su/ }, { name: 'What the patient sees', from: ['doctor'], only: /^px/ }, { name: 'Small clinic', from: ['clinicDoctor'] }, { name: 'Hospital', from: ['consultant'] }, { name: 'At home', from: ['homeDoctor'] }, { name: 'Pathologist', from: ['pathologist'] }, { name: 'Scans', from: ['scan'] }, signIn],
    dark: ['doctor/dxToday', 'doctor/dxConsult', 'doctor/dxRx', 'doctor/dxPatients', 'consultant/dxRound', 'homeDoctor/hvToday', 'pathologist/lbVerify', 'scan/lbScans'],
  },
  nurse: {
    title: 'EaseMyDisease, nurse app', first: 'ownNurse/hvToday',
    pages: [{ name: 'Own practice', from: ['ownNurse'] }, { name: 'Small clinic', from: ['clinicNurse'] }, { name: 'Hospital', from: ['nurse'] }, { name: 'At home', from: ['homeNurse'] }, { name: 'Lab', from: ['lab'] }, signIn],
    dark: ['ownNurse/hvToday', 'ownNurse/hvVisit', 'clinicNurse/nuQueue', 'nurse/nuWard', 'nurse/nuRound', 'nurse/nuHandover', 'lab/lbSamples'],
  },
};
