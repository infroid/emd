// data.jsx — shared sample data for the EMD prototype. Exposed as window.DB.

const USER = {
  name: 'Aarav Patel', first: 'Aarav', initials: 'AP', tone: 'purple',
  phone: '+91 98765 43210', email: 'aarav.patel@email.com',
  dob: '14 Mar 1991', age: 34, sex: 'Male', blood: 'O+',
  height: '175 cm', weight: '78 kg', address: '12, 4th Block, Koramangala, Bengaluru 560095',
  conditions: ['Type II diabetes', 'Asthma'], allergies: ['Penicillin', 'Peanuts'],
  meds: ['Metformin 500mg', 'Albuterol inhaler'],
  insurance: { carrier: 'Sample Health', plan: 'Family Cover Plus', member: 'SH-2291-4408', group: 'FGH-77120' },
  healthScore: 82,
  abha: { number: '91-4271-8850-3369', address: 'aarav.patel@abdm' },
};

const CONTACTS = [
  { name: 'Aanya Patel', rel: 'Spouse', phone: '+91 98200 11991', tone: 'red', initials: 'AP', primary: true },
  { name: 'Raj Patel', rel: 'Father', phone: '+91 98860 22114', tone: 'blue', initials: 'RP' },
  { name: 'Dr. Amita Rao', rel: 'Primary physician', phone: '+91 90080 77881', tone: 'blue', initials: 'AR' },
];

// Doctor catalogue. Fields mirror what a doctor fills into their own EMD
// profile (self-service): qualifications, alma mater, sub-specialities, medical
// registration, per-mode fees and next availability — the raw material the
// comprehensive search filters on.
// CREDENTIALS — single source of truth. Each clinician holds exactly ONE
// registration: reg '<council code> <serial>' (e.g. 'KMC 00001'), regCouncil
// (issuing State Medical Council) and regVerifiedOn (when EMD last checked it
// against the NMC doctor registry). hprId exists ONLY where the ABDM Health
// Professional Registry genuinely holds the doctor — a separate credential,
// never merged into reg. Every surface (result cards, docProfile, consent
// screens, artefact JSON) reads these via DB.docCred — no screen authors its own.
const DOCTORS = [
  { id: 'rao', initials: 'AR', tone: 'blue', name: 'Dr. Amita Rao', spec: 'Cardiologist', specKey: 'Cardiology', gender: 'F', exp: '14 yr', expYr: 14, rating: '4.9', reviews: '412', distance: '3.4 km', distKm: 3.4, price: '₹600', feeVideo: 600, feeClinic: 800, online: true, hospital: 'Lakeside Hospital', city: 'Bengaluru', langs: 'EN · HI', qual: 'MBBS, MD (Medicine), DM (Cardiology)', degrees: ['MBBS', 'MD', 'DM'], college: 'State MC, New Delhi', gradYear: 2009, reg: 'KMC 00001', regCouncil: 'Karnataka Medical Council', regVerifiedOn: '02 Jun 2026', hprId: '00-0000-0000-0001', subspec: ['Interventional cardiology', 'Arrhythmia', 'Preventive heart care'], nextSlot: 'Today, 4:30 PM', verified: true, about: 'Board-certified cardiologist focused on preventive heart health and arrhythmia management.' },
  { id: 'rivera', initials: 'MR', tone: 'purple', name: 'Dr. Marcus Rivera', spec: 'General Physician', specKey: 'General medicine', gender: 'M', exp: '8 yr', expYr: 8, rating: '4.8', reviews: '1.2k', distance: '1.3 km', distKm: 1.3, price: '₹400', feeVideo: 400, feeClinic: 500, online: true, hospital: 'Maple Clinic', city: 'Bengaluru', langs: 'EN · KN', qual: 'MBBS, MD (General Medicine)', degrees: ['MBBS', 'MD'], college: "State Medical College, Bengaluru", gradYear: 2015, reg: 'KMC 00002', regCouncil: 'Karnataka Medical Council', regVerifiedOn: '19 May 2026', hprId: '00-0000-0000-0002', subspec: ['Chronic disease', 'Same-day urgent care'], nextSlot: 'Today, 2:15 PM', verified: true, about: 'Family medicine with a focus on chronic disease management and same-day urgent care.' },
  { id: 'iyer', initials: 'LI', tone: 'green', name: 'Dr. Lakshmi Iyer', spec: 'Pediatrician', specKey: 'Pediatrics', gender: 'F', exp: '11 yr', expYr: 11, rating: '4.9', reviews: '689', distance: '5.5 km', distKm: 5.5, price: '₹500', feeVideo: 500, feeClinic: 650, online: false, hospital: "Sunny Children's", city: 'Bengaluru', langs: 'EN · HI · TA', qual: 'MBBS, MD (Pediatrics)', degrees: ['MBBS', 'MD'], college: 'State MC, Vellore', gradYear: 2012, reg: 'KMC 00003', regCouncil: 'Karnataka Medical Council', regVerifiedOn: '02 Jun 2026', hprId: '00-0000-0000-0003', subspec: ['Neonatology', 'Adolescent care'], nextSlot: 'Tomorrow, 10:00 AM', verified: true, about: 'Pediatric care from newborn through adolescence, with a gentle, parent-friendly approach.' },
  { id: 'desai', initials: 'RD', tone: 'red', name: 'Dr. Rina Desai', spec: 'Internal Medicine', specKey: 'Endocrinology', gender: 'F', exp: '9 yr', expYr: 9, rating: '4.7', reviews: '320', distance: '2.7 km', distKm: 2.7, price: '₹450', feeVideo: 450, feeClinic: 600, online: true, hospital: 'Hilltop Hospital', city: 'Bengaluru', langs: 'EN · GU · HI', qual: 'MBBS, MD (Internal Medicine)', degrees: ['MBBS', 'MD'], college: 'State MC, Mumbai', gradYear: 2014, reg: 'MMC 00004', regCouncil: 'Maharashtra Medical Council', regVerifiedOn: '11 May 2026', subspec: ['Diabetes', 'Thyroid disorders'], nextSlot: 'Today, 6:00 PM', verified: true, about: 'Internist specialising in metabolic conditions including diabetes and thyroid disorders.' },
  { id: 'okafor', initials: 'NO', tone: 'amber', name: 'Dr. Nadia Okafor', spec: 'Dermatologist', specKey: 'Dermatology', gender: 'F', exp: '12 yr', expYr: 12, rating: '4.8', reviews: '540', distance: '6.4 km', distKm: 6.4, price: '₹700', feeVideo: 700, feeClinic: 900, online: false, hospital: 'Jasmine Skin Clinic', city: 'Bengaluru', langs: 'EN · HI', qual: 'MBBS, MD (Dermatology)', degrees: ['MBBS', 'MD'], college: 'State MC, Puducherry', gradYear: 2011, reg: 'KMC 00005', regCouncil: 'Karnataka Medical Council', regVerifiedOn: '27 May 2026', subspec: ['Cosmetology', 'Teledermatology'], nextSlot: 'Tomorrow, 5:30 PM', verified: true, about: 'Medical and cosmetic dermatology, teledermatology for rashes, acne and skin checks.' },
];

// Ordered by patient demand / consult volume (most-booked first)
const SPECIALTIES = [
  { label: 'General medicine', img: 'assets/obj/doctor.webp' },
  { label: 'Dentistry',        img: 'assets/obj/jaw.webp' },
  { label: 'Dermatology',      img: 'assets/obj/cream.webp' },
  { label: 'Pediatrics',       img: 'assets/obj/people.webp' },
  { label: 'Cardiology',       img: 'assets/obj/heart.webp' },
  { label: 'Orthopedics',      img: 'assets/obj/bone.webp' },
  { label: 'ENT',              img: 'assets/obj/ear.webp' },
  { label: 'Ophthalmology',    img: 'assets/obj/eye.webp' },
  { label: 'Psychiatry',       img: 'assets/obj/smile.webp' },
  { label: 'Gastroenterology', img: 'assets/obj/stomach.webp' },
  { label: 'Pulmonology',      img: 'assets/obj/lungs.webp' },
  { label: 'Neurology',        img: 'assets/obj/brain.webp' },
  { label: 'Endocrinology',    img: 'assets/obj/dopamine.webp' },
  { label: 'Nutrition',        img: 'assets/obj/calorie.webp' },
  { label: 'Physiotherapy',    img: 'assets/obj/muscle.webp' },
  { label: 'General surgery',  img: 'assets/obj/surgeon.webp' },
  { label: 'Nephrology',       img: 'assets/obj/kidney.webp' },
  { label: 'Allergy',          img: 'assets/obj/allergy.webp' },
  { label: 'Rheumatology',     img: 'assets/obj/joint.webp' },
  { label: 'Hepatology',       img: 'assets/obj/liver.webp' },
  { label: 'Oncology',         img: 'assets/obj/cell.webp' },
  { label: 'Hematology',       img: 'assets/obj/blood.webp' },
  { label: 'Immunology',       img: 'assets/obj/lymph.webp' },
  { label: 'Radiology',        img: 'assets/obj/scan.webp' },
  { label: 'Pathology',        img: 'assets/obj/report.webp' },
  { label: 'Anaesthesiology',  img: 'assets/obj/injection.webp' },
  { label: 'Vascular',         img: 'assets/obj/artery.webp' },
  { label: 'Neurosurgery',     img: 'assets/obj/neuron.webp' },
  { label: 'Speech therapy',   img: 'assets/obj/larynx.webp' },
  { label: 'Geriatrics',       img: 'assets/obj/mannequin.webp' },
  { label: 'Emergency',        img: 'assets/obj/ambulance.webp' },
  { label: 'Pharmacy',         img: 'assets/obj/pillbottle.webp' },
];

const APPTS = [
  { id: 1, doc: 'Dr. Amita Rao', spec: 'Cardiology follow-up', when: 'Tue, 16 Jun', time: '3:00 PM', mode: 'Video', tone: 'blue', initials: 'AR', status: 'upcoming' },
  { id: 2, doc: 'Dr. Marcus Rivera', spec: 'Annual physical', when: 'Mon, 22 Jun', time: '10:30 AM', mode: 'In person', tone: 'purple', initials: 'MR', status: 'upcoming' },
  { id: 3, doc: 'Dr. Rina Desai', spec: 'Diabetes review', when: '18 Apr', time: '9:15 AM', mode: 'Video', tone: 'red', initials: 'RD', status: 'past' },
];

