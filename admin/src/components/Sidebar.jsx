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
  Crown,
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
        className={`fixed top-0 bottom-0 left-0 z-50 w-64 bg-gradient-to-b from-[#1A0B3D] via-[#220F52] to-[#160836] border-r border-white/10 text-white flex flex-col justify-between transition-transform duration-200 ease-in-out lg:translate-x-0 ${isOpen ? 'translate-x-0' : '-translate-x-full'
          }`}
      >
        <div className="flex flex-col min-h-0 flex-1">
          {/* Logo Header */}
          <div className="h-16 px-5 shrink-0 flex items-center justify-between border-b border-white/10">
            <div className="flex items-center gap-3">
              <div className="h-9 w-9 rounded-xl bg-gradient-to-tr from-[#5633C8] to-[#7047EB] flex items-center justify-center shadow-md shadow-purple-600/25">
                <MessageSquare className="h-4.5 w-4.5 text-white" />
              </div>
              <div>
                <span className="font-bold text-base tracking-tight text-white">
                  CHATTRIX
                </span>
                <span className="text-[10px] block font-semibold text-purple-200/80 uppercase tracking-wider -mt-1">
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
                    className="w-full flex items-center justify-between px-3 py-1.5 text-[10.5px] font-semibold tracking-wider text-purple-200/60 hover:text-white uppercase transition-colors cursor-pointer"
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
                              `group flex items-center justify-between px-3 py-2 rounded-xl text-xs font-medium transition-all duration-150 ${isActive
                                ? 'bg-gradient-to-r from-[#7047EB] to-[#8B5CF6] text-white font-semibold shadow-md shadow-purple-950/50'
                                : 'text-purple-100/80 hover:text-white hover:bg-white/10'
                              }`
                            }
                          >
                            {({ isActive }) => (
                              <>
                                <div className="flex items-center gap-2.5 min-w-0">
                                  <Icon
                                    className={`h-4 w-4 shrink-0 transition-colors ${isActive
                                      ? 'text-white'
                                      : 'text-purple-200/70 group-hover:text-white'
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

        {/* Flowing purple wave above profile footer matching reference */}
        <div className="relative shrink-0 overflow-hidden">
          <svg
            viewBox="0 0 256 36"
            preserveAspectRatio="none"
            className="w-full h-9 block -mb-px"
          >
            <path
              d="M0,18 C50,34 110,4 175,18 C215,26 240,14 256,8 L256,36 L0,36 Z"
              fill="#2B1266"
              fillOpacity="0.65"
            />
            <path
              d="M0,24 C65,38 135,10 200,22 C228,27 244,20 256,16 L256,36 L0,36 Z"
              fill="#2A1163"
            />
          </svg>

          {/* Admin Profile Footer matching reference */}
          <div className="px-4 pt-1 pb-4 bg-[#2A1163] flex items-center justify-between gap-2">
          <div className="flex items-center gap-3 min-w-0">
            <div className="relative shrink-0">
              <div className="h-10 w-10 rounded-xl bg-gradient-to-tr from-[#6334E3] to-[#9366FF] flex items-center justify-center shadow-md shadow-purple-950/60">
                <Crown className="h-5 w-5 text-white" />
              </div>
              <span className="absolute -bottom-0.5 -right-0.5 h-3 w-3 rounded-full bg-emerald-400 border-2 border-[#160836]" />
            </div>
            <div className="min-w-0">
              <p className="text-xs font-bold text-white truncate">
                Super Admin
              </p>
              <p className="text-[11px] text-purple-200/75 truncate">
                {admin?.fullName || admin?.email || 'Administrator'}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-1 shrink-0">
            <NavLink
              to="/settings"
              onClick={() => {
                if (window.innerWidth < 1024) onClose();
              }}
              className="p-1.5 rounded-lg text-purple-200/80 hover:text-white hover:bg-white/10 transition-colors"
              title="Settings"
              aria-label="Settings"
            >
              <SettingsIcon className="h-4 w-4" />
            </NavLink>
            <button
              type="button"
              onClick={logout}
              className="p-1.5 rounded-lg text-purple-200/80 hover:text-rose-300 hover:bg-rose-500/20 transition-colors cursor-pointer"
              title="Sign Out"
              aria-label="Sign Out"
            >
              <LogOut className="h-4 w-4" />
            </button>
          </div>
        </div>
        </div>
      </aside>
    </>
  );
}
