import { Outlet, NavLink } from 'react-router-dom';

const nav = [
  { to: '/dashboard', label: 'Dashboard' },
  { to: '/paycheck', label: 'Paycheck' },
  { to: '/macro', label: 'Macro' },
];

export default function Layout() {
  return (
    <div className="min-h-screen bg-slate-100 flex flex-col">
      <header className="bg-white border-b border-slate-200 shadow-sm">
        <div className="max-w-6xl mx-auto px-4 py-3 flex items-center justify-between">
          <NavLink to="/dashboard" className="font-mono font-bold text-xl text-slate-800">
            Reserve
          </NavLink>
          <nav className="flex gap-4">
            {nav.map(({ to, label }) => (
              <NavLink
                key={to}
                to={to}
                className={({ isActive }) =>
                  `font-medium px-3 py-1.5 rounded-md ${
                    isActive ? 'bg-slate-200 text-slate-900' : 'text-slate-600 hover:bg-slate-100'
                  }`
                }
              >
                {label}
              </NavLink>
            ))}
          </nav>
        </div>
      </header>
      <main className="flex-1 max-w-6xl w-full mx-auto px-4 py-6">
        <Outlet />
      </main>
    </div>
  );
}
