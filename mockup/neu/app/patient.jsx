// patient.jsx: whose records these are. The signed-in person is the only one: family relationship is not
// authorization, so records another adult shares open in their own read-only view (see familyMember).
// Loaded after abha.jsx, before shell.jsx and the screens.

const PatientCtx = React.createContext(null);
const usePatient = () => React.useContext(PatientCtx);

function PatientProvider({ children }) {
  const [active] = React.useState(() => window.DB.USER);
  return <PatientCtx.Provider value={{ active }}>{children}</PatientCtx.Provider>;
}

Object.assign(window, { PatientProvider, usePatient });
