import React from 'react';
import { NavLink } from 'react-router-dom';
import { 
  LayoutDashboard, Users, PhoneCall, ShieldAlert, 
  Settings as SettingsIcon, LogOut, MessageSquare, ChevronRight, X
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import Avatar from './Avatar';

export default function Sidebar({ isOpen, onClose }) {
  const { admin, logout } = useAuth();

  const navGroups = [
    {
      title: 'OVERVIEW',
      items: [
        { to: '/', label: 'Dashboard', icon: LayoutDashboard }
      ]
    },
    {
      title: 'MANAGEMENT',
      items: [
        { to: '/users', label: 'Users', icon: Users },
        { to: '/calls', label: 'Calls', icon: PhoneCall },
        { to: '/reports', label: 'Reports', icon: ShieldAlert }
      ]
    },
    {
      title: 'SYSTEM',
      items: [
        { to: '/settings', label: 'Settings', icon: SettingsIcon }
      ]
    }
  ];

  return (
    <>
      {/* Mobile Backdrop */}
      {isOpen && (
        <div 
          className="fixed inset-0 bg-slate-950/60 backdrop-blur-xs z-40 lg:hidden"
          onClick={onClose}
        />
      )}

      {/* Sidebar Container */}
      <aside
        className={`fixed top-0 bottom-0 left-0 z-50 w-64 bg-[var(--bg-sidebar)] border-r border-[var(--border-main)] flex flex-col justify-between transition-transform duration-200 ease-in-out lg:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div>
          {/* Logo Header */}
          <div className="h-16 px-6 flex items-center justify-between border-b border-[var(--border-main)]">
            <div className="flex items-center gap-3">
              <div className="h-9 w-9 rounded-xl bg-gradient-to-tr from-purple-600 to-indigo-600 flex items-center justify-center shadow-md shadow-purple-600/25">
                <MessageSquare className="h-4.5 w-4.5 text-white" />
              </div>
              <div>
                <span className="font-bold text-base tracking-tight text-[var(--text-primary)]">CHATTRIX</span>
                <span className="text-[10px] block font-semibold text-[var(--brand-primary)] uppercase tracking-wider -mt-1">
                  Admin Platform
                </span>
              </div>
            </div>

            {/* Mobile close button */}
            <button
              onClick={onClose}
              className="lg:hidden p-1.5 text-[var(--text-muted)] hover:text-[var(--text-primary)] rounded-lg"
            >
              <X className="h-5 w-5" />
            </button>
          </div>

          {/* Navigation Items */}
          <div className="p-4 space-y-6 overflow-y-auto max-h-[calc(100vh-140px)]">
            {navGroups.map((group, idx) => (
              <div key={idx} className="space-y-1">
                <p className="px-3 text-[11px] font-semibold tracking-wider text-[var(--text-muted)] uppercase mb-2">
                  {group.title}
                </p>
                {group.items.map((item) => {
                  const Icon = item.icon;
                  return (
                    <NavLink
                      key={item.to}
                      to={item.to}
                      end={item.to === '/'}
                      onClick={() => {
                        if (window.innerWidth < 1024) onClose();
                      }}
                      className={({ isActive }) =>
                        `group flex items-center justify-between px-3.5 py-2.5 rounded-xl text-xs font-medium transition-all duration-150 ${
                          isActive
                            ? 'bg-[var(--brand-light)] text-[var(--brand-primary)] font-semibold border border-[var(--brand-border)] shadow-xs'
                            : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-hover)]'
                        }`
                      }
                    >
                      {({ isActive }) => (
                        <>
                          <div className="flex items-center gap-3">
                            <Icon
                              className={`h-4 w-4 transition-colors ${
                                isActive
                                  ? 'text-[var(--brand-primary)]'
                                  : 'text-[var(--text-muted)] group-hover:text-[var(--text-primary)]'
                              }`}
                            />
                            <span>{item.label}</span>
                          </div>
                          {isActive && (
                            <ChevronRight className="h-3.5 w-3.5 text-[var(--brand-primary)] opacity-70" />
                          )}
                        </>
                      )}
                    </NavLink>
                  );
                })}
              </div>
            ))}
          </div>
        </div>

        {/* Admin Profile Footer */}
        <div className="p-4 border-t border-[var(--border-main)] bg-[var(--bg-muted)]/50">
          <div className="flex items-center gap-3 mb-3">
            <Avatar name={admin?.fullName || 'Superadmin'} email={admin?.email} size="sm" />
            <div className="overflow-hidden flex-1">
              <p className="text-xs font-semibold text-[var(--text-primary)] truncate">
                {admin?.fullName || 'Administrator'}
              </p>
              <p className="text-[11px] text-[var(--text-muted)] truncate">{admin?.email}</p>
            </div>
          </div>

          <button
            onClick={logout}
            className="w-full flex items-center justify-center gap-2 py-2 px-3 rounded-xl text-xs font-medium text-[var(--text-secondary)] hover:text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/30 border border-transparent hover:border-rose-200 dark:hover:border-rose-900/50 transition-all cursor-pointer"
          >
            <LogOut className="h-3.5 w-3.5" />
            <span>Sign Out</span>
          </button>
        </div>
      </aside>
    </>
  );
}