// Dosage forms — the pharmaceutical taxonomy, grouped by physical state.
// Each form maps to a 3D object. MED_TYPES is the flat lookup.
const DOSAGE_FORMS = [
  { group: 'Oral', sub: 'Swallowed by mouth', items: [
    { id: 'tablet',      label: 'Tablet',      img: 'assets/obj/tablet.webp' },
    { id: 'capsule',     label: 'Capsule',     img: 'assets/obj/capsule.webp' },
    { id: 'syrup',       label: 'Syrup',       img: 'assets/obj/syrup.webp' },
    { id: 'suspension',  label: 'Suspension',  img: 'assets/obj/pillbottle.webp' },
    { id: 'lozenge',     label: 'Lozenge',     img: 'assets/obj/lozenge.webp' },
  ] },
  { group: 'Mucosal', sub: 'Absorbed through membranes', items: [
    { id: 'sublingual',  label: 'Sublingual',  img: 'assets/obj/tongue.webp' },
    { id: 'nasal',       label: 'Nasal spray', img: 'assets/obj/nose.webp' },
    { id: 'drops',       label: 'Eye drops',   img: 'assets/obj/eyedrop.webp' },
    { id: 'eardrops',    label: 'Ear drops',   img: 'assets/obj/ear.webp' },
    { id: 'suppository', label: 'Suppository', img: 'assets/obj/suppository.webp' },
  ] },
  { group: 'Topical & transdermal', sub: 'Applied to the skin', items: [
    { id: 'cream',       label: 'Cream',       img: 'assets/obj/cream.webp' },
    { id: 'ointment',    label: 'Ointment',    img: 'assets/obj/ointment.webp' },
    { id: 'gel',         label: 'Gel',         img: 'assets/obj/gel.webp' },
    { id: 'patch',       label: 'Patch',       img: 'assets/obj/patch.webp' },
  ] },
  { group: 'Respiratory & inhaled', sub: 'Breathed into the lungs', items: [
    { id: 'inhaler',     label: 'Inhaler',     img: 'assets/obj/inhaler.webp' },
    { id: 'nebulizer',   label: 'Nebulizer',   img: 'assets/obj/nebulizer.webp' },
  ] },
  { group: 'Injectable & infusion', sub: 'Delivered by needle or drip', items: [
    { id: 'injection',   label: 'Injection',   img: 'assets/obj/injection.webp' },
    { id: 'iv',          label: 'IV drip',     img: 'assets/obj/iv.webp' },
  ] },
];
const MED_TYPES = DOSAGE_FORMS.flatMap(g => g.items);
const medTypeImg = (id) => (MED_TYPES.find(t => t.id === id) || MED_TYPES[0]).img;

// Unit of supply per dosage form — what "quantity in hand" is counted in.
const SUPPLY_UNIT = {
  tablet: 'tablets', capsule: 'capsules', syrup: 'mL', suspension: 'mL', sachet: 'sachets',
  drops: 'drops', inhaler: 'doses', injection: 'units', gel: 'g', ointment: 'g', cream: 'g',
  patch: 'patches', lozenge: 'lozenges', suppository: 'supp.', iv: 'doses',
};
const supplyUnit = (type) => SUPPLY_UNIT[type] || 'doses';

// One medication per delivery type (see MED_TYPES) so every category is shown.
const RX = [
  { id: 1,  name: 'Metformin',    dose: '500 mg',       type: 'tablet',      freq: 'Twice daily',     tone: 'purple', icon: 'capsule', by: 'Dr. Rina Desai',   left: 18, qty: 60, refillAt: 14, refills: 2, adherence: 94, active: true },
  { id: 2,  name: 'Omeprazole',   dose: '20 mg',        type: 'capsule',     freq: 'Once daily',      tone: 'amber',  icon: 'capsule', by: 'Dr. Amita Rao',    left: 12, qty: 30, refillAt: 7, refills: 1, adherence: 91, active: true },
  { id: 3,  name: 'Cetirizine',   dose: '5 mg/5 mL',    type: 'syrup',      freq: 'Once at night',   tone: 'blue',   icon: 'capsule', by: 'Dr. Amita Rao',    left: 9,  qty: 60, refillAt: 12, refills: 2, adherence: 86, active: true },
  { id: 4,  name: 'Latanoprost',  dose: '0.005%',       type: 'drops',       freq: 'Once at night',   tone: 'teal',   icon: 'capsule', by: 'Dr. Priya Nair',   left: 7,  qty: 30, refillAt: 6, refills: 2, adherence: 88, active: true },
  { id: 5,  name: 'Albuterol',    dose: '90 mcg',       type: 'inhaler',     freq: 'As needed',       tone: 'blue',   icon: 'lungs', by: 'Dr. Marcus Rivera', left: 1, qty: 200, refillAt: 20, refills: 0, adherence: 100, active: true },
  { id: 6,  name: 'Insulin glargine', dose: '20 units', type: 'injection',   freq: 'Once at night',   tone: 'red',    icon: 'capsule', by: 'Dr. Rina Desai',   left: 14, qty: 30, refillAt: 7, refills: 3, adherence: 96, active: true },
  { id: 7,  name: 'Diclofenac',   dose: '1% gel',       type: 'gel',         freq: 'As needed',       tone: 'green',  icon: 'capsule', by: 'Dr. Sara Okafor',  left: 22, qty: 60, refillAt: 12, refills: 1, adherence: 80, active: true },
  { id: 8,  name: 'Lidocaine',    dose: '5% patch',     type: 'patch',       freq: 'Daily · 12h on',  tone: 'amber',  icon: 'capsule', by: 'Dr. James Park',   left: 7,  qty: 30, refillAt: 6, refills: 2, adherence: 90, active: true },
  { id: 9,  name: 'Vitamin D3',   dose: '2000 IU',      type: 'capsule',  freq: 'Once daily',      tone: 'green',  icon: 'capsule', by: 'Dr. Rina Desai',   left: 40, qty: 60, refillAt: 14, refills: 5, adherence: 78, active: true },
  { id: 10, name: 'Amoxicillin',  dose: '250 mg/5 mL',  type: 'suspension',      freq: 'Completed',       tone: 'gray',   icon: 'capsule', by: 'Dr. Marcus Rivera', left: 0, refills: 0, adherence: 100, active: false },
  { id: 11, name: 'Iron sucrose', dose: '100 mg',       type: 'iv',          freq: 'Completed',       tone: 'gray',   icon: 'capsule', by: 'Dr. Leah Cohen',   left: 0,  refills: 0, adherence: 100, active: false },
  { id: 12, name: 'Mupirocin',    dose: '2% ointment',  type: 'ointment',    freq: 'Completed',       tone: 'gray',   icon: 'capsule', by: 'Dr. Sara Okafor',  left: 0,  refills: 0, adherence: 100, active: false },
  { id: 13, name: 'Glycerin',     dose: 'suppository',  type: 'suppository', freq: 'Completed',       tone: 'gray',   icon: 'capsule', by: 'Dr. Amita Rao',    left: 0,  refills: 0, adherence: 100, active: false },
  { id: 14, name: 'Benzocaine',   dose: 'lozenge',      type: 'lozenge',     freq: 'Completed',       tone: 'gray',   icon: 'capsule', by: 'Dr. Marcus Rivera', left: 0, refills: 0, adherence: 100, active: false },
];

const REC_CATS = [
  // 1 · The Basics
  { id: 'demographics', icon: 'person-vcard',     img: 'assets/obj/user.webp',        tone: 'blue',   title: 'Demographics', sub: 'Name, birth date, phone, address', n: 1 },
  { id: 'contacts',     icon: 'people',           img: 'assets/obj/people.webp',      tone: 'red',    title: 'Emergency Contacts', sub: 'Family to call in a crisis', n: 3 },
  { id: 'insurance',    icon: 'credit-card-2-front', img: 'assets/obj/insurance.webp',   tone: 'amber', title: 'Insurance & Billing', sub: 'Claims, coverage & co-pay', n: 3 },

  // 2 · Everyday Medical History
  { id: 'notes',        icon: 'journal-text',          img: 'assets/obj/report.webp',      tone: 'purple', title: "Doctor's Notes", sub: 'Checkup summaries & lifestyle', n: 23 },
  { id: 'vitals',       icon: 'activity',              img: 'assets/obj/heartmonitor.webp', tone: 'red',    title: 'Vitals Log', sub: 'BP, heart rate, temp, weight', n: 64 },
  { id: 'vax',          icon: 'eyedropper',            img: 'assets/obj/injection.webp',   tone: 'teal',   title: 'Vaccination Records', sub: 'Tetanus, flu, childhood shots', n: 9 },
  { id: 'family',       icon: 'diagram-3',        img: 'assets/obj/people.webp',      tone: 'green',  title: 'Family History', sub: 'Hereditary illnesses', n: 5 },

  // 3 · Medications & Allergies
  { id: 'rx',           icon: 'capsule',               img: 'assets/obj/capsule.webp',     tone: 'purple', title: 'Prescription History', sub: 'Current & past · dosages', n: 12 },
  { id: 'allergies',    icon: 'exclamation-triangle', img: 'assets/obj/allergy.webp',    tone: 'red', title: 'Allergy Lists', sub: 'Drug, food & environmental', n: 3 },

  // 4 · Test Results
  { id: 'labs',         icon: 'clipboard2-pulse',  img: 'assets/obj/blood.webp',       tone: 'blue',   title: 'Lab Reports', sub: 'Blood, urine, cholesterol', n: 38 },
  { id: 'imaging',      icon: 'camera',           img: 'assets/obj/scan.webp',        tone: 'green',  title: 'Imaging Reports', sub: 'X-ray, MRI, CT, ultrasound', n: 6 },
  { id: 'biopsy',       icon: 'virus',                 img: 'assets/obj/cell.webp',        tone: 'purple', title: 'Biopsy Results', sub: 'Tissue-sample screening', n: 3 },

  // 5 · Hospital & Surgery
  { id: 'intake',       icon: 'clipboard2-pulse', img: 'assets/obj/hospital.webp',    tone: 'blue',   title: 'Intake Forms', sub: 'Why you were admitted', n: 4 },
  { id: 'surgical',     icon: 'scissors',              img: 'assets/obj/surgeon.webp',     tone: 'red',    title: 'Surgical Logs', sub: 'Surgeon operation notes', n: 2 },
  { id: 'discharge',    icon: 'file-earmark-medical', img: 'assets/obj/pdf.webp',     tone: 'green', title: 'Discharge Summaries', sub: 'Recovery & follow-up steps', n: 5 },

  // 6 · Specialized Care
  { id: 'mental',       icon: 'chat-heart',       img: 'assets/obj/brain.webp',       tone: 'purple', title: 'Mental Health Notes', sub: 'Therapy & evaluations', n: 11 },
  { id: 'therapy',      icon: 'person-arms-up',        img: 'assets/obj/muscle.webp',      tone: 'amber',  title: 'Therapy Logs', sub: 'Physical, occupational, speech', n: 9 },
  { id: 'dental',       icon: 'eyeglasses',            img: 'assets/obj/jaw.webp',         tone: 'blue',   title: 'Dental & Vision', sub: 'Cleanings & eye exams', n: 14 },

  // 7 · Legal & Personal
  { id: 'consent',      icon: 'pen',              img: 'assets/obj/records.webp',     tone: 'purple', title: 'Consent Forms', sub: 'Signed treatment agreements', n: 6 },
  { id: 'directives',   icon: 'file-earmark-lock2', img: 'assets/obj/idcard.webp',    tone: 'teal', title: 'Advance Directives', sub: 'Living will & medical wishes', n: 2 },
  { id: 'selftrack',    icon: 'smartwatch',            img: 'assets/obj/calorie.webp',     tone: 'red',    title: 'Personal Tracking', sub: 'Smartwatch, glucose, journals', n: 64 },
];

