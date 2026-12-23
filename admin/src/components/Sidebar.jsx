import React, { useState } from 'react';
import { NavLink } from 'react-router-dom';
import {
  LayoutDashboard,
  Users,
  UserPlus,
  BadgeCheck,
  UserX,
  MessageSquare,
  MessagesSquare,
  PhoneCall,
  Video,
  BarChart3,
  ShieldAlert,
  ShieldCheck,
  Settings as SettingsIcon,
  LogOut,
  ChevronRight,
  ChevronDown,
  X,
  Crown,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

const navItems = [
  {
    id: 'overview',
    label: 'Overview',
    to: '/',
    end: true,
    icon: LayoutDashboard,
  },
  {
    id: 'users',
    label: 'Users',
    icon: Users,
    children: [
      { to: '/users', label: 'All Users', icon: Users },
      { to: '/users/new', label: 'New Registrations', icon: UserPlus },
      { to: '/users/verified', label: 'Verified Users', icon: BadgeCheck },
      { to: '/users/suspended', label: 'Suspended Users', icon: UserX },
    ],
  },
  {
    id: 'messages',
    label: 'Messages',
    icon: MessageSquare,
    children: [
      { to: '/conversations', label: 'Conversations', icon: MessagesSquare },
      { to: '/calls', label: 'Calls & History', icon: PhoneCall },
      { to: '/calls/video', label: 'Video Calls', icon: Video },
    ],
  },
  {
    id: 'analytics',
    label: 'Analytics',
    to: '/analytics',
    icon: BarChart3,
  },
  {
    id: 'moderation',
    label: 'Moderation',
    icon: ShieldAlert,
    children: [
      { to: '/reports', label: 'User Reports', icon: ShieldAlert },
      { to: '/moderation', label: 'Content Moderation', icon: ShieldCheck },
    ],
  },
  {
    id: 'settings',
    label: 'Settings',
    to: '/settings',
    icon: SettingsIcon,
  },
];

export default function Sidebar({ isOpen, onClose }) {
  const { admin, logout } = useAuth();
  const [expanded, setExpanded] = useState({
    users: true,
    messages: true,
    moderation: false,
  });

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
        className={`fixed top-0 bottom-0 left-0 z-50 w-64 bg-[#1D1044] border-r border-white/10 text-white flex flex-col justify-between transition-transform duration-200 ease-in-out lg:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="flex flex-col min-h-0 flex-1">
          {/* Centered Chattrix Brand Header */}
          <div className="relative p-4 shrink-0 border-b border-white/10">
            <div className="flex flex-col items-center text-center">
              <img
                src="/chattrix_logo_light.jpg"
                alt="Chattrix"
                className="h-12 w-12 rounded-2xl object-cover shadow-md shadow-purple-900/40 shrink-0"
              />
              <span className="mt-2 text-lg font-extrabold tracking-tight leading-none">
                <span className="text-white">Chattr</span>
                <span className="text-[#A78BFA]">ix</span>
              </span>
              <span className="mt-1 text-[13px] leading-snug text-purple-200/80 font-medium">
                Connect. Chat. Stay Close.
              </span>
            </div>

            <button
              onClick={onClose}
              className="lg:hidden absolute top-3 right-3 p-1.5 text-purple-200 hover:text-white rounded-lg"
              aria-label="Close sidebar"
            >
              <X className="h-5 w-5" />
            </button>
          </div>

          {/* Clean 6-Item Navigation */}
          <nav className="p-3 space-y-1 overflow-y-auto flex-1">
            {navItems.map((item) => {
              const Icon = item.icon;

              if (!item.children) {
                return (
                  <NavLink
                    key={item.id}
                    to={item.to}
                    end={item.end}
                    onClick={() => {
                      if (window.innerWidth < 1024) onClose();
                    }}
                    className={({ isActive }) =>
                      `group flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium transition-all duration-150 ${
                        isActive
                          ? 'bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] text-white font-semibold shadow-md shadow-purple-950/50'
                          : 'text-purple-100/80 hover:text-white hover:bg-white/10'
                      }`
                    }
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <Icon className="h-4.5 w-4.5 shrink-0" />
                      <span className="truncate">{item.label}</span>
                    </div>
                  </NavLink>
                );
              }

              const isExpanded = !!expanded[item.id];
              return (
                <div key={item.id} className="space-y-1">
                  <button
                    type="button"
                    onClick={() => toggleGroup(item.id)}
                    className="w-full flex items-center justify-between px-3.5 py-2.5 rounded-xl text-sm font-medium text-purple-100/85 hover:text-white hover:bg-white/10 transition-colors cursor-pointer"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <Icon className="h-4.5 w-4.5 shrink-0 text-purple-200/80" />
                      <span className="truncate">{item.label}</span>
                    </div>
                    {isExpanded ? (
                      <ChevronDown className="h-4 w-4 opacity-70" />
                    ) : (
                      <ChevronRight className="h-4 w-4 opacity-70" />
                    )}
                  </button>

                  {isExpanded && (
                    <div className="pl-4 space-y-0.5">
                      {item.children.map((child) => {
                        const ChildIcon = child.icon;
                        return (
                          <NavLink
                            key={child.to}
                            to={child.to}
                            onClick={() => {
                              if (window.innerWidth < 1024) onClose();
                            }}
                            className={({ isActive }) =>
                              `group flex items-center gap-2.5 px-3.5 py-2 rounded-xl text-xs font-medium transition-all duration-150 ${
                                isActive
                                  ? 'bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] text-white font-semibold shadow-sm'
                                  : 'text-purple-200/75 hover:text-white hover:bg-white/10'
                              }`
                            }
                          >
                            <ChildIcon className="h-4 w-4 shrink-0" />
                            <span className="truncate">{child.label}</span>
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

        {/* Flowing purple wave + Super Admin Footer */}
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

          <div className="px-4 pt-1 pb-4 bg-[#2A1163] flex items-center justify-between gap-2">
            <div className="flex items-center gap-3 min-w-0">
              <div className="relative shrink-0">
                <div className="h-10 w-10 rounded-xl bg-gradient-to-tr from-[#6334E3] to-[#9366FF] flex items-center justify-center shadow-md shadow-purple-950/60">
                  <Crown className="h-5 w-5 text-white" />
                </div>
                <span className="absolute -bottom-0.5 -right-0.5 h-3 w-3 rounded-full bg-emerald-400 border-2 border-[#2A1163]" />
              </div>
              <div className="min-w-0">
                <p className="text-xs font-bold text-white truncate">Super Admin</p>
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
