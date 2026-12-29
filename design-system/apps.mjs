// The five canvases: what stands on which page, and in which order. Screens come from the apps themselves; nothing about how they look is said here.
/** Only in the preview: a list of all apps to jump to. */
export const leftOut = new Set(['stApps']);
const signIn = { name: 'Sign in', from: ['door'] };
export const apps = {
  patient: {
    title: 'EaseMyDisease, Patient app', first: 'home',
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
    dark: ['home', 'rx', 'rxDetail', 'track', 'ehr', 'sos', 'doctors', 'chat', 'medical', 'abhaCard'],
  },
  owner: {
    title: 'EaseMyDisease, Hospital Owner app', first: 'owner/owDay',
    pages: [{ name: 'Clinic', from: ['owner'] }, { name: 'Hospital', from: ['hospitalOwner'] }, { name: 'Head office of a chain', from: ['headOffice'] }, { name: 'Running the hospital', from: ['hospital'] }, { name: 'Store', from: ['store'] }, signIn],
    dark: ['owner/owDay', 'owner/owApprove', 'owner/owStaff', 'hospitalOwner/owHouse', 'hospitalOwner/mgBeds', 'headOffice/chBoard', 'hospital/mgHome', 'store/skStock'],
  },
  reception: {
    title: 'EaseMyDisease, Reception app', first: 'desk/fdToday',
    pages: [{ name: 'Clinic desk', from: ['desk'] }, { name: 'Hospital desk', from: ['hospitalDesk'] }, { name: 'Billing', from: ['billing'] }, { name: 'Pharmacy counter', from: ['pharmacy'] }, signIn],
    dark: ['desk/fdToday', 'desk/fdWeek', 'desk/fdToken', 'hospitalDesk/blStays', 'hospitalDesk/blBill', 'pharmacy/pmQueue'],
  },
  doctor: {
    title: 'EaseMyDisease, Doctor app', first: 'doctor/dxToday',
    pages: [{ name: 'Own practice', from: ['doctor'] }, { name: 'Small clinic', from: ['clinicDoctor'] }, { name: 'Hospital', from: ['consultant'] }, { name: 'At home', from: ['homeDoctor'] }, { name: 'Pathologist', from: ['pathologist'] }, { name: 'Scans', from: ['scan'] }, signIn],
    dark: ['doctor/dxToday', 'doctor/dxConsult', 'doctor/dxRx', 'doctor/dxPatients', 'consultant/dxRound', 'homeDoctor/hvToday', 'pathologist/lbVerify', 'scan/lbScans'],
  },
  nurse: {
    title: 'EaseMyDisease, Nurse app', first: 'ownNurse/hvToday',
    pages: [{ name: 'Own practice', from: ['ownNurse'] }, { name: 'Small clinic', from: ['clinicNurse'] }, { name: 'Hospital', from: ['nurse'] }, { name: 'At home', from: ['homeNurse'] }, { name: 'Lab', from: ['lab'] }, signIn],
    dark: ['ownNurse/hvToday', 'ownNurse/hvVisit', 'clinicNurse/nuQueue', 'nurse/nuWard', 'nurse/nuRound', 'nurse/nuHandover', 'lab/lbSamples'],
  },
};
