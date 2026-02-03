import { Routes, Route, Navigate } from 'react-router-dom';
import { useStore } from './hooks/useStore';
import Onboarding from './pages/Onboarding';
import Dashboard from './pages/Dashboard';
import Paycheck from './pages/Paycheck';
import Macro from './pages/Macro';
import Layout from './components/Layout';

export default function App() {
  const state = useStore();
  const completed = state.settings.onboardingComplete;

  return (
    <Routes>
      <Route path="/onboarding" element={<Onboarding />} />
      <Route
        path="/"
        element={completed ? <Layout /> : <Navigate to="/onboarding" replace />}
      >
        <Route index element={<Navigate to="/dashboard" replace />} />
        <Route path="dashboard" element={<Dashboard />} />
        <Route path="paycheck" element={<Paycheck />} />
        <Route path="macro" element={<Macro />} />
      </Route>
      <Route path="*" element={<Navigate to={completed ? '/dashboard' : '/onboarding'} replace />} />
    </Routes>
  );
}