// Vault categories, regrouped to mirror ABDM's official Health-Information (HI)
// types. Clinical records live in ABHA (fetched over ABDM with consent); only the
// last, app-only group is data ABHA does not hold. Category ids are unchanged so
// the existing category-detail screens keep working.
const REC_GROUPS = [
  { id: 'dx',   group: 'Diagnostic reports',    short: 'Tests', icon: 'droplet',    sub: 'Labs, imaging & pathology',        img: 'assets/obj/blood.webp',        hiType: 'DiagnosticReport',   abha: true, ids: ['labs', 'imaging', 'biopsy'] },
  { id: 'meds', group: 'Prescriptions',         short: 'Medicines', icon: 'pill',  sub: 'Medicines prescribed to you',      img: 'assets/obj/capsule.webp',      hiType: 'Prescription',       abha: true, ids: ['rx'] },
  { id: 'op',   group: 'OP consultations',      short: 'Visits', icon: 'journal-medical',  sub: 'Visit notes from your doctors',    img: 'assets/obj/report.webp',       hiType: 'OPConsultation',     abha: true, ids: ['notes'] },
  { id: 'hosp', group: 'Discharge & hospital',  short: 'Stays', icon: 'hospital', sub: 'Admissions, surgery & discharge',  img: 'assets/obj/hospital.webp',     hiType: 'DischargeSummary',   abha: true, ids: ['discharge', 'intake', 'surgical'] },
  { id: 'imm',  group: 'Immunizations',         short: 'Vaccines', icon: 'shield-plus',  sub: 'Vaccines & CoWIN certificates',    img: 'assets/obj/injection.webp',    hiType: 'ImmunizationRecord', abha: true, ids: ['vax'] },
  { id: 'well', group: 'Wellness records',      short: 'Wellness', icon: 'heart-pulse',       sub: 'Vitals & body measurements',       img: 'assets/obj/heartmonitor.webp', hiType: 'WellnessRecord',     abha: true, ids: ['vitals'] },
  { id: 'docs', group: 'Health documents',      short: 'Papers', icon: 'file-earmark',      sub: 'Other clinical records & notes',   img: 'assets/obj/records.webp',      hiType: 'HealthDocument',     abha: true, ids: ['mental', 'therapy', 'dental', 'allergies', 'family'] },
  { id: 'app',  group: 'Kept in EaseMyDisease', short: 'Kept in this app', icon: 'phone',    sub: 'Data ABHA doesn’t store — held in-app', img: 'assets/obj/file-cabinet.webp', app: true, ids: ['insurance', 'contacts', 'directives', 'consent', 'selftrack'] },
];

const LABS = [
  { id: 'lipid', title: 'Lipid Panel', lab: 'Bluebird Labs', date: 'Wed 10 Jun', status: 'Normal', tone: 'green',
    values: [
      { name: 'LDL Cholesterol', ref: 'Optimal: < 100 mg/dL', val: '92', unit: 'mg/dL', scale: [0, 200, 0, 100], flag: 'Normal', tone: 'green', icon: 'heart' },
      { name: 'HDL Cholesterol', ref: 'Optimal: > 60 mg/dL', val: '64', unit: 'mg/dL', scale: [0, 100, 60, 100], flag: 'Normal', tone: 'green', icon: 'heart' },
      { name: 'Triglycerides', ref: 'Optimal: < 150 mg/dL', val: '172', unit: 'mg/dL', scale: [0, 300, 0, 150], flag: 'Borderline', tone: 'amber', icon: 'droplet' },
      { name: 'Total / HDL ratio', ref: 'Optimal: < 5.0', val: '3.4', unit: '', scale: [0, 8, 0, 5], flag: 'Normal', tone: 'blue', icon: 'speedometer2' },
    ] },
];

// Panel-level status is DERIVED from the lab-provided row flags — never a
// separate hard-coded label, and never "Normal" by default. Anything that is
// not an explicit in-range flag counts as reportable (borderline, high, low,
// pending, blank), so an unreviewed or missing row can't read as normal.
const LAB_IN_RANGE = ['normal', 'optimal', 'in range', 'within range', 'negative', 'benign'];
const LAB_SEVERITY = { critical: 5, high: 4, low: 4, elevated: 4, abnormal: 4, positive: 4, borderline: 3, pending: 2, awaiting: 2, unreviewed: 2 };
function labSummary(lab) {
  const rows = (lab && lab.values) || [];
  const norm = (f) => String(f || '').trim().toLowerCase();
  if (!rows.length) return { long: 'No results reported', short: 'Not reported', state: 'unavailable', tone: 'gray', icon: 'question-circle', flagged: [], top: null, a11y: 'No results reported for this panel' };
  const flagged = rows.filter(v => !LAB_IN_RANGE.includes(norm(v.flag)));
  if (!flagged.length) return { long: 'All results in range', short: 'In range', state: 'normal', tone: 'green', icon: 'check-circle', flagged: [], top: null, a11y: `All ${rows.length} results in range` };
  const rank = (v) => LAB_SEVERITY[norm(v.flag)] || 3;
  const top = flagged.slice().sort((a, b) => rank(b) - rank(a))[0];
  const label = (top.flag || 'unreviewed').toLowerCase();
  const n = flagged.length;
  return {
    long: `${n} ${label} result${n > 1 ? 's' : ''}`,
    short: `${n} ${label}`,
    state: rank(top) >= 4 ? 'abnormal' : rank(top) === 2 ? 'pending' : 'borderline',
    tone: top.tone === 'green' || top.tone === 'blue' ? 'amber' : top.tone || 'amber',
    icon: rank(top) >= 4 ? 'exclamation-triangle' : rank(top) === 2 ? 'hourglass-split' : 'exclamation-circle',
    flagged, top,
    a11y: `${n} ${label} result${n > 1 ? 's' : ''} of ${rows.length}. Highest: ${top.name}, ${top.val}${top.unit ? ' ' + top.unit : ''}, ${top.flag || 'unreviewed'}`,
  };
}
const labRowLine = (v) => `${v.name} · ${v.val}${v.unit ? ' ' + v.unit : ''} · ${v.flag || 'Unreviewed'}`;

// Plain status word → chip state. Only explicit clinical result words map;
// workflow labels (Signed, On file, Reviewed…) return null and keep plain styling.
const CLINICAL_STATES = {
  normal: 'normal', optimal: 'normal', 'in range': 'normal', 'within range': 'normal', negative: 'normal', benign: 'normal', clear: 'normal',
  borderline: 'borderline', watch: 'borderline', 'slightly high': 'borderline', 'slightly low': 'borderline',
  'on track': 'normal',
  resolved: 'resolved',
  low: 'abnormal', high: 'abnormal', elevated: 'abnormal', critical: 'abnormal', abnormal: 'abnormal', positive: 'abnormal',
  pending: 'pending', awaiting: 'pending', unreviewed: 'pending', processing: 'pending',
  unavailable: 'unavailable', 'not reported': 'unavailable', 'no result': 'unavailable',
};
const clinicalState = (label) => CLINICAL_STATES[String(label || '').trim().toLowerCase()] || null;

