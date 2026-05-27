import React from 'react';
import { NavLink, Outlet, Navigate } from 'react-router';
import { LayoutDashboard, Users, UserSquare2, Receipt, Calendar, LogOut, Menu } from 'lucide-react';
import { useAppContext } from '../store';

export const Layout = () => {
  const { user, logout } = useAppContext();
  const [sidebarOpen, setSidebarOpen] = React.useState(false);

  if (!user) {
    return <Navigate to="/" replace />;
  }

  const navItems = [
    { name: 'Dashboard', path: '/dashboard', icon: LayoutDashboard, roles: ['diretor', 'staff', 'treinador'] },
    { name: 'Utilizadores', path: '/dashboard/users', icon: Users, roles: ['diretor'] },
    // { name: 'Escalões', path: '/dashboard/escaloes', icon: LayoutDashboard, roles: ['diretor', 'staff'] }, // desativado
    { name: 'Atletas', path: '/dashboard/athletes', icon: UserSquare2, roles: ['diretor', 'staff', 'treinador'] },
    { name: 'Mensalidades', path: '/dashboard/billing', icon: Receipt, roles: ['diretor', 'staff'] },
    { name: 'Agenda', path: '/dashboard/schedule', icon: Calendar, roles: ['diretor', 'staff', 'treinador'] },
  ];

  const allowedNav = navItems.filter(item => item.roles.includes(user.perfil));

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col md:flex-row">
      {/* Mobile Header */}
      <div className="md:hidden flex items-center justify-between p-4 bg-emerald-700 text-white">
        <h1 className="text-xl font-bold">Clube BelaVida</h1>
        <button onClick={() => setSidebarOpen(!sidebarOpen)}>
          <Menu className="h-6 w-6" />
        </button>
      </div>

      {/* Sidebar */}
      <aside className={`fixed inset-y-0 left-0 z-50 w-64 bg-emerald-800 text-white transform transition-transform duration-200 ease-in-out md:relative md:translate-x-0 ${sidebarOpen ? 'translate-x-0' : '-translate-x-full'}`}>
        <div className="h-16 flex items-center px-6 bg-emerald-900 border-b border-emerald-700">
          <h1 className="text-2xl font-extrabold tracking-tight">BelaVida</h1>
        </div>
        
        <div className="p-4 flex items-center space-x-3 border-b border-emerald-700/50">
          <div className="w-10 h-10 rounded-full bg-emerald-600 flex items-center justify-center font-bold">
            {user.nome.charAt(0)}
          </div>
          <div className="overflow-hidden">
            <p className="font-medium truncate">{user.nome}</p>
            <p className="text-xs text-emerald-300 capitalize">{user.perfil}</p>
          </div>
        </div>

        <nav className="p-4 space-y-1">
          {allowedNav.map(item => (
            <NavLink
              key={item.path}
              to={item.path}
              end={item.path === '/dashboard'}
              onClick={() => setSidebarOpen(false)}
              className={({ isActive }) =>
                `flex items-center space-x-3 px-3 py-2.5 rounded-md transition-colors ${
                  isActive ? 'bg-emerald-700 text-white font-medium' : 'text-emerald-100 hover:bg-emerald-700/50 hover:text-white'
                }`
              }
            >
              <item.icon className="h-5 w-5" />
              <span>{item.name}</span>
            </NavLink>
          ))}
        </nav>
        
        <div className="absolute bottom-0 w-full p-4 border-t border-emerald-700/50">
          <button 
            onClick={logout}
            className="flex items-center space-x-3 px-3 py-2 w-full text-emerald-100 hover:bg-emerald-700/50 rounded-md transition-colors"
          >
            <LogOut className="h-5 w-5" />
            <span>Sair da conta</span>
          </button>
        </div>
      </aside>

      {/* Main content */}
      <main className="flex-1 flex flex-col h-screen overflow-hidden">
        <div className="flex-1 overflow-auto p-4 md:p-8">
          <Outlet />
        </div>
      </main>
    </div>
  );
};
