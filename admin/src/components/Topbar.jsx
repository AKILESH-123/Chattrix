import React, { useState } from 'react';
import { useLocation } from 'react-router-dom';
import { 
  Menu, Sun, Moon, Bell, Search, ShieldCheck, 
  ExternalLink, UserCheck
} from 'lucide-react';
import { useTheme } from '../context/ThemeContext';
import { useAuth } from '../context/AuthContext';
import Avatar from './Avatar';

export default function Topbar({ onMenuClick }) {
  const { isDark, toggleTheme } = useTheme();
  const { admin } = useAuth();
  const location = useLocation();
  const [notificationsOpen, setNotificationsOpen] = useState(false);

  // Derive breadcrumbs based on pathname
  const getBreadcrumb = () => {
    switch (location.pathname) {
      case '/':
        return { title: 'Dashboard', path: 'Overview' };
      case '/users':
        return { title: 'Users', path: 'Management / Users' };
      case '/calls':
        return { title: 'Calls', path: 'Management / WebRTC Calls' };
      case '/reports':
        return { title: 'Reports', path: 'Management / Moderation Reports' };
      case '/settings':
        return { title: 'Settings', path: 'System / Configuration' };
      default:
        return { title: 'Admin', path: 'Overview' };
    }
  };

  const breadcrumb = getBreadcrumb();

  return (
    <header className="sticky top-0 z-30 h-16 glass-header flex items-center justify-between px-4 sm:px-8 transition-colors">
      {/* Left: Mobile hamburger & breadcrumb */}
      <div className="flex items-center gap-3">
        <button
          onClick={onMenuClick}
          className="lg:hidden p-2 text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-muted)] rounded-xl transition-colors cursor-pointer"
          aria-label="Open sidebar"
        >
          <Menu className="h-5 w-5" />
        </button>

        <div>
          <div className="flex items-center gap-2 text-[11px] font-medium text-[var(--text-muted)]">
            <span>CHATTRIX</span>
            <span>/</span>
            <span className="text-[var(--brand-primary)]">{breadcrumb.path}</span>
          </div>
          <h2 className="text-base font-semibold text-[var(--text-primary)] tracking-tight">
            {breadcrumb.title}
          </h2>
        </div>
      </div>

      {/* Right: Actions, notifications, theme toggle & admin profile */}
      <div className="flex items-center gap-3">
        {/* Quick status pill */}
        <div className="hidden md:flex items-center gap-1.5 px-3 py-1 bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-200/80 dark:border-emerald-800/40 rounded-full text-[11px] font-medium text-emerald-700 dark:text-emerald-400">
          <span className="h-1.5 w-1.5 rounded-full bg-emerald-500 animate-pulse" />
          <span>MySQL Real-time</span>
        </div>

        {/* Notifications Dropdown */}
        <div className="relative">
          <button
            onClick={() => setNotificationsOpen(!notificationsOpen)}
            className="p-2 text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-muted)] rounded-xl transition-colors relative cursor-pointer"
            aria-label="View notifications"
          >
            <Bell className="h-4.5 w-4.5" />
            <span className="absolute top-1.5 right-1.5 h-2 w-2 rounded-full bg-purple-600 ring-2 ring-[var(--bg-card)]" />
          </button>

          {notificationsOpen && (
            <div className="absolute right-0 mt-2 w-72 glass-card rounded-2xl shadow-xl p-3 z-50 animate-fade-in border border-[var(--border-main)]">
              <div className="flex items-center justify-between pb-2 border-b border-[var(--border-main)] mb-2">
                <span className="text-xs font-semibold text-[var(--text-primary)]">System Alerts</span>
                <span className="text-[10px] text-[var(--brand-primary)] cursor-pointer">Mark read</span>
              </div>
              <div className="space-y-2 text-xs">
                <div className="p-2 rounded-lg bg-[var(--bg-muted)] text-[var(--text-secondary)]">
                  <p className="font-medium text-[var(--text-primary)]">WebRTC Service Active</p>
                  <p className="text-[10px] text-[var(--text-muted)] mt-0.5">TURN/STUN relays responsive</p>
                </div>
                <div className="p-2 rounded-lg bg-[var(--bg-muted)] text-[var(--text-secondary)]">
                  <p className="font-medium text-[var(--text-primary)]">Database Synchronized</p>
                  <p className="text-[10px] text-[var(--text-muted)] mt-0.5">0 replication lag reported</p>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* Theme Toggle Button */}
        <button
          onClick={toggleTheme}
          className="p-2 text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-muted)] rounded-xl transition-colors cursor-pointer"
          title={`Switch to ${isDark ? 'Light' : 'Dark'} mode`}
          aria-label="Toggle theme"
        >
          {isDark ? <Sun className="h-4.5 w-4.5 text-amber-400" /> : <Moon className="h-4.5 w-4.5 text-purple-600" />}
        </button>

        {/* Profile Pill */}
        <div className="flex items-center gap-2 pl-2 border-l border-[var(--border-main)]">
          <Avatar name={admin?.fullName || 'Admin'} email={admin?.email} size="sm" />
          <div className="hidden sm:block text-left">
            <p className="text-xs font-semibold text-[var(--text-primary)] leading-tight">
              {admin?.fullName || 'Admin'}
            </p>
            <p className="text-[10px] text-[var(--text-muted)]">Superuser</p>
          </div>
        </div>
      </div>
    </header>
  );
}