// Anatomy explorer — organ map with function/fitness scores + linked records.
const ORGANS = {
  brain:   { label: 'Brain', icon: 'cpu', obj: 'assets/obj/brain.webp', score: 88, tone: 'var(--action)', status: 'Sharp', note: 'Cognitive markers strong. Sleep average 6.8h — aim for 7.5h.',
             metrics: [{ k: 'Sleep quality', v: '82%' }, { k: 'Stress load', v: 'Low' }, { k: 'Focus index', v: 'High' }], records: ['Sleep study · Mar 2026', 'Cognitive screen · 2025'] },
  heart:   { label: 'Heart', icon: 'heart-pulse', obj: 'assets/obj/heart.webp', score: 76, tone: 'var(--accent)', status: 'Watch', note: 'Resting HR 68 bpm, healthy. LDL optimal; triglycerides slightly elevated.',
             metrics: [{ k: 'Resting HR', v: '68 bpm' }, { k: 'Blood pressure', v: '124/79' }, { k: 'VO\u2082 max', v: '38' }], records: ['Lipid Panel · Jun 2026', 'ECG · Jan 2026'] },
  lungs:   { label: 'Lungs', icon: 'lungs', obj: 'assets/obj/lungs.webp', score: 71, tone: 'var(--action)', status: 'Watch', note: 'Mild asthma, well-controlled with albuterol. Spirometry within range.',
             metrics: [{ k: 'SpO\u2082', v: '98%' }, { k: 'Peak flow', v: '540 L/min' }, { k: 'Asthma', v: 'Controlled' }], records: ['Spirometry · Feb 2026', 'Asthma action plan'] },
  liver:   { label: 'Liver', icon: 'database', obj: 'assets/obj/liver.webp', score: 84, tone: 'var(--emd-warning)', status: 'Healthy', note: 'Liver enzymes normal. Continue limiting alcohol and processed sugar.',
             metrics: [{ k: 'ALT', v: '24 U/L' }, { k: 'AST', v: '21 U/L' }, { k: 'Fibrosis', v: 'None' }], records: ['Liver panel · Apr 2026'] },
  stomach: { label: 'Digestive', icon: 'egg-fried', obj: 'assets/obj/gut.webp', score: 79, tone: 'var(--emd-success)', status: 'Healthy', note: 'Glucose mostly in range. A1c due in 9 days — keep logging meals.',
             metrics: [{ k: 'Fasting glucose', v: '112 mg/dL' }, { k: 'A1c (last)', v: '6.4%' }, { k: 'BMI', v: '24.7' }], records: ['A1c · Feb 2026', 'Nutrition plan'] },
  kidneys: { label: 'Kidneys', icon: 'droplet-half', obj: 'assets/obj/kidney.webp', score: 90, tone: 'var(--emd-success)', status: 'Excellent', note: 'Kidney function excellent. eGFR and creatinine well within range.',
             metrics: [{ k: 'eGFR', v: '98' }, { k: 'Creatinine', v: '0.9 mg/dL' }, { k: 'Hydration', v: 'Good' }], records: ['Renal panel · Apr 2026'] },
  vision:  { label: 'Vision', icon: 'eye', obj: 'assets/obj/eye.webp', score: 86, tone: 'var(--action)', status: 'Healthy', note: 'Acuity 20/20 corrected. Eye pressure normal — next screen due in 8 months.',
             metrics: [{ k: 'Acuity', v: '20/20' }, { k: 'IOP', v: '15 mmHg' }, { k: 'Screen time', v: '6.2 h/d' }], records: ['Eye exam · Nov 2025'] },
  nervous: { label: 'Nervous', icon: 'diagram-3', obj: 'assets/obj/neuron.webp', score: 82, tone: 'var(--action)', status: 'Healthy', note: 'Reflexes and nerve conduction normal. Keep stress and sleep in check.',
             metrics: [{ k: 'Reaction', v: '241 ms' }, { k: 'Balance', v: 'Good' }, { k: 'Nerve cond.', v: 'Normal' }], records: ['Neuro screen · 2025'] },
  blood:   { label: 'Circulation', icon: 'droplet', obj: 'assets/obj/blood.webp', score: 74, tone: 'var(--accent)', status: 'Watch', note: 'Hemoglobin healthy; iron on the low side. Add leafy greens and recheck in 3 months.',
             metrics: [{ k: 'Hemoglobin', v: '13.8 g/dL' }, { k: 'Ferritin', v: '34 ng/mL' }, { k: 'WBC', v: '6.1 K' }], records: ['CBC · May 2026'] },
  skeleton:{ label: 'Skeleton', icon: 'person-arms-up', obj: 'assets/obj/skeleton.webp', score: 88, tone: 'var(--emd-warning)', status: 'Strong', note: 'Bone density above average. Vitamin D adequate — keep weight-bearing exercise up.',
             metrics: [{ k: 'Bone density', v: '+0.6 SD' }, { k: 'Vitamin D', v: '42 ng/mL' }, { k: 'Calcium', v: '9.6 mg/dL' }], records: ['DEXA scan · 2025'] },
  lymph:   { label: 'Immune', icon: 'shield-fill-plus', obj: 'assets/obj/lymph.webp', score: 91, tone: 'var(--emd-success)', status: 'Excellent', note: 'Immune markers strong. Vaccinations up to date — flu shot logged Oct 2025.',
             metrics: [{ k: 'Lymphocytes', v: '32%' }, { k: 'CRP', v: '0.8 mg/L' }, { k: 'Vaccines', v: 'Current' }], records: ['Immunoassay · 2026'] },
  hearing: { label: 'Hearing', icon: 'ear', obj: 'assets/obj/ear.webp', score: 80, tone: 'var(--action)', status: 'Healthy', note: 'Hearing within normal range. Mild high-frequency dip — limit loud exposure.',
             metrics: [{ k: 'Threshold', v: '15 dB' }, { k: 'High freq.', v: 'Mild dip' }, { k: 'Tinnitus', v: 'None' }], records: ['Audiogram · Sep 2025'] },
  stomach2:{ label: 'Stomach', icon: 'cup-straw', obj: 'assets/obj/stomach.webp', score: 83, tone: 'var(--emd-success)', status: 'Healthy', note: 'No reflux flagged. Acid balance normal — keep meals regular and hydrate well.',
             metrics: [{ k: 'Reflux', v: 'None' }, { k: 'Appetite', v: 'Normal' }, { k: 'H. pylori', v: 'Negative' }], records: ['Endoscopy · 2024'] },
  gallbladder:{ label: 'Gallbladder', icon: 'droplet', obj: 'assets/obj/gallbladder.webp', score: 87, tone: 'var(--emd-warning)', status: 'Healthy', note: 'No stones detected on last ultrasound. Bile flow normal.',
             metrics: [{ k: 'Stones', v: 'None' }, { k: 'Wall', v: 'Normal' }, { k: 'Bilirubin', v: '0.7 mg/dL' }], records: ['Abdominal US · 2025'] },
  endocrine:{ label: 'Hormones', icon: 'lightning-charge', obj: 'assets/obj/dopamine.webp', score: 78, tone: 'var(--action)', status: 'Watch', note: 'Thyroid and cortisol normal. Vitamin D low — supplement and recheck in spring.',
             metrics: [{ k: 'TSH', v: '2.1 mIU/L' }, { k: 'Cortisol', v: 'Normal' }, { k: 'Vit D', v: 'Low' }], records: ['Thyroid panel · 2026'] },
  smell:   { label: 'Smell', icon: 'wind', obj: 'assets/obj/nose.webp', score: 92, tone: 'var(--action)', status: 'Excellent', note: 'Olfactory function intact. No sinus issues reported this year.',
             metrics: [{ k: 'Smell test', v: '38/40' }, { k: 'Sinuses', v: 'Clear' }, { k: 'Allergies', v: 'Seasonal' }], records: ['ENT visit · 2025'] },
  taste:   { label: 'Taste', icon: 'emoji-smile', obj: 'assets/obj/tongue.webp', score: 89, tone: 'var(--accent)', status: 'Healthy', note: 'Taste perception normal across all five basic tastes. Oral health good.',
             metrics: [{ k: 'Taste test', v: 'Normal' }, { k: 'Oral pH', v: '6.8' }, { k: 'Dryness', v: 'None' }], records: ['Dental · Mar 2026'] },
  cellular:{ label: 'Metabolism', icon: 'hexagon', obj: 'assets/obj/cell.webp', score: 81, tone: 'var(--action)', status: 'Healthy', note: 'Metabolic panel balanced. Cholesterol trending down with diet changes.',
             metrics: [{ k: 'Metabolic age', v: '29' }, { k: 'Glucose', v: '94 mg/dL' }, { k: 'Cholesterol', v: '178' }], records: ['Metabolic panel · 2026'] },
  muscle:  { label: 'Muscles', icon: 'activity', obj: 'assets/obj/muscle.webp', score: 85, tone: 'var(--accent)', status: 'Strong', note: 'Lean mass healthy and grip strength above average. Keep protein intake steady.',
             metrics: [{ k: 'Lean mass', v: '58 kg' }, { k: 'Grip', v: '46 kg' }, { k: 'Body fat', v: '18%' }], records: ['Body composition · 2026'] },
  arteries:{ label: 'Arteries', icon: 'reception-4', obj: 'assets/obj/artery.webp', score: 77, tone: 'var(--accent)', status: 'Watch', note: 'Arterial stiffness slightly elevated. Blood pressure well-managed — keep sodium low.',
             metrics: [{ k: 'Pulse wave', v: '7.4 m/s' }, { k: 'BP', v: '124/79' }, { k: 'Plaque', v: 'Minimal' }], records: ['Vascular scan · 2025'] },
  joints:  { label: 'Joints', icon: 'bezier2', obj: 'assets/obj/joint.webp', score: 79, tone: 'var(--emd-warning)', status: 'Healthy', note: 'No inflammation flagged. Mild knee wear — low-impact cardio recommended.',
             metrics: [{ k: 'Mobility', v: 'Good' }, { k: 'Inflammation', v: 'Low' }, { k: 'Cartilage', v: 'Normal' }], records: ['Ortho review · 2025'] },
  voice:   { label: 'Larynx', icon: 'mic', obj: 'assets/obj/larynx.webp', score: 90, tone: 'var(--action)', status: 'Healthy', note: 'Vocal cords healthy, no nodules. Airway clear on last laryngoscopy.',
             metrics: [{ k: 'Vocal range', v: 'Normal' }, { k: 'Airway', v: 'Clear' }, { k: 'Reflux', v: 'None' }], records: ['Laryngoscopy · 2024'] },
  oral:    { label: 'Jaw & Oral', icon: 'emoji-smile', obj: 'assets/obj/jaw.webp', score: 84, tone: 'var(--emd-success)', status: 'Healthy', note: 'No TMJ issues. Last dental cleaning clear — keep up flossing and checkups.',
             metrics: [{ k: 'TMJ', v: 'Normal' }, { k: 'Cavities', v: '0' }, { k: 'Gum health', v: 'Good' }], records: ['Dental · Mar 2026'] },
};

const NOTIFS = [
  { id: 1, icon: 'clipboard2-pulse', tone: 'blue', title: 'Lipid panel results are in', sub: 'Bluebird Labs shared a new lab result', when: '12 min ago', unread: true, go: ['labDetail', { id: 'lipid' }] },
  { id: 2, icon: 'capsule', tone: 'red', title: 'Albuterol refill running low', sub: '1 day of doses left — refill now', when: '2 h ago', unread: true, go: ['refillCart', { add: 5 }] },
  { id: 3, icon: 'calendar-check', tone: 'purple', title: 'Appointment confirmed', sub: 'Dr. Amita Rao · Tue 16 Jun, 3:00 PM', when: 'Mon', unread: false, go: ['appointments', {}] },
  { id: 4, icon: 'share', tone: 'green', title: 'Dr. Rao viewed your records', sub: 'Cardiology · ABHA consent expires in 7 days', when: '2 days ago', unread: false, go: ['abhaConsent', {}] },
  { id: 5, icon: 'shield-fill-check', tone: 'amber', title: 'Vault backed up', sub: '286 records encrypted and synced', when: '20 May', unread: false },
];

// ── ABHA (Ayushman Bharat Health Account) ──────────────────────────────────
// The ABDM digital-health-identity layer. Seed data for the ABHA screens:
// identity, linked facilities (HIPs), care-context records, and consent
// artefacts (pending requests, active grants, history). ABDM stores no
// records itself — they stay with providers and move over consent.
const HI_TYPES = {
  OPConsultation:     { label: 'OP consultation',   hi: 'ओपीडी परामर्श',   icon: 'chat-square-text', tone: 'purple' },
  DiagnosticReport:   { label: 'Diagnostic report', hi: 'जाँच रिपोर्ट',     icon: 'clipboard2-pulse', tone: 'blue' },
  Prescription:       { label: 'Prescription',      hi: 'पर्ची / दवाइयाँ',  icon: 'capsule',              tone: 'amber' },
  DischargeSummary:   { label: 'Discharge summary', hi: 'डिस्चार्ज सारांश', icon: 'file-earmark-medical', tone: 'green' },
  ImmunizationRecord: { label: 'Immunization',      hi: 'टीकाकरण',         icon: 'shield-fill-plus',     tone: 'teal' },
  Invoice:            { label: 'Invoice',           hi: 'बिल',             icon: 'receipt',              tone: 'gray' },
  WellnessRecord:     { label: 'Wellness record',   hi: 'वेलनेस रिकॉर्ड',   icon: 'heart-pulse',     tone: 'red' },
  HealthDocument:     { label: 'Health document',   hi: 'हेल्थ दस्तावेज़',   icon: 'file-earmark-text', tone: 'blue' },
};

