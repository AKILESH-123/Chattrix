import React, { useState } from 'react';
import { NavLink } from 'react-router-dom';
import {
  LayoutDashboard,
  BarChart3,
  Activity,
  Users,
  UserPlus,
  BadgeCheck,
  UserX,
  MessageSquare,
  MessagesSquare,
  PhoneCall,
  Video,
  History,
  Image,
  FileText,
  HardDrive,
  ShieldAlert,
  ShieldCheck,
  Ban,
  Bell,
  Megaphone,
  LifeBuoy,
  UserCog,
  KeyRound,
  ScrollText,
  Server,
  Database,
  Radio,
  AlertTriangle,
  Settings as SettingsIcon,
  Lock,
  Info,
  LogOut,
  ChevronRight,
  ChevronDown,
  X,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import Avatar from './Avatar';

const navGroups = [
  {
    id: 'main',
    title: 'MAIN DASHBOARD',
    items: [
      { to: '/', label: 'Overview Dashboard', icon: LayoutDashboard, end: true },
      { to: '/analytics', label: 'Analytics & Insights', icon: BarChart3 },
      { to: '/live-activity', label: 'Live Activity', icon: Activity },
    ],
  },
  {
    id: 'users',
    title: 'USER MANAGEMENT',
    items: [
      { to: '/users', label: 'All Users', icon: Users },
      { to: '/users/new', label: 'New Registrations', icon: UserPlus },
      { to: '/users/verified', label: 'Verified Users', icon: BadgeCheck },
      { to: '/users/suspended', label: 'Suspended Users', icon: UserX },
    ],
  },
  {
    id: 'comm',
    title: 'COMMUNICATION',
    items: [
      { to: '/conversations', label: 'Conversations', icon: MessagesSquare },
      { to: '/messages/analytics', label: 'Message Analytics', icon: BarChart3 },
      { to: '/calls', label: 'Calls & History', icon: PhoneCall },
      { to: '/calls/video', label: 'Video Calls', icon: Video },
    ],
  },
  {
    id: 'media',
    title: 'CONTENT & MEDIA',
    items: [
      { to: '/media/images', label: 'Image Management', icon: Image },
      { to: '/media/files', label: 'File Management', icon: FileText },
      { to: '/media/storage', label: 'Storage Analytics', icon: HardDrive },
    ],
  },
  {
    id: 'moderation',
    title: 'TRUST & MODERATION',
    items: [
      { to: '/reports', label: 'User Reports', icon: ShieldAlert },
      { to: '/moderation', label: 'Moderation Center', icon: ShieldCheck },
      { to: '/moderation/blocked', label: 'Blocked Accounts', icon: Ban },
    ],
  },
  {
    id: 'notify',
    title: 'NOTIFICATIONS & SUPPORT',
    items: [
      { to: '/notifications', label: 'Notification Center', icon: Bell },
      { to: '/announcements', label: 'Announcements', icon: Megaphone },
      { to: '/support', label: 'Support Tickets', icon: LifeBuoy },
    ],
  },
  {
    id: 'admin',
    title: 'ADMINISTRATION',
    items: [
      { to: '/administrators', label: 'Admin Users', icon: UserCog },
      { to: '/roles', label: 'Roles & Permissions', icon: KeyRound },
      { to: '/audit-logs', label: 'Audit Logs', icon: ScrollText },
    ],
  },
  {
    id: 'system',
    title: 'SYSTEM MANAGEMENT',
    items: [
      { to: '/system/server', label: 'Server Monitoring', icon: Server },
      { to: '/system/database', label: 'Database Health', icon: Database },
      { to: '/system/socket', label: 'Socket.IO Monitor', icon: Radio },
      { to: '/system/errors', label: 'Error Logs', icon: AlertTriangle },
    ],
  },
  {
    id: 'config',
    title: 'CONFIGURATION',
    items: [
      { to: '/settings', label: 'General Settings', icon: SettingsIcon },
      { to: '/settings/security', label: 'Security Settings', icon: Lock },
      { to: '/settings/about', label: 'Application Info', icon: Info },
    ],
  },
];

export default function Sidebar({ isOpen, onClose }) {
  const { admin, logout } = useAuth();
  const [expanded, setExpanded] = useState(() => ({
    main: true,
    users: true,
    comm: true,
    moderation: true,
    config: true,
  }));

  const toggleGroup = (id) => {
    setExpanded((prev) => ({ ...prev, [id]: !prev[id] }));
  };

  return (
    <>
      {isOpen && (
        <div
          className="fixed inset-0 bg-slate-950/60 backdrop-blur-xs z-40 lg:hidden"
          onClick={onClose}
        />
      )}

      <aside
        className={`fixed top-0 bottom-0 left-0 z-50 w-64 bg-[var(--bg-sidebar)] border-r border-[var(--border-main)] flex flex-col justify-between transition-transform duration-200 ease-in-out lg:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="flex flex-col min-h-0 flex-1">
          {/* Logo Header */}
          <div className="h-16 px-5 shrink-0 flex items-center justify-between border-b border-[var(--border-main)]">
            <div className="flex items-center gap-3">
              <div className="h-9 w-9 rounded-xl bg-gradient-to-tr from-[#5633C8] to-[#7047EB] flex items-center justify-center shadow-md shadow-purple-600/25">
                <MessageSquare className="h-4.5 w-4.5 text-white" />
              </div>
              <div>
                <span className="font-bold text-base tracking-tight text-[var(--text-primary)]">
                  CHATTRIX
                </span>
                <span className="text-[10px] block font-semibold text-[var(--brand-primary)] uppercase tracking-wider -mt-1">
                  Command Center 2.0
                </span>
              </div>
            </div>

            <button
              onClick={onClose}
              className="lg:hidden p-1.5 text-[var(--text-muted)] hover:text-[var(--text-primary)] rounded-lg"
              aria-label="Close sidebar"
            >
              <X className="h-5 w-5" />
            </button>
          </div>

          {/* Expandable Navigation Groups */}
          <nav className="p-3 space-y-2 overflow-y-auto flex-1">
            {navGroups.map((group) => {
              const isExpanded = !!expanded[group.id];
              return (
                <div key={group.id} className="space-y-0.5">
                  <button
                    type="button"
                    onClick={() => toggleGroup(group.id)}
                    className="w-full flex items-center justify-between px-3 py-1.5 text-[10.5px] font-semibold tracking-wider text-[var(--text-muted)] hover:text-[var(--text-primary)] uppercase transition-colors cursor-pointer"
                  >
                    <span>{group.title}</span>
                    {isExpanded ? (
                      <ChevronDown className="h-3.5 w-3.5 opacity-70" />
                    ) : (
                      <ChevronRight className="h-3.5 w-3.5 opacity-70" />
                    )}
                  </button>

                  {isExpanded && (
                    <div className="space-y-0.5">
                      {group.items.map((item) => {
                        const Icon = item.icon;
                        return (
                          <NavLink
                            key={item.to}
                            to={item.to}
                            end={item.end}
                            onClick={() => {
                              if (window.innerWidth < 1024) onClose();
                            }}
                            className={({ isActive }) =>
                              `group flex items-center justify-between px-3 py-2 rounded-xl text-xs font-medium transition-all duration-150 ${
                                isActive
                                  ? 'bg-[var(--brand-light)] text-[var(--brand-primary)] font-semibold border border-[var(--brand-border)] shadow-xs'
                                  : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-hover)]'
                              }`
                            }
                          >
                            {({ isActive }) => (
                              <>
                                <div className="flex items-center gap-2.5 min-w-0">
                                  <Icon
                                    className={`h-4 w-4 shrink-0 transition-colors ${
                                      isActive
                                        ? 'text-[var(--brand-primary)]'
                                        : 'text-[var(--text-muted)] group-hover:text-[var(--text-primary)]'
                                    }`}
                                  />
                                  <span className="truncate">{item.label}</span>
                                </div>
                                {isActive && (
                                  <ChevronRight className="h-3.5 w-3.5 shrink-0 text-[var(--brand-primary)] opacity-70" />
                                )}
                              </>
                            )}
                          </NavLink>
                        );
                      })}
                    </div>
                  )}
                </div>
              );
            })}
          </nav>
        </div>

        {/* Admin Profile Footer */}
        <div className="p-4 shrink-0 border-t border-[var(--border-main)] bg-[var(--bg-muted)]/50">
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
