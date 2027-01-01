// screens_compliance.jsx: the rules and standards we work to, in plain words. It is a list, never proof:
// no status, no badge, and nothing here may say that something is certified, compliant or in force.

const { useState: useRulesState } = React;

// say: two or three words. what: the rule in one sentence. asks: what the rule asks of any health app, not what we have done
const DESIGN_RULES = [
  ['Privacy', 'shield', [
    { name: 'DPDP Act 2023', full: 'Digital Personal Data Protection Act', say: 'India',
      what: 'India’s data protection law.',
      asks: ['A plain notice first', 'Withdrawing as easy as agreeing', 'Ways to see, correct and erase', 'Someone you name to act for you', 'Leaks told to you and the Data Protection Board', 'A parent’s verified consent under 18'],
      go: ['dataRights'], act: 'Use your data rights' },
    { name: 'GDPR', full: 'General Data Protection Regulation', say: 'European Union',
      what: 'It covers people in the EU.',
      asks: ['A copy of your data to take with you', 'Your data erased when you ask', 'Someone to reach about your data'],
      go: ['privacy'], act: 'Open privacy and data' },
    { name: 'HIPAA', full: 'Health Insurance Portability and Accountability Act', say: 'United States',
      what: 'For care partners in the US: doctors, insurers and those who work for them.',
      asks: ['Health data kept safe, stored or sent', 'Access only for those who need it', 'A log of who opened what', 'A signed agreement with partners'] },
  ]],
  ['Records', 'records', [
    { name: 'ABDM', full: 'Ayushman Bharat Digital Mission', say: 'India’s record network',
      what: 'It links your records to one ABHA number. They are shared only with your consent.',
      asks: ['ABHA created, linked and checked', 'Each record linked to its visit', 'Records fetched only with consent'],
      go: ['abhaHub'], act: 'Open ABHA', artefact: true },
    { name: 'HL7 FHIR R4', full: 'Fast Healthcare Interoperability Resources', say: 'Shared file format',
      what: 'The common format for health records. ABDM uses it too.',
      asks: ['Records other systems can read', 'A copy you can take elsewhere'],
      go: ['privacy'], act: 'Export your data' },
  ]],
  ['Care', 'stethoscope', [
    { name: 'Telemedicine', full: 'Telemedicine Practice Guidelines, India', say: 'Online visits',
      what: 'India’s rules for seeing a doctor online.',
      asks: ['A registered doctor, with name, degree and number', 'Your age and identity checked first', 'Your consent before any recording', 'No Schedule X or narcotic drugs', 'Advice from a doctor, never from AI'],
      tab: 'doctors', act: 'Find a doctor' },
    { name: 'Pharmacy rules', full: 'Drugs and Cosmetics Act, Schedules H and H1', say: 'Selling medicines',
      what: 'Who may sell medicines, and which need a prescription.',
      asks: ['Sale only by licensed pharmacies', 'A pharmacist’s check on every order', 'A prescription for Schedule H and H1', 'Generics only from licensed makers'],
      go: ['pharmacy'], act: 'Open pharmacy' },
    { name: 'Consumer rules', full: 'Consumer Protection (E-Commerce) Rules, 2020', say: 'Prices and refunds',
      what: 'India’s rules for anyone who sells online.',
      asks: ['Full price with taxes before you pay', 'The seller’s name and refund terms', 'Complaints confirmed in 48 hours', 'Complaints settled within a month'],
      go: ['grievance'], act: 'Make a complaint' },
    { name: 'NHCX', full: 'National Health Claims Exchange', say: 'Insurance claims',
      what: 'India’s shared system for sending claims to insurers.',
      asks: ['Claims sent in one standard form', 'Cashless approval without paper', 'Claim status from the insurer'],
      go: ['claims'], act: 'See your claims' },
  ]],
  ['Security', 'lock', [
    { name: 'IT Act and CERT-In', full: 'Information Technology Act, 2000, and CERT-In Directions, 2022', say: 'Cyber attacks',
      what: 'India’s law on keeping digital data safe.',
      asks: ['Attacks reported within 6 hours', 'Logs kept in India for 180 days', 'A yearly security audit from outside'] },
    { name: 'ISO 27001:2022', full: 'Information security management', say: 'Managing security',
      what: 'An international standard for security in a company.',
      asks: ['Risks that are known and planned for', 'Changes made in a controlled way', 'Checks on suppliers and cloud services', 'Yearly audits from outside'] },
    { name: 'SOC 2 Type II', full: 'Service Organization Controls', say: 'Security audit',
      what: 'How an outside auditor tests a service.',
      asks: ['Controls that keep it secure, running and private', 'A test over months, not on one day'] },
    { name: 'WCAG 2.1 AA', full: 'Web Content Accessibility Guidelines, and India’s IS 17802', say: 'Usable by everyone',
      what: 'Apps that people with disabilities can use.',
      asks: ['Enough contrast to read every word', 'Names for screen readers to speak', 'Text that can grow and still fit'] },
  ]],
];

function RuleSheet({ rule, nav, onClose }) {
  const A = useAbha(), consent = (A.consents || [])[0];
  const leave = (go) => () => { onClose(); go(); };
  const open = rule.tab ? () => nav.tab(rule.tab) : rule.go && (() => nav.push(...rule.go));
  return (
    <BottomSheet title={rule.name} sub={rule.full} onClose={onClose} foot={open && (
      <div className="stack s">
        <MButton block onClick={leave(open)}>{rule.act}</MButton>
        {rule.artefact && <MButton variant="quiet" block onClick={leave(() => (consent ? nav.push('consentArtefact', { id: consent.id, kind: 'consent' }) : nav.push('abhaConsent')))}>See a consent record</MButton>}
      </div>
    )}>
      <div className="stack">
        <p>{rule.what}</p>
        <b>It asks for</b>
        <Points items={rule.asks.map(a => ['dot', a])} />
        <p className="small muted">Not a certificate.</p>
      </div>
    </BottomSheet>
  );
}

function ScreenCompliance({ nav }) {
  const [open, setOpen] = useRulesState(null), [at, setAt] = useRulesState(0), [topic, , rules] = DESIGN_RULES[at];
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={'Laws and rules we design\u00a0for'} />
      <div className="scroll">
        <Moment small obj="scales" title="The list we work to, not a certificate" />
        <div className="gap-l" />
        <Keys items={DESIGN_RULES.map(([label, obj], i) => ({ obj, label, on: at === i, onClick: () => setAt(i) }))} />
        <div className="gap-l" />
        <Slab label={topic}>{rules.map(r => <MRow key={r.name} title={r.name} sub={r.say} onClick={() => setOpen(r)} />)}</Slab>
        <SectionLabel>What you can do</SectionLabel>
        <Slab>
          <MRow pic="seen" title="Who saw your records" onClick={() => nav.push('accessLog')} />
          <MRow pic="scales" title="Your data rights" onClick={() => nav.push('dataRights')} />
          <MRow pic="letter" title="Make a complaint" onClick={() => nav.push('grievance')} />
        </Slab>
      </div>
      {open && <RuleSheet rule={open} nav={nav} onClose={() => setOpen(null)} />}
    </>
  );
}

Object.assign(window, { ScreenCompliance });