const ABHA = {
  identity: {
    number: '91-4271-8850-3369',
    address: 'aarav.patel@abdm',
    name: 'Aarav Patel',
    gender: 'Male',
    dob: '14-03-1991',
    mobile: '+91 98765 43210',
    kyc: 'Aadhaar verified',       // full KYC
    createdVia: 'Aadhaar OTP',
    createdOn: '12 Jun 2025',
    state: 'Karnataka',
    tone: 'purple', initials: 'AP',
  },
  // Facilities (Health Information Providers) you have linked
  facilities: [
    { id: 'lakeside', name: 'Lakeside Hospital',        type: 'Hospital',           city: 'Bengaluru', records: 14, sync: '2 days ago', tone: 'blue',   icon: 'hospital' },
    { id: 'bluebird', name: 'Bluebird Labs',        type: 'Diagnostic lab',     city: 'Bengaluru', records: 9,  sync: 'today',      tone: 'green',  icon: 'clipboard2-pulse' },
    { id: 'maple',  name: 'Maple Clinic, Koramangala', type: 'Clinic',          city: 'Bengaluru', records: 6,  sync: '1 week ago',  tone: 'purple', icon: 'heart-pulse' },
    { id: 'orchid',   name: 'Orchid Hospital',      type: 'Hospital',           city: 'Bengaluru', records: 4,  sync: '3 weeks ago', tone: 'amber',  icon: 'hospital' },
    { id: 'uphc',    name: 'Koramangala UPHC',        type: 'Govt. health centre', city: 'Bengaluru', records: 2,  sync: 'Jan 2026',    tone: 'teal',   icon: 'building-fill-check' },
  ],
  // Care-context records linked to your ABHA over ABDM
  records: [
    { id: 'ar1', title: 'OP consultation — Cardiology', facility: 'Lakeside Hospital',  hiType: 'OPConsultation',     date: '12 Jun 2026', fresh: true },
    { id: 'ar2', title: 'Lipid panel',                  facility: 'Bluebird Labs',  hiType: 'DiagnosticReport',   date: '10 Jun 2026', fresh: true, go: ['labDetail', { id: 'lipid' }] },
    { id: 'ar3', title: 'Discharge summary',            facility: 'Orchid Hospital', hiType: 'DischargeSummary',  date: '02 Feb 2026' },
    { id: 'ar4', title: 'Chest X-ray report',           facility: 'Orchid Hospital', hiType: 'DiagnosticReport',  date: '02 Feb 2026' },
    { id: 'ar5', title: 'Prescription — Metformin',     facility: 'Maple Clinic',      hiType: 'Prescription',      date: '18 Apr 2026' },
    { id: 'ar6', title: 'COVID-19 vaccination · CoWIN',   facility: 'Koramangala UPHC',   hiType: 'ImmunizationRecord', date: 'Sep 2025' },
  ],
  // Pending consent requests from Health Information Users (HIUs)
  requests: [
    { id: 'q1', requester: 'Dr. Amita Rao', org: 'Lakeside Hospital', kind: 'Doctor', tone: 'blue', initials: 'AR',
      purpose: 'Care Management', hiTypes: ['OPConsultation', 'DiagnosticReport', 'Prescription'],
      from: '01 Jan 2026', to: '20 Jun 2026', expiry: '30 days', mode: 'View only', requestedOn: '2 h ago' },
    { id: 'q2', requester: 'Sample Health', org: 'Claim #CLM-4471', kind: 'Insurer', tone: 'amber', initials: 'SH',
      purpose: 'Healthcare Payment', hiTypes: ['DischargeSummary', 'DiagnosticReport', 'Invoice'],
      from: '25 Jan 2026', to: '10 Feb 2026', expiry: '6 months', mode: 'View only', requestedOn: 'Yesterday' },
  ],
  // Active consent grants
  consents: [
    { id: 'c1', grantedTo: 'Dr. Rina Desai', org: 'Maple Clinic', kind: 'Doctor', tone: 'purple', initials: 'RD',
      purpose: 'Care Management', hiTypes: ['DiagnosticReport', 'Prescription'],
      from: '01 Mar 2026', to: '18 Apr 2026', grantedOn: '18 Apr 2026', expires: 'in 22 days', accesses: 3 },
    { id: 'c2', grantedTo: 'Lakeside Hospital', org: 'Cardiology dept.', kind: 'Hospital', tone: 'blue', initials: 'LH',
      purpose: 'Care Management', hiTypes: ['OPConsultation', 'DiagnosticReport', 'Prescription'],
      from: '01 Jan 2026', to: '12 Jun 2026', grantedOn: '12 Jun 2026', expires: 'in 5 months', accesses: 1 },
  ],
  // Expired / revoked / denied
  history: [
    { id: 'h1', grantedTo: 'MFC Nutrition', org: 'Diet plan hand-off', kind: 'App', tone: 'green', initials: 'MF', purpose: 'Self Requested', state: 'Revoked', on: '20 May 2026' },
    { id: 'h2', grantedTo: 'Dr. Nadia Okafor', org: 'Jasmine Skin Clinic', kind: 'Doctor', tone: 'amber', initials: 'NO', purpose: 'Care Management', state: 'Expired', on: '01 Apr 2026' },
    { id: 'h3', grantedTo: 'Lakeside Hospital ER', org: 'SOS · auto-granted', kind: 'Hospital', tone: 'red', initials: 'ER', purpose: 'Break the Glass', state: 'Expired', on: '18 Feb 2026' },
  ],
  // ABDM / MeitY standard consent purposes
  purposes: ['Care Management', 'Break the Glass', 'Self Requested', 'Public Health', 'Healthcare Payment'],
  // Dependents whose ABHA you manage under the nominee model. Only children —
  // capable adults hold their own ABHA and can share records instead.
  dependents: [
    { id: 'd_ira', name: 'Ira Patel', rel: 'Daughter · 4', tone: 'green', initials: 'IP', abha: null, address: null, kyc: null, nominee: true },
  ],
  // Break-the-Glass emergency access, auto-granted during an SOS
  emergency: { hiTypes: ['DiagnosticReport', 'Prescription', 'DischargeSummary'], window: '24 hours' },
};

// ── Per-category record lists (drives catDetail + recordDetail) ───────────
// Row shape: [title, sub, status, tone, go?] — go: 'lab:lipid' | 'vital:bp'.
const CAT_RECORDS = {
  demographics: [
    ['Personal details', 'Aarav Patel · b. 1991', 'Current', 'blue'],
    ['Home address', 'Koramangala, Bengaluru', 'Current', 'green'],
    ['Phone & email', 'Verified Apr 2026', 'Current', 'blue'],
  ],
  contacts: [
    ['Aanya Patel', 'Spouse · primary', 'Notify', 'red'],
    ['Raj Patel', 'Father', 'Notify', 'amber'],
    ['Dr. Amita Rao', 'Primary physician', 'Notify', 'blue'],
  ],
  insurance: [
    ['Sample Health', 'Member · active', 'Active', 'green'],
    ['Policy number', 'SH-2291-4408', 'On file', 'blue'],
    ['Co-pay', '₹0 cashless · ₹300 OPD', 'Set', 'amber'],
  ],
  notes: [
    ['Cardiology follow-up', 'Dr. Rao · May 2026', 'Signed', 'purple'],
    ['Endocrine check-in', 'Dr. Desai · Apr 2026', 'Signed', 'green'],
    ['Annual physical', 'Dr. Rivera · 2025', 'Signed', 'blue'],
  ],
  vitals: [
    ['Blood pressure', '124/79 · today', 'Normal', 'green', 'vital:bp'],
    ['Heart rate', '68 bpm · resting', 'Normal', 'green', 'vital:hr'],
    ['Blood glucose', '112 mg/dL · fasting', 'Watch', 'amber', 'vital:glucose'],
    ['Weight & BMI', '78 kg · 24.7', 'Normal', 'blue', 'vital:weight'],
    ['Temperature', '36.8 °C', 'Normal', 'green', 'vital:temp'],
    ['Activity', '6,420 steps today', 'On track', 'amber', 'vital:steps'],
  ],
  vax: [
    ['Influenza', 'Oct 2025', 'Up to date', 'green'],
    ['COVID-19 booster', 'Sep 2025 · CoWIN', 'Up to date', 'green'],
    ['Tdap', '2022', 'Due 2032', 'blue'],
  ],
  family: [
    ['Heart disease', 'Father · paternal', 'Noted', 'red'],
    ['Type II diabetes', 'Grandmother', 'Noted', 'amber'],
    ['Hypertension', 'Mother', 'Noted', 'blue'],
  ],
  allergies: [
    ['Penicillin', 'Severe reaction', 'Alert', 'red'],
    ['Latex', 'Skin reaction', 'Alert', 'amber'],
    ['Peanuts', 'Mild', 'Caution', 'blue'],
  ],
  labs: [
    ['Lipid Panel', 'Bluebird Labs · 10 Jun', 'Normal', 'green', 'lab:lipid'],
    ['A1c (HbA1c)', 'Bluebird Labs · pending', 'Pending', 'amber'],
    ['Complete Blood Count', 'Lakeside Hospital · 02 Apr', 'Normal', 'green'],
    ['Urinalysis', 'Cedar Labs · 18 Mar', 'Normal', 'green'],
    ['Vitamin D', 'Cedar Labs · 18 Mar', 'Low', 'red'],
  ],
  imaging: [
    ['Chest X-ray', 'Lakeside Hospital · Apr 2026', 'Clear', 'green'],
    ['Knee MRI', 'HealthScan · Apr 2026', 'Reviewed', 'blue'],
    ['Abdominal US', 'Lakeside Hospital · Jan 2026', 'Normal', 'green'],
  ],
  biopsy: [
    ['Skin biopsy', 'Cedar Diagnostics · Mar 2026', 'Benign', 'green'],
    ['Colon polyp', 'Lakeside Hospital · 2025', 'Benign', 'green'],
    ['Cytology smear', 'Cedar Labs · 2025', 'Normal', 'blue'],
  ],
  intake: [
    ['ER admission', 'Lakeside Hospital · Feb 2026', 'On file', 'blue'],
    ['Pre-op intake', 'Hilltop Surgical · Apr 2026', 'On file', 'green'],
    ['Observation intake', 'Lakeside Hospital · 2025', 'On file', 'gray'],
  ],
  surgical: [
    ['Arthroscopy — R knee', 'Hilltop Surgical · Apr 2026', 'Report', 'red'],
    ['Anesthesia record', 'Dr. Lin · Apr 2026', 'Report', 'blue'],
  ],
  discharge: [
    ['ER discharge', 'Lakeside Hospital · Feb 2026', 'Summary', 'blue'],
    ['Post-op discharge', 'Hilltop Surgical · Apr 2026', 'Summary', 'green'],
    ['Observation stay', 'Lakeside Hospital · 2025', 'Summary', 'gray'],
  ],
  mental: [
    ['Therapy progress', 'Dr. Cole · May 2026', 'Notes', 'purple'],
    ['Psych evaluation', 'Dr. Cole · 2025', 'Complete', 'blue'],
    ['Counseling summary', 'EMD Care · Apr 2026', 'Notes', 'green'],
  ],
  therapy: [
    ['Physical therapy', 'RehabWorks · ongoing', 'Active', 'amber'],
    ['Occupational therapy', 'RehabWorks · 2025', 'Complete', 'green'],
    ['Speech therapy', 'PhysioPlus · 2024', 'Complete', 'blue'],
  ],
  dental: [
    ['Dental cleaning', 'BrightSmile · Mar 2026', 'Done', 'green'],
    ['Eye exam', 'VisionOne · Feb 2026', '20/20', 'blue'],
    ['Glasses prescription', 'VisionOne · Feb 2026', 'On file', 'amber'],
  ],
  consent: [
    ['Surgery consent', 'Hilltop Surgical · Apr 2026', 'Signed', 'green'],
    ['Telehealth consent', 'EMD · 2025', 'Signed', 'blue'],
    ['Data-sharing consent', 'EMD · 2026', 'Signed', 'purple'],
  ],
  directives: [
    ['Living will', 'On file · 2024', 'Active', 'teal'],
    ['Healthcare proxy', 'Designated · 2024', 'Active', 'green'],
  ],
  selftrack: [
    ['Apple Watch', 'Steps, HR, sleep', 'Syncing', 'red'],
    ['Glucose monitor', 'Daily · this week', 'Tracking', 'amber'],
    ['Symptom journal', '3 entries · May', 'Logged', 'blue'],
  ],
};

