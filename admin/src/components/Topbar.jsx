import React, { useState, useEffect, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import { Search, Bell, Sun, Moon, Menu, ChevronDown, LogOut, Database } from 'lucide-react';
import { useTheme } from '../context/ThemeContext';
import { useAuth } from '../context/AuthContext';
import api from '../services/api';

export default function Topbar({ onMenuClick }) {
  const { isDark, toggleTheme } = useTheme();
  const { admin, logout } = useAuth();
  const navigate = useNavigate();
  const searchRef = useRef(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [dbStatus, setDbStatus] = useState('checking'); // 'connected' | 'error' | 'checking'
  const [menuOpen, setMenuOpen] = useState(false);

  // Ctrl + K shortcut to focus global search
  useEffect(() => {
    const onKeyDown = (e) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        searchRef.current?.focus();
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, []);

  // Live database status check
  useEffect(() => {
    let active = true;
    const checkDb = async () => {
      try {
        const res = await api.get('/admin/database');
        if (!active) return;
        const status = res?.data?.data?.status || res?.data?.status;
        setDbStatus(status === 'connected' ? 'connected' : 'error');
      } catch {
        if (active) setDbStatus('error');
      }
    };
    checkDb();
    const id = setInterval(checkDb, 30000);
    return () => {
      active = false;
      clearInterval(id);
    };
  }, []);

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    if (searchQuery.trim()) {
      navigate(`/users?search=${encodeURIComponent(searchQuery.trim())}`);
    }
  };

  const initial = (admin?.fullName || admin?.email || 'A').charAt(0).toUpperCase();

  return (
    <header className="sticky top-0 z-30 h-16 bg-[var(--bg-header)] backdrop-blur-md border-b border-[var(--border-main)] px-4 sm:px-6 flex items-center justify-between gap-4">
      {/* Left: Mobile menu toggle + Pill Search bar */}
      <div className="flex items-center gap-3 flex-1 min-w-0">
        <button
          type="button"
          onClick={onMenuClick}
          className="lg:hidden p-2 rounded-xl text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-muted)] cursor-pointer"
          aria-label="Open menu"
        >
          <Menu className="h-5 w-5" />
        </button>

        <form onSubmit={handleSearchSubmit} className="relative flex-1 max-w-md">
          <Search className="h-4 w-4 text-[var(--text-muted)] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
          <input
            ref={searchRef}
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search users, chats, messages...  (Ctrl + K)"
            className="w-full h-10 pl-10 pr-4 rounded-full bg-[var(--bg-muted)] border border-transparent focus:border-[var(--brand-border)] focus:outline-none text-xs text-[var(--text-primary)] placeholder:text-[var(--text-muted)] transition-colors"
          />
        </form>
      </div>

      {/* Right: DB status pill, notifications, theme toggle, avatar dropdown */}
      <div className="flex items-center gap-2.5 shrink-0">
        <button
          type="button"
          onClick={() => navigate('/system/database')}
          className={`hidden sm:inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full text-[11px] font-semibold border transition-colors cursor-pointer ${
            dbStatus === 'connected'
              ? 'bg-[var(--success-bg)] text-[var(--success-text)] border-[var(--success-border)]'
              : dbStatus === 'error'
              ? 'bg-[var(--danger-bg)] text-[var(--danger-text)] border-[var(--danger-border)]'
              : 'bg-[var(--bg-muted)] text-[var(--text-secondary)] border-[var(--border-main)]'
          }`}
          title="View Database Health"
        >
          <span
            className={`h-2 w-2 rounded-full ${
              dbStatus === 'connected'
                ? 'bg-emerald-500'
                : dbStatus === 'error'
                ? 'bg-rose-500'
                : 'bg-amber-400 animate-pulse'
            }`}
          />
          <Database className="h-3.5 w-3.5 hidden md:inline" />
          <span>
            {dbStatus === 'connected'
              ? 'Database: Connected'
              : dbStatus === 'error'
              ? 'Database: Disconnected'
              : 'Database: Checking...'}
          </span>
        </button>

        <button
          type="button"
          onClick={() => navigate('/notifications')}
          className="relative h-9 w-9 rounded-full bg-[var(--bg-muted)] hover:bg-[var(--bg-hover)] text-[var(--text-primary)] flex items-center justify-center transition-colors cursor-pointer"
          aria-label="Notifications"
        >
          <Bell className="h-4 w-4" />
        </button>

        <button
          type="button"
          onClick={toggleTheme}
          className="h-9 w-9 rounded-full bg-[var(--bg-muted)] hover:bg-[var(--bg-hover)] text-[var(--text-primary)] flex items-center justify-center transition-colors cursor-pointer"
          aria-label="Toggle theme"
        >
          {isDark ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
        </button>

        <div className="h-6 w-px bg-[var(--border-main)] hidden sm:block" />

        <div className="relative">
          <button
            type="button"
            onClick={() => setMenuOpen((v) => !v)}
            className="flex items-center gap-1.5 cursor-pointer"
          >
            <div className="h-9 w-9 rounded-full bg-gradient-to-tr from-[#5633C8] to-[#8B5CF6] text-white text-xs font-bold flex items-center justify-center shadow-sm">
              {initial}
            </div>
            <ChevronDown className="h-3.5 w-3.5 text-[var(--text-muted)]" />
          </button>

          {menuOpen && (
            <div className="absolute right-0 mt-2 w-52 rounded-2xl bg-[var(--bg-card)] border border-[var(--border-main)] shadow-lg p-2 z-50">
              <div className="px-3 py-2 border-b border-[var(--border-light)] mb-1">
                <p className="text-xs font-semibold text-[var(--text-primary)] truncate">
                  {admin?.fullName || 'Super Admin'}
                </p>
                <p className="text-[11px] text-[var(--text-muted)] truncate">{admin?.email}</p>
              </div>
              <button
                type="button"
                onClick={logout}
                className="w-full flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-medium text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/30 cursor-pointer"
              >
                <LogOut className="h-3.5 w-3.5" />
                Sign Out
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}
