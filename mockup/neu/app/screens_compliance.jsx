// screens_compliance.jsx: the rules and standards we work to, in plain words. It is a list, never proof:
// no status, no badge, and nothing here may say that something is certified, compliant or in force.

const { useState: useRulesState } = React;

// what: the rule in one sentence. asks: what the rule asks of any health app, not what we have done
const DESIGN_RULES = [
  ['Your privacy', [
    { name: 'DPDP Act 2023', full: 'Digital Personal Data Protection Act', line: 'India’s data protection law',
      what: 'It covers how your personal data may be used in India.',
      asks: ['A plain notice before data is used', 'Withdrawing as easy as agreeing', 'Ways to see, correct and erase data', 'A person you name to act for you', 'Word to you and the Data Protection Board if data leaks', 'A parent’s verified consent under 18'],
      go: ['dataRights'], act: 'Use your data rights' },
    { name: 'GDPR', full: 'General Data Protection Regulation', line: 'If you are in the EU',
      what: 'The European Union’s data protection law. It covers people in the EU.',
      asks: ['A copy of your data to take with you', 'Your data erased when you ask', 'Someone to reach about your data'],
      go: ['privacy'], act: 'Open privacy and data' },
    { name: 'HIPAA', full: 'Health Insurance Portability and Accountability Act', line: 'For care partners in the US',
      what: 'The US law on health information held by doctors, insurers and the companies that work for them.',
      asks: ['Health data kept safe, stored or sent', 'Access only for those who need it', 'A log of who opened what', 'A signed agreement with partners'] },
  ]],
  ['Your records', [
    { name: 'ABDM', full: 'Ayushman Bharat Digital Mission', line: 'India’s health record network',
      what: 'It links your records from different places to one ABHA number, and shares them only with your consent.',
      asks: ['ABHA created, linked and checked', 'Each record linked to its visit', 'Records fetched only with consent'],
      go: ['abhaHub'], act: 'Open ABHA', artefact: true },
    { name: 'HL7 FHIR R4', full: 'Fast Healthcare Interoperability Resources', line: 'A shared format for records',
      what: 'The common format for health records. ABDM uses it too.',
      asks: ['Records other systems can read', 'A copy you can take elsewhere'],
      go: ['privacy'], act: 'Export your data' },
  ]],
  ['Care and payments', [
    { name: 'Telemedicine', full: 'Telemedicine Practice Guidelines, India', line: 'Video, voice and chat visits',
      what: 'India’s rules for seeing a doctor online.',
      asks: ['A registered doctor, with name, degree and number shown', 'Your age and identity checked first', 'Your consent before any recording', 'No Schedule X or narcotic drugs prescribed online', 'Advice from a doctor, never from AI'],
      tab: 'doctors', act: 'Find a doctor' },
    { name: 'Pharmacy rules', full: 'Drugs and Cosmetics Act, Schedules H and H1', line: 'Who may sell medicines',
      what: 'India’s law on who may sell medicines and which ones need a prescription.',
      asks: ['Sale only by licensed pharmacies', 'A pharmacist’s check on every order', 'A valid prescription for Schedule H and H1 medicines', 'Generics only from licensed makers'],
      go: ['pharmacy'], act: 'Open pharmacy' },
    { name: 'Consumer rules', full: 'Consumer Protection (E-Commerce) Rules, 2020', line: 'Prices, sellers and refunds',
      what: 'India’s rules for anyone who sells online.',
      asks: ['Full price with taxes before you pay', 'The seller’s name and refund terms', 'Complaints acknowledged in 48 hours and settled within a month'],
      go: ['grievance'], act: 'Make a complaint' },
    { name: 'NHCX', full: 'National Health Claims Exchange', line: 'Insurance claims',
      what: 'India’s shared system for sending health claims to insurers.',
      asks: ['Claims sent in one standard form', 'Cashless approval without paper', 'Claim status from the insurer'],
      go: ['claims'], act: 'See your claims' },
  ]],
  ['Security and access', [
    { name: 'IT Act and CERT-In', full: 'Information Technology Act, 2000, and CERT-In Directions, 2022', line: 'Reporting cyber attacks',
      what: 'India’s law on keeping digital data safe, and its rules for reporting cyber attacks.',
      asks: ['Attacks reported within 6 hours', 'Logs kept in India for 180 days', 'A yearly security audit from outside'] },
    { name: 'ISO 27001:2022', full: 'Information security management', line: 'A standard for managing security',
      what: 'An international standard for managing security in a company.',
      asks: ['Risks that are known and planned for', 'Changes made in a controlled way', 'Checks on suppliers and cloud services', 'Yearly audits from outside'] },
    { name: 'SOC 2 Type II', full: 'Service Organization Controls', line: 'A type of security audit',
      what: 'A way for an outside auditor to test how a service protects data.',
      asks: ['Controls that keep a service secure, running and private', 'A test over months, not on one day'] },
    { name: 'WCAG 2.1 AA', full: 'Web Content Accessibility Guidelines, and India’s IS 17802', line: 'An app everyone can use',
      what: 'Guidelines that make apps usable for people with disabilities.',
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
        <b>What it asks for</b>
        <Points items={rule.asks.map(a => ['dot', a])} />
        <p className="small muted">This is not a certificate.</p>
      </div>
    </BottomSheet>
  );
}

function ScreenCompliance({ nav }) {
  const [open, setOpen] = useRulesState(null);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Rules we design for" />
      <div className="scroll">
        <p className="muted">This is the list we work to, not a certificate.</p>
        {DESIGN_RULES.map(([topic, rules]) => (
          <React.Fragment key={topic}>
            <SectionLabel>{topic}</SectionLabel>
            <Slab>{rules.map(r => <MRow key={r.name} title={r.name} sub={r.line} onClick={() => setOpen(r)} />)}</Slab>
          </React.Fragment>
        ))}
        <SectionLabel>What you can do</SectionLabel>
        <Slab>
          <MRow title="See who opened your records" onClick={() => nav.push('accessLog')} />
          <MRow title="Use your data rights" onClick={() => nav.push('dataRights')} />
          <MRow title="Make a complaint" sub="To the Grievance Officer" onClick={() => nav.push('grievance')} />
        </Slab>
      </div>
      {open && <RuleSheet rule={open} nav={nav} onClose={() => setOpen(null)} />}
    </>
  );
}

Object.assign(window, { ScreenCompliance });