// ── Vitals & trends (14-day series, oldest → newest) ──────────────────────
const VITALS = {
  hr:      { label: 'Heart rate', unit: 'bpm', img: 'assets/obj/heart.webp', color: 'var(--accent-text)', current: '68', status: 'Normal', tone: 'green', ref: 'Resting · healthy range 60–100', source: 'Smartwatch · continuous', band: [60, 100], scale: [40, 120],
             series: [74, 72, 75, 71, 73, 70, 69, 72, 70, 68, 71, 67, 69, 68],
             readings: [['68 bpm', 'Today · 9:20 AM'], ['67 bpm', 'Yesterday · 10:02 PM'], ['71 bpm', 'Yesterday · 8:14 AM'], ['69 bpm', 'Tue · 9:44 PM']],
             insight: 'Resting heart rate is down ~4 bpm over two weeks — a good sign of improving fitness.' },
  bp:      { label: 'Blood pressure', unit: 'mmHg', img: 'assets/obj/heartmonitor.webp', color: 'var(--action-text)', current: '124/79', status: 'Normal', tone: 'green', ref: 'Target · below 130/85', source: 'Home cuff · manual log', band: [90, 130], scale: [80, 160],
             series: [131, 128, 130, 127, 126, 129, 125, 127, 124, 126, 123, 125, 124, 124],
             series2: [84, 82, 83, 81, 82, 80, 81, 80, 79, 80, 78, 80, 79, 79],
             readings: [['124/79', 'Today · 8:05 AM'], ['125/80', 'Yesterday · 8:12 AM'], ['123/78', 'Wed · 8:30 AM'], ['126/80', 'Tue · 8:02 AM']],
             insight: 'Systolic is holding under your 130 target for 9 straight days. Keep sodium moderate.' },
  glucose: { label: 'Blood glucose', unit: 'mg/dL', img: 'assets/obj/glucometer.webp', color: 'var(--success-fg)', current: '112', status: 'Slightly high', tone: 'amber', ref: 'Fasting · target 80–110', source: 'Glucometer · fasting', band: [80, 110], scale: [60, 160],
             series: [121, 118, 124, 115, 117, 112, 119, 114, 116, 111, 113, 116, 110, 112],
             readings: [['112 mg/dL', 'Today · 7:40 AM'], ['110 mg/dL', 'Yesterday · 7:35 AM'], ['116 mg/dL', 'Wed · 7:50 AM'], ['113 mg/dL', 'Tue · 7:42 AM']],
             insight: 'Fasting glucose is 2 mg/dL above target on average. Your A1c recheck is due in 9 days.' },
  weight:  { label: 'Weight', unit: 'kg', img: 'assets/obj/scale.webp', color: 'var(--action-text)', current: '78.0', status: 'BMI 24.7', tone: 'green', ref: 'Goal · 75 kg by August', source: 'Smart scale · weekly', goal: 75, scale: [70, 85],
             series: [80.2, 80.0, 79.6, 79.8, 79.4, 79.1, 79.2, 78.8, 78.9, 78.5, 78.4, 78.2, 78.1, 78.0],
             readings: [['78.0 kg', 'Today · 7:00 AM'], ['78.1 kg', 'Mon · 7:05 AM'], ['78.4 kg', '18 May · 7:02 AM'], ['78.9 kg', '11 May · 7:10 AM']],
             insight: '2.2 kg down since April — on pace for your 75 kg goal.' },
  steps:   { label: 'Activity', unit: 'steps', img: 'assets/obj/running.webp', color: 'var(--warn-fg)', current: '6,420', status: 'On track', tone: 'amber', ref: 'Goal · 8,000 steps/day', source: 'Phone + smartwatch', goal: 8000, scale: [0, 10000],
             series: [5200, 7100, 6400, 4800, 8200, 7600, 3900, 6800, 7200, 5900, 6100, 8400, 7000, 6420],
             readings: [['6,420 steps', 'Today'], ['7,000 steps', 'Yesterday'], ['8,400 steps', 'Wed'], ['6,100 steps', 'Tue']],
             insight: 'You hit your 8k goal twice this week. An evening walk usually closes the gap.' },
  temp:    { label: 'Temperature', unit: '°C', img: 'assets/obj/thermometer.webp', color: 'var(--action-text)', current: '36.8', status: 'Normal', tone: 'green', ref: 'Normal · 36.1–37.2', source: 'Thermometer · manual', band: [36.1, 37.2], scale: [35.5, 38.5],
             series: [36.7, 36.8, 36.6, 36.9, 36.8, 36.7, 36.8, 37.0, 36.8, 36.7, 36.8, 36.9, 36.7, 36.8],
             readings: [['36.8 °C', 'Today · 8:00 AM'], ['36.7 °C', 'Yesterday'], ['36.9 °C', 'Wed'], ['36.8 °C', 'Tue']],
             insight: 'Stable and normal across the last two weeks.' },
};

// One vital as a screen needs it: the number, and whether it lies inside the person's own target.
// Words only say where it lies against that target. What it means is for a clinician.
const VITAL_NAMES = { hr: 'Heart rate', bp: 'Blood pressure', glucose: 'Glucose', weight: 'Weight', steps: 'Steps', temp: 'Temperature' };
const VITAL_ICONS = { hr: 'heart', bp: 'activity', glucose: 'droplet', weight: 'speedometer2', steps: 'person-walking', temp: 'thermometer-half' };
function vitalNow(key) {
  const b = VITALS[key], n = parseFloat(String(b.current).replace(/,/g, '')), low2 = parseFloat(String(b.current).split('/')[1]);
  const [lo, hi] = b.band || [null, null];
  const where = b.band ? (n > hi || low2 > 85 ? 'above' : n < lo ? 'below' : 'in') : 'in';
  const target = key === 'bp' ? 'below 130/85' : b.band ? `${lo} to ${hi}` : `${b.goal.toLocaleString()} ${b.unit}`;
  return { ...b, key, name: VITAL_NAMES[key], icon: VITAL_ICONS[key], n, lo, hi, where, off: where !== 'in', words: where === 'in' ? '' : `${where === 'above' ? 'Above' : 'Below'} your target`, target };
}
// add a reading to the shared data, so every screen shows it
function logVital(key, value, value2) {
  const b = VITALS[key], text = value2 ? `${value}/${value2}` : key === 'steps' ? Math.round(value).toLocaleString() : String(value);
  b.series = [...b.series.slice(1), value]; b.current = text;
  b.readings = [[key === 'bp' ? text : `${text} ${b.unit}`, 'Just now'], ...b.readings];
}

// ── SOS incident history ───────────────────────────────────────────────────
const INCIDENTS = [
  { id: 'inc1', sim: true, kind: 'SOS response', detailTitle: 'Simulated SOS response', icon: 'truck-front', tone: 'red', when: '18 Feb · 6:42 PM', status: 'Resolved', responder: 'EMS-04 · Lakeside Hospital', outcome: 'Transported to Lakeside ER · discharged the same evening.',
    timeline: [['6:42 PM', 'SOS held — dispatch requested'], ['6:43 PM', 'EMS-04 assigned · 3 contacts notified'], ['6:44 PM', 'ABHA Break-the-Glass granted · 24h'], ['6:51 PM', 'Ambulance arrived at your location'], ['7:24 PM', 'Admitted to Lakeside ER'], ['9:10 PM', 'Resolved — discharged']],
    shared: ['Live location', 'Medical ID', 'Emergency contacts', 'ABHA critical records'] },
  { id: 'inc2', sim: true, kind: 'Test alert', icon: 'check2', tone: 'green', when: 'Sat · 9:14 PM', status: 'Resolved', responder: 'Drill — services not dispatched', outcome: 'Everything checked out. All 3 contacts received and acknowledged the test.',
    timeline: [['9:14 PM', 'Test alert started'], ['9:14 PM', 'Contacts notified — marked as drill'], ['9:16 PM', 'Aanya acknowledged'], ['9:18 PM', 'Test closed']],
    shared: ['Live location', 'Emergency contacts'] },
  { id: 'inc3', sim: true, kind: 'Location share', icon: 'geo-alt', tone: 'blue', when: '12 May · 8:05 AM', status: 'Ended', responder: 'Shared with Aanya Patel', outcome: 'Live location shared for 32 minutes during a commute.',
    timeline: [['8:05 AM', 'Live location shared with Aanya'], ['8:37 AM', 'Sharing ended by you']],
    shared: ['Live location'] },
];

// ── Insurance claims ───────────────────────────────────────────────────────
const CLAIMS = [
  { id: 'clm1', title: 'Cashless — knee arthroscopy', org: 'Hilltop Surgical', amount: '₹1,84,000', status: 'Approved', tone: 'green', date: 'Apr 2026', ref: 'CLM-4471',
    steps: [['Pre-authorisation requested', '2 Apr'], ['Approved by Sample Health', '3 Apr'], ['Settled directly with hospital', '20 Apr']] },
  { id: 'clm2', title: 'Reimbursement — lab tests', org: 'Bluebird Labs', amount: '₹4,850', status: 'Processing', tone: 'amber', date: 'May 2026', ref: 'CLM-4512',
    steps: [['Claim submitted with invoices', '14 May'], ['Documents verified', '16 May'], ['Payout under review', 'In progress']] },
  { id: 'clm3', title: 'OPD claim — consultation', org: 'Maple Clinic', amount: '₹600', status: 'Action needed', tone: 'red', date: 'May 2026', ref: 'CLM-4520',
    steps: [['Claim submitted', '21 May'], ['Insurer asked for the doctor’s prescription', '23 May'], ['Upload pending — from you', 'Waiting']] },
];

// ── Help center ────────────────────────────────────────────────────────────
const FAQS = [
  { group: 'SOS & emergencies', icon: 'heart-pulse', tone: 'red',
    note: 'In an emergency, call 112. A request isn’t help until a service acknowledges it.', qs: [
    ['What happens when I hold SOS?', 'Holding SOS starts an emergency request attempt. Help is not confirmed until an authorised service acknowledges it. If you need immediate help, call 112. In this prototype, nothing is actually sent, dialled, shared or notified.'],
    ['Will responders see my records?', 'Not automatically. Break-the-Glass eligibility or being a nominee does not itself give access. In a qualifying emergency, a verified nominee may authorise a named, verified healthcare provider (HIU) to request only approved record types for the configured duration. The requester, purpose, scope and exact expiry are always shown. This prototype grants no real record access.'],
    ['Can I cancel an SOS?', 'You can cancel the app’s request attempt and the app records the outcome. Cancelling here does not end a 112 call or guarantee that a service which already acknowledged the request will stop. Contact that service directly.'],
  ] },
  { group: 'Records & ABHA', icon: 'file-medical', tone: 'blue', qs: [
    ['Where do my records live?', 'Clinical records stay in your ABHA and move over ABDM with your consent. EaseMyDisease stores only what ABHA doesn’t — like insurance and self-tracking.'],
    ['How do I add an old paper report?', 'Vault → Add: scan it with your camera. We OCR the values and file it in the right category automatically.'],
    ['Who can see my records?', 'Nobody without your consent. Check Profile → Privacy → Access log to see every view, and revoke any grant from ABHA → Consent.'],
  ] },
  { group: 'Consults & payments', icon: 'chat-dots', tone: 'purple', qs: [
    ['How do video consults work?', 'Book a slot, pay in-app, and join from Appointments. Notes and prescriptions sync to your vault automatically after the call.'],
    ['Can I pay at the clinic instead?', 'Yes — choose “Pay at clinic” at checkout for in-person visits. Video consults are prepaid.'],
    ['How do refunds work?', 'Cancel more than 2 hours before the slot for a full refund to the original payment method within 3–5 days.'],
  ] },
  { group: 'Account & privacy', icon: 'shield-lock', tone: 'green', qs: [
    ['Is my data encrypted?', 'Yes — end-to-end. Your vault is encrypted on your device and we cannot read it without your key.'],
    ['How do I export everything?', 'Profile → Privacy & data → Export all data gives you a FHIR bundle and PDFs of every record.'],
    ['How do I delete my account?', 'Profile → Privacy & data → Delete account. Your ABHA is never deleted by us — it stays yours on ABDM.'],
  ] },
];

// ── Record access log (who saw what) ──────────────────────────────────────
const ACCESS_LOG = [
  { who: 'Dr. Amita Rao', org: 'Lakeside Hospital · Cardiology', what: 'Viewed lipid panel + 2 records', when: 'Yesterday · 4:12 PM', via: 'ABHA consent', tone: 'blue', initials: 'AR' },
  { who: 'Sample Health', org: 'Claim CLM-4471', what: 'Viewed discharge summary', when: '20 May · 11:02 AM', via: 'ABHA consent', tone: 'amber', initials: 'SH' },
  { who: 'You', org: 'This device · Bengaluru', what: 'Exported vault backup', when: '20 May · 9:00 AM', via: 'In-app', tone: 'green', initials: 'AP' },
  { who: 'Lakeside Hospital ER', org: 'Emergency team', what: 'Viewed critical records', when: '18 Feb · 6:44 PM', via: 'Break the Glass', tone: 'red', initials: 'ER' },
];

// ── Unified activity feed ──────────────────────────────────────────────────
const ACTIVITY = [
  { icon: 'clipboard2-pulse', tone: 'blue', title: "Lipid panel uploaded & OCR'd", sub: 'Bluebird Labs', when: 'Today · 9:02 AM', go: ['labDetail', { id: 'lipid' }] },
  { icon: 'share', tone: 'green', title: 'Records shared with Dr. Rao', sub: 'Cardiology · expires in 7 days', when: 'Yesterday · 4:10 PM', go: ['accessLog', {}] },
  { icon: 'capsule', tone: 'purple', title: 'Metformin refill requested', sub: '60 tablets · Maple Pharmacy', when: 'Yesterday · 9:30 AM', go: ['orderTrack', { id: 'ord1' }] },
  { icon: 'calendar-check', tone: 'blue', title: 'Appointment confirmed', sub: 'Dr. Amita Rao · Tue 16 Jun, 3:00 PM', when: 'Mon · 2:22 PM', go: ['apptDetail', { id: 1 }] },
  { icon: 'check2', tone: 'green', title: 'SOS test alert — resolved', sub: 'Drill · contacts acknowledged', when: 'Sat · 9:14 PM', go: ['incidentDetail', { id: 'inc2' }] },
  { icon: 'shield-fill-check', tone: 'amber', title: 'Vault backed up', sub: '286 records encrypted & synced', when: '20 May', go: null },
  { icon: 'activity', tone: 'red', title: 'BP logged — 124/79', sub: 'Within your target range', when: '19 May · 8:05 AM', go: ['vitalDetail', { metric: 'bp' }] },
  { icon: 'file-earmark-medical', tone: 'green', title: 'Discharge summary fetched', sub: 'Orchid Hospital · via ABHA', when: '02 Feb', go: ['abhaRecords', {}] },
];

// ── Organ → consult specialty ──────────────────────────────────────────────
const ORGAN_SPEC = { heart: 'Cardiology', lungs: 'Pulmonology', brain: 'Neurology', nervous: 'Neurology', stomach: 'Gastroenterology', stomach2: 'Gastroenterology', liver: 'Hepatology', gallbladder: 'Gastroenterology', kidneys: 'Nephrology', vision: 'Ophthalmology', hearing: 'ENT', smell: 'ENT', voice: 'ENT', taste: 'Dentistry', oral: 'Dentistry', skeleton: 'Orthopedics', joints: 'Orthopedics', muscle: 'Physiotherapy', blood: 'Hematology', lymph: 'Immunology', endocrine: 'Endocrinology', cellular: 'Endocrinology', arteries: 'Vascular' };

// ── Doctors by specialty (real entries + deterministic fill) ───────────────
const SPEC_ALIAS = { 'Cardiology': 'Cardiologist', 'General medicine': 'General Physician', 'Pediatrics': 'Pediatrician', 'Dermatology': 'Dermatologist', 'Endocrinology': 'Internal Medicine' };
const GEN_NAMES = ['Dr. Kavya Menon', 'Dr. Arjun Bhat', 'Dr. Sneha Kulkarni', 'Dr. Vikram Shetty', 'Dr. Ananya Krishnan', 'Dr. Rohan Gupta', 'Dr. Meera Nambiar', 'Dr. Farhan Ali', 'Dr. Priya Nair', 'Dr. Sanjay Kumar', 'Dr. Divya Reddy', 'Dr. Karthik Rao'];
const GEN_HOSPS = ['Lakeside Hospital', 'Maple Clinic', 'Hilltop Hospital', 'Orchid Hospital', 'Greenfield Hospital', 'Riverbend Hospital'];
const GEN_TONES = ['blue', 'purple', 'green', 'red', 'amber', 'teal'];
const SPEC_ROLE = { 'General medicine': 'General Physician', 'Dentistry': 'Dentist', 'Dermatology': 'Dermatologist', 'Pediatrics': 'Pediatrician', 'Cardiology': 'Cardiologist', 'Orthopedics': 'Orthopaedic Surgeon', 'ENT': 'ENT Specialist', 'Ophthalmology': 'Ophthalmologist', 'Psychiatry': 'Psychiatrist', 'Gastroenterology': 'Gastroenterologist', 'Pulmonology': 'Pulmonologist', 'Neurology': 'Neurologist', 'Endocrinology': 'Endocrinologist', 'Nutrition': 'Nutritionist', 'Physiotherapy': 'Physiotherapist', 'General surgery': 'General Surgeon', 'Nephrology': 'Nephrologist', 'Allergy': 'Allergist', 'Rheumatology': 'Rheumatologist', 'Hepatology': 'Hepatologist', 'Oncology': 'Oncologist', 'Hematology': 'Haematologist', 'Immunology': 'Immunologist', 'Radiology': 'Radiologist', 'Pathology': 'Pathologist', 'Anaesthesiology': 'Anaesthesiologist', 'Vascular': 'Vascular Surgeon', 'Neurosurgery': 'Neurosurgeon', 'Speech therapy': 'Speech Therapist', 'Geriatrics': 'Geriatrician', 'Emergency': 'Emergency Physician', 'Pharmacy': 'Clinical Pharmacist' };
function docsForSpec(label) {
  let h = 0; for (let i = 0; i < label.length; i++) h = (h * 31 + label.charCodeAt(i)) >>> 0;
  const out = DOCTORS.filter(d => d.spec === SPEC_ALIAS[label]).map(d => ({ ...d }));
  const extra = 3 + (h % 2);
  for (let i = 0; i < extra; i++) {
    const name = GEN_NAMES[(h + i * 5) % GEN_NAMES.length];
    if (out.some(d => d.name === name)) continue;
    const initials = name.replace('Dr. ', '').split(' ').map(w => w[0]).join('');
    out.push({
      id: 'gen-' + h + '-' + i, initials, tone: GEN_TONES[(h + i) % 6], name, spec: SPEC_ROLE[label] || label, specKey: label,
      exp: (6 + (h + i * 3) % 14) + ' yr', rating: (4.5 + ((h + i) % 5) / 10).toFixed(1), reviews: String(120 + (h * 7 + i * 53) % 900),
      distance: (1 + (h + i * 2) % 8) + '.' + ((h + i) % 9) + ' km', price: '₹' + (350 + ((h + i) % 6) * 50),
      online: (h + i) % 3 !== 0, hospital: GEN_HOSPS[(h + i) % 6], langs: 'EN · HI',
      about: `${label} specialist focused on evidence-based, patient-first care. Consults in English and Hindi.`,
    });
  }
  return out;
}

// ── Pharmacy ───────────────────────────────────────────────────────────────
const PHARMACIES = [
  { id: 'maple',   name: 'Maple Pharmacy',  branch: 'Koramangala 4th Block', distance: '0.8 km', eta: '45 min',      rating: '4.6', priceFactor: 1.00, tone: 'green',  badge: 'Fastest',    delivery: true, pickup: true },
  { id: 'banyan',  name: 'Banyan Pharmacy',          branch: '80 Feet Road',          distance: '1.2 km', eta: '1.5 h',       rating: '4.4', priceFactor: 0.92, tone: 'blue',   badge: 'Best price', delivery: true, pickup: true },
  { id: 'online',  name: 'Sample Online',         branch: 'Delivery only',         distance: null,     eta: 'Tomorrow AM', rating: '4.5', priceFactor: 0.88, tone: 'amber',  badge: null,         delivery: true, pickup: false },
  { id: 'neem', name: 'Neem Pharmacy', branch: 'Jyoti Nivas College Rd', distance: '2.1 km', eta: '2 h',        rating: '4.3', priceFactor: 1.05, tone: 'purple', badge: 'Open 24/7',  delivery: true, pickup: true },
];
// Refill-pack price per medication id (full qty pack)
const MED_PRICES = { 1: 42, 2: 96, 3: 88, 4: 310, 5: 420, 6: 890, 7: 145, 8: 260, 9: 180 };
// Generic (same-salt) substitutes — licensed equivalents at lower prices
const GENERICS = {
  2: { name: 'Omeprazole 20 mg (generic)',    maker: 'Jan Aushadhi',                price: 38 },
  3: { name: 'Cetirizine syrup (generic)',    maker: 'Cipla Generics',              price: 34 },
  4: { name: 'Latanoprost 0.005% (generic)',  maker: 'Sun Pharma',                  price: 165 },
  5: { name: 'Salbutamol 100 mcg inhaler',    maker: 'same salt as Albuterol',      price: 190 },
  6: { name: 'Glargine biosimilar 20 U',      maker: 'Biocon · doctor-approved',    price: 640 },
};
const ORDERS = [
  { id: 'ord1', pharmacy: 'Maple Pharmacy', branch: 'Koramangala 4th Block', status: 'Out for delivery', stage: 3, eta: 'Arriving ~7:40 PM', placed: 'Today · 5:12 PM', total: '₹222', tone: 'green', active: true, partner: 'Ravi K', vehicle: 'Bike · KA 05 MJ 4412', otp: '4471',
    items: [['Metformin 500 mg', '60 tablets', '₹42'], ['Vitamin D3 2000 IU', '60 capsules', '₹180']],
    steps: [['Order placed', '5:12 PM'], ['Prescription verified', '5:20 PM'], ['Packed at store', '6:05 PM'], ['Out for delivery', '6:48 PM'], ['Delivered', '—']] },
  { id: 'ord0', pharmacy: 'Banyan Pharmacy', branch: '80 Feet Road', status: 'Delivered', stage: 5, eta: 'Delivered 02 May · 1:02 PM', placed: '02 May · 11:04 AM', total: '₹96', tone: 'gray', active: false, partner: 'Suresh M', vehicle: 'Bike', otp: '—',
    items: [['Omeprazole 20 mg', '30 capsules', '₹96']],
    steps: [['Order placed', '11:04 AM'], ['Prescription verified', '11:10 AM'], ['Packed at store', '11:40 AM'], ['Out for delivery', '12:15 PM'], ['Delivered', '1:02 PM']] },
];

// ── Security & compliance register ───────────────────────────────────────
// India-first (ABDM ecosystem + DPDP) with the global frameworks that
// actually apply to a consumer health app. Each entry powers one row in
// the Security & compliance hub; `go` deep-links to where it lives in-app.
const COMPLIANCE = [
  // India
  { id: 'abdm', region: 'india', name: 'ABDM', full: 'Ayushman Bharat Digital Mission', status: 'Certified', tone: 'blue', icon: 'heart-pulse',
    sub: 'M1 · M2 · M3',
    means: 'EaseMyDisease is certified against all three ABDM milestones — creating and verifying ABHA (M1), linking your records as a health repository (M2), and fetching records with consent as a health information user (M3).',
    points: ['ABHA create, link & verify — M1', 'Records linked over care contexts — M2', 'Consent-based record fetch — M3', 'Scan & Share at OPD counters', 'HPR-verified doctors · HFR-listed facilities'],
    go: ['abhaHub', {}], goLabel: 'Open ABHA' },
  { id: 'dpdp', region: 'india', name: 'DPDP Act 2023', full: 'Digital Personal Data Protection Act', status: 'Compliant', tone: 'green', icon: 'shield-lock',
    sub: 'Your data rights',
    means: 'India’s data-protection law. Every use of your data needs a stated purpose, a plain-language notice and your consent — with a Grievance Officer you can reach in the app.',
    points: ['Itemised notice in English, हिन्दी and 10 more languages', 'See, correct, erase and nominate — in the app', 'Consent as easy to withdraw as to give', 'Breach alerts to you without delay · report to the Board within 72 hours', 'Under-18s only with verified parental consent'],
    go: ['dataRights', {}], goLabel: 'Use your data rights' },
  { id: 'tpg', region: 'india', name: 'Telemedicine', full: 'MoHFW · NMC Telemedicine Practice Guidelines', status: 'Compliant', tone: 'purple', icon: 'camera-video',
    sub: 'Registered doctors',
    means: 'Video and chat consults follow the national telemedicine rules — NMC-registered doctors, patient consent before recording, and signed e-prescriptions only where permitted.',
    points: ['Name, qualification and registration number on every profile', 'Your age and identity confirmed before a consult', 'Consent captured before recording', 'Signed e-Rx · no Schedule X or narcotic drugs over tele', 'Advice comes only from doctors — never from AI'],
    go: ['doctors', {}], goLabel: 'Find a doctor' },
  { id: 'nhcx', region: 'india', name: 'NHCX', full: 'National Health Claims Exchange · NHA + IRDAI', status: 'Connected', tone: 'amber', icon: 'receipt',
    sub: 'Insurance claims',
    means: 'Cashless pre-auths and reimbursements are exchanged with your insurer over NHCX — one standard pipe instead of hospital-by-hospital paperwork, so claims settle faster.',
    points: ['Standardised e-claims with Sample Health', 'Live status from insurer to app', 'Paperless pre-authorisation'],
    go: ['claims', {}], goLabel: 'Track claims' },
  { id: 'cdsco', region: 'india', name: 'Pharmacy rules', full: 'Drugs and Cosmetics Act · Schedule H/H1', status: 'Compliant', tone: 'red', icon: 'capsule',
    sub: 'Licensed · verified Rx',
    means: 'Medicine orders are fulfilled only by licensed pharmacies. A pharmacist verifies every prescription before dispatch, and generic substitutes are CDSCO-approved equivalents.',
    points: ['Pharmacist checks every order', 'Schedule H/H1 need a valid Rx', 'Only licensed generic makers'],
    go: ['pharmacy', {}], goLabel: 'Open pharmacy' },
  { id: 'certin', region: 'india', name: 'IT Act & CERT-In', full: 'Information Technology Act, 2000 · CERT-In Directions 2022', status: 'Compliant', tone: 'blue', icon: 'shield-shaded',
    sub: 'Security · incidents',
    means: 'Health data is sensitive personal data under the IT Act. We follow the required security practices and report qualifying cyber incidents to CERT-In.',
    points: ['Incidents reported to CERT-In within 6 hours', 'Security logs kept in India for 180 days', 'Annual audit by a CERT-In empanelled auditor'] },
  { id: 'ecom', region: 'india', name: 'Consumer rules', full: 'Consumer Protection (E-Commerce) Rules, 2020', status: 'Compliant', tone: 'amber', icon: 'bag-check',
    sub: 'Prices, sellers, refunds',
    means: 'Every booking and medicine order shows the full price, who is selling, and the refund and cancellation terms before you pay — with a named Grievance Officer.',
    points: ['Total price with taxes before payment', 'Seller and licence shown on every order', 'Grievances acknowledged in 48 hours, resolved in a month or sooner'],
    go: ['grievance', {}], goLabel: 'Grievance redressal' },
  // Global
  { id: 'gdpr', region: 'global', name: 'GDPR', full: 'EU General Data Protection Regulation', status: 'Compliant', tone: 'blue', icon: 'globe2',
    sub: 'For users in the EU / EEA',
    means: 'If you use EaseMyDisease from the EU, GDPR rights apply automatically — portability, erasure, and processing records — with EU data kept on EU infrastructure.',
    points: ['Data portability (FHIR bundle)', 'Right to be forgotten', 'EU data stays in the EU', 'DPO contactable in-app'],
    go: ['privacy', {}], goLabel: 'Exercise your rights' },
  { id: 'hipaa', region: 'global', name: 'HIPAA', full: 'US Health Insurance Portability and Accountability Act', status: 'Ready', tone: 'purple', icon: 'shield-fill-check',
    sub: 'Safeguards for US care partners',
    means: 'Security-rule safeguards — encryption, access controls, audit trails — are already in place, so US providers and insurers can connect under a business-associate agreement when EMD operates in the US.',
    points: ['PHI encrypted in transit & at rest', 'Role-based access + audit trails', 'BAA-ready for US partners'] },
  { id: 'iso', region: 'global', name: 'ISO 27001:2022', full: 'Information security management', status: 'Certified', tone: 'green', icon: 'patch-check',
    sub: 'Independently audited ISMS',
    means: 'Our security management system — how we build, run and monitor the service — is certified and re-audited annually by an accredited body.',
    points: ['Annual surveillance audits', 'Risk-managed change control', 'Vendor & cloud due diligence'] },
  { id: 'soc2', region: 'global', name: 'SOC 2 Type II', full: 'Service Organization Controls', status: 'Audited', tone: 'amber', icon: 'clipboard-check',
    sub: 'Controls proven over time',
    means: 'An independent auditor verified our security, availability and confidentiality controls operating effectively over a 12-month window — the report enterprises and insurers ask for.',
    points: ['Security · availability · confidentiality', '12-month observation window', 'Report available to partners'] },
  { id: 'fhir', region: 'global', name: 'HL7 FHIR R4', full: 'Fast Healthcare Interoperability Resources', status: 'Native', tone: 'blue', icon: 'diagram-3',
    sub: 'The same standard ABDM speaks',
    means: 'Your records are stored and exchanged as FHIR resources — the global interoperability standard that ABDM, US and EU systems all use. Your data is portable anywhere, by design.',
    points: ['FHIR-native record store', 'One-tap FHIR bundle export', 'Interoperable with ABDM, US & EU systems'],
    go: ['privacy', {}], goLabel: 'Export your data' },
  { id: 'wcag', region: 'global', name: 'WCAG 2.1 AA', full: 'Web Content Accessibility Guidelines', status: 'Conformant', tone: 'green', icon: 'universal-access-circle',
    sub: 'Usable by everyone',
    means: 'Contrast, touch-target sizes, screen-reader labels and reduced-motion support meet WCAG 2.1 AA — healthcare has to work for every body.',
    points: ['AA contrast across light & dark', '44px+ touch targets', 'Reduced-motion respected', 'Meets India’s IS 17802 accessibility standard (RPwD Act)'] },
  { id: 'fedramp', region: 'global', name: 'FedRAMP', full: 'US federal cloud authorization', status: 'Not applicable', tone: 'gray', icon: 'bank2',
    sub: 'Only for US government cloud vendors',
    means: 'FedRAMP authorizes cloud services sold to US federal agencies. It doesn’t apply to a consumer health app — it enters the roadmap only if EMD serves US government health programs.',
    points: ['Not required for consumer health apps', 'Revisited if US federal contracts arise'] },
];

// Administration facts per prescription (append-only; nothing above is changed).
// A missing amount/route is DELIBERATE for liquids we have no prescribed volume
// for — the logging sheet must show "Not recorded" and refuse to confirm rather
// than assume 1 mL or any other dose.
const RX_ADMIN = {
  1:  { strength: '500 mg', form: 'Tablet',        amount: 1, amountUnit: 'tablet',  route: 'Oral' },
  2:  { strength: '20 mg',  form: 'Capsule',       amount: 1, amountUnit: 'capsule', route: 'Oral' },
  3:  { strength: '5 mg/5 mL', form: 'Oral syrup' },
  4:  { strength: '0.005%', form: 'Eye drops',     amount: 1, amountUnit: 'drop',    route: 'Ophthalmic (both eyes)', device: 'Dropper bottle' },
  5:  { strength: '90 mcg', form: 'Inhaler',       amount: 2, amountUnit: 'puffs',   route: 'Inhaled', device: 'Metered-dose inhaler + spacer' },
  6:  { strength: '20 units', form: 'Injection',   amount: 20, amountUnit: 'units',  route: 'Subcutaneous', device: 'Prefilled pen' },
  7:  { strength: '1% gel', form: 'Topical gel',   amount: 2, amountUnit: 'g',       route: 'Topical' },
  8:  { strength: '5% patch', form: 'Patch',       amount: 1, amountUnit: 'patch',   route: 'Transdermal' },
  9:  { strength: '2000 IU', form: 'Capsule',      amount: 1, amountUnit: 'capsule', route: 'Oral' },
  10: { strength: '250 mg/5 mL', form: 'Oral suspension' },
};
const rxAdmin = (id) => RX_ADMIN[id] || {};

// Approved-equivalence facts for generic substitution. 'same' / 'differs' are
// asserted facts only; null means we hold no data and equivalence must NOT be
// inferred. approved !== true always blocks confirmation.
// `record` is the governed equivalence record itself and must carry authority,
// id, effective (date/version) and provenance. We hold NO such record in this
// prototype, so every substitution fails closed — matching salt, strength,
// form, route, maker or price is NOT evidence of approval and must never be
// upgraded into one.
const GENERIC_EQUIV = {
  2: { strength: 'same',   form: 'same',   route: 'same', device: 'same',   pack: 'same', approved: null, record: null },
  3: { strength: null,     form: null,     route: null,   device: null,     pack: null,   approved: null, record: null },
  4: { strength: 'same',   form: 'same',   route: 'same', device: 'same',   pack: 'same', approved: null, record: null },
  5: { strength: 'differs', form: 'same',  route: 'same', device: 'differs', pack: 'same', approved: null, record: null, note: '90 mcg vs 100 mcg, different inhaler device' },
  6: { strength: 'same',   form: 'same',   route: 'same', device: 'differs', pack: 'same', approved: false, record: null, note: 'Biosimilar — prescriber sign-off required' },
};
const genericEquiv = (id) => GENERIC_EQUIV[id] || null;
// Proposed product facts shown in the Current vs Proposed comparison.
const GENERIC_ADMIN = {
  2: { strength: '20 mg',  form: 'Capsule',  route: 'Oral', device: null },
  3: { strength: null,     form: 'Oral syrup', route: null, device: null },
  4: { strength: '0.005%', form: 'Eye drops', route: 'Ophthalmic (both eyes)', device: 'Dropper bottle' },
  5: { strength: '100 mcg', form: 'Inhaler',  route: 'Inhaled', device: 'Dry-powder inhaler' },
  6: { strength: '20 units', form: 'Injection', route: 'Subcutaneous', device: 'Vial + syringe' },
};

// One registration per clinician — every Verified badge resolves through here.
// Returns null when nothing is verified: callers must then show NO badge.
const NMC_LINE = 'Verified with the NMC doctor registry';
const NMC_LINE_HI = 'NMC डॉक्टर रजिस्ट्री से सत्यापित';
function docCred(key) {
  const d = DOCTORS.find(x => x.id === key || x.name === key);
  return (d && d.reg && d.regVerifiedOn) ? { reg: d.reg, council: d.regCouncil, verifiedOn: d.regVerifiedOn, hprId: d.hprId || null } : null;
}

window.DB = { USER, CONTACTS, DOCTORS, SPECIALTIES, APPTS, RX, MED_TYPES, DOSAGE_FORMS, medTypeImg, supplyUnit, RX_ADMIN, rxAdmin, GENERIC_EQUIV, genericEquiv, GENERIC_ADMIN, REC_CATS, REC_GROUPS, CAT_RECORDS, LABS, labSummary, labRowLine, clinicalState, ORGANS, NOTIFS, ABHA, HI_TYPES, VITALS, vitalNow, logVital, INCIDENTS, CLAIMS, FAQS, ACCESS_LOG, ACTIVITY, ORGAN_SPEC, docsForSpec, PHARMACIES, MED_PRICES, GENERICS, ORDERS, COMPLIANCE, docCred, NMC_LINE, NMC_LINE_HI };
