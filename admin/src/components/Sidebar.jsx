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
  Sliders,
  Sparkles,
  LogOut,
  ChevronRight,
  ChevronDown,
  ChevronsLeft,
  ChevronsRight,
  Search,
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
    icon: SettingsIcon,
    children: [
      { to: '/settings', label: 'General Settings', icon: SettingsIcon },
      { to: '/admin/navbar-settings', label: 'Navbar Management', icon: Sliders },
      { to: '/admin/festival-settings', label: 'Festival Animations', icon: Sparkles },
    ],
  },
];

export default function Sidebar({ isOpen, onClose, collapsed = false, onToggleCollapse }) {
  const { admin, logout } = useAuth();
  const [query, setQuery] = useState('');
  const [hoveredGroup, setHoveredGroup] = useState(null);
  const [expanded, setExpanded] = useState({
    users: false,
    messages: false,
    moderation: false,
    settings: false,
  });

  const toggleGroup = (id) => {
    if (collapsed) {
      onToggleCollapse?.();
      setExpanded((prev) => ({ ...prev, [id]: true }));
      return;
    }
    setExpanded((prev) => ({ ...prev, [id]: !prev[id] }));
  };

  const q = query.trim().toLowerCase();
  const filteredNav = !q
    ? navItems
    : navItems
        .map((item) => {
          if (!item.children) {
            return item.label.toLowerCase().includes(q) ? item : null;
          }
          const matchingChildren = item.children.filter((c) =>
            c.label.toLowerCase().includes(q)
          );
          if (item.label.toLowerCase().includes(q)) return item;
          if (matchingChildren.length > 0) return { ...item, children: matchingChildren };
          return null;
        })
        .filter(Boolean);

  return (
    <>
      {isOpen && (
        <div
          className="fixed inset-0 bg-slate-950/60 backdrop-blur-xs z-40 lg:hidden"
          onClick={onClose}
        />
      )}

      <aside
        className={`fixed top-0 bottom-0 left-0 z-50 bg-[#1D1044] border-r border-white/10 text-white flex flex-col justify-between transition-all duration-200 ease-in-out lg:translate-x-0 ${
          collapsed ? 'w-20' : 'w-64'
        } ${isOpen ? 'translate-x-0' : '-translate-x-full'}`}
      >
        {/* Floating circular collapse/expand button on right edge (desktop) */}
        <button
          type="button"
          onClick={onToggleCollapse}
          className="hidden lg:flex absolute -right-3.5 top-20 z-50 h-7 w-7 rounded-full bg-white text-[#5633C8] border-2 border-[#7047EB] shadow-md items-center justify-center hover:scale-105 transition-transform cursor-pointer"
          title={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
        >
          {collapsed ? (
            <ChevronsRight className="h-4 w-4" />
          ) : (
            <ChevronsLeft className="h-4 w-4" />
          )}
        </button>

        <div className="flex flex-col min-h-0 flex-1">
          {/* Centered Chattrix Brand Header */}
          <div className="relative p-4 shrink-0 border-b border-white/10">
            <div className="flex flex-col items-center text-center">
              <img
                src="/chattrix_logo_light.jpg"
                alt="Chattrix"
                className={`rounded-2xl object-cover shadow-md shadow-purple-900/40 shrink-0 transition-all duration-200 ${
                  collapsed ? 'h-10 w-10' : 'h-12 w-12'
                }`}
              />
              {!collapsed && (
                <>
                  <span className="mt-2 text-lg font-extrabold tracking-tight leading-none">
                    <span className="text-white">Chattr</span>
                    <span className="text-[#A78BFA]">ix</span>
                  </span>
                  <span className="mt-1 text-[13px] leading-snug text-purple-200/80 font-medium">
                    Connect. Chat. Stay Close.
                  </span>
                </>
              )}
            </div>

            <button
              onClick={onClose}
              className="lg:hidden absolute top-3 right-3 p-1.5 text-purple-200 hover:text-white rounded-lg"
              aria-label="Close sidebar"
            >
              <X className="h-5 w-5" />
            </button>
          </div>

          {/* Search pages inside sidebar */}
          <div className="px-3 pt-3 shrink-0">
            {collapsed ? (
              <button
                type="button"
                onClick={onToggleCollapse}
                title="Search pages..."
                className="w-full h-10 rounded-xl bg-white/10 hover:bg-white/15 flex items-center justify-center text-purple-200 transition-colors cursor-pointer"
              >
                <Search className="h-4 w-4" />
              </button>
            ) : (
              <div className="relative">
                <Search className="h-3.5 w-3.5 text-purple-200/70 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="text"
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                  placeholder="Search pages..."
                  className="w-full h-9 pl-9 pr-3 rounded-xl bg-white/10 border border-white/10 focus:border-[#8050F5] focus:outline-none text-xs text-white placeholder:text-purple-200/60"
                />
              </div>
            )}
          </div>

          {/* Clean 6-Item Navigation */}
          <nav className={`p-3 space-y-1 flex-1 ${collapsed ? 'overflow-visible' : 'overflow-y-auto'}`}>
            {filteredNav.map((item) => {
              const Icon = item.icon;

              if (!item.children) {
                return (
                  <div key={item.id} className="relative group/item">
                    <NavLink
                      to={item.to}
                      end={item.end}
                      onClick={() => {
                        if (window.innerWidth < 1024) onClose();
                      }}
                      className={({ isActive }) =>
                        `group flex items-center ${
                          collapsed ? 'justify-center px-0' : 'px-3.5'
                        } py-2.5 rounded-xl text-sm font-medium transition-all duration-150 ${
                          isActive
                            ? 'bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] text-white font-semibold shadow-md shadow-purple-950/50'
                            : 'text-purple-100/80 hover:text-white hover:bg-white/10'
                        }`
                      }
                    >
                      <Icon className="h-4.5 w-4.5 shrink-0" />
                      {!collapsed && <span className="ml-3 truncate">{item.label}</span>}
                    </NavLink>
                    {collapsed && (
                      <div className="pointer-events-none opacity-0 group-hover/item:opacity-100 transition-opacity duration-150 hidden lg:block absolute left-full top-1/2 -translate-y-1/2 ml-3 z-[60] whitespace-nowrap px-3 py-1.5 rounded-lg bg-[#2A1163] border border-white/15 text-xs font-semibold text-white shadow-xl">
                        {item.label}
                      </div>
                    )}
                  </div>
                );
              }

              const isHovered = hoveredGroup === item.id;
              const isExpanded = !collapsed && (!!q || !!expanded[item.id] || isHovered);
              return (
                <div
                  key={item.id}
                  className="relative space-y-1"
                  onMouseEnter={() => setHoveredGroup(item.id)}
                  onMouseLeave={() => setHoveredGroup((curr) => (curr === item.id ? null : curr))}
                >
                  <button
                    type="button"
                    onClick={() => toggleGroup(item.id)}
                    className={`w-full flex items-center ${
                      collapsed ? 'justify-center px-0' : 'justify-between px-3.5'
                    } py-2.5 rounded-xl text-sm font-medium transition-all duration-150 cursor-pointer ${
                      isHovered
                        ? 'bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] text-white font-semibold shadow-md shadow-purple-950/50'
                        : 'text-purple-100/85 hover:text-white hover:bg-white/10'
                    }`}
                  >
                    <div className="flex items-center min-w-0">
                      <Icon className={`h-4.5 w-4.5 shrink-0 ${isHovered ? 'text-white' : 'text-purple-200/80'}`} />
                      {!collapsed && <span className="ml-3 truncate">{item.label}</span>}
                    </div>
                    {!collapsed &&
                      (isExpanded ? (
                        <ChevronDown className="h-4 w-4 opacity-80" />
                      ) : (
                        <ChevronRight className="h-4 w-4 opacity-70" />
                      ))}
                  </button>

                  {/* Collapsed Mode Floating Submenu Flyout */}
                  {collapsed && isHovered && (
                    <div className="hidden lg:block absolute left-full top-0 pl-2.5 z-[60]">
                      <div className="w-52 rounded-2xl bg-[#1D1044] border border-white/15 shadow-2xl p-2 space-y-0.5">
                        <div className="px-3 py-1.5 text-[11px] font-bold uppercase tracking-wider text-purple-200/70 border-b border-white/10 mb-1">
                          {item.label}
                        </div>
                        {item.children.map((child) => {
                          const ChildIcon = child.icon;
                          return (
                            <NavLink
                              key={child.to}
                              to={child.to}
                              end
                              onClick={() => setHoveredGroup(null)}
                              className={({ isActive }) =>
                                `flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-medium transition-all duration-150 ${
                                  isActive
                                    ? 'bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] text-white font-semibold shadow-sm'
                                    : 'text-purple-100/80 hover:text-white hover:bg-white/10'
                                }`
                              }
                            >
                              <ChildIcon className="h-4 w-4 shrink-0" />
                              <span className="truncate">{child.label}</span>
                            </NavLink>
                          );
                        })}
                      </div>
                    </div>
                  )}

                  {isExpanded && (
                    <div className="pl-4 space-y-0.5">
                      {item.children.map((child) => {
                        const ChildIcon = child.icon;
                        return (
                          <NavLink
                            key={child.to}
                            to={child.to}
                            end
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

          <div
            className={`px-3 pt-1 pb-4 bg-[#2A1163] flex items-center ${
              collapsed ? 'justify-center' : 'justify-between gap-2'
            }`}
          >
            <div className="flex items-center gap-3 min-w-0">
              <div className="relative shrink-0" title={collapsed ? 'Super Admin' : undefined}>
                <div className="h-10 w-10 rounded-xl bg-gradient-to-tr from-[#6334E3] to-[#9366FF] flex items-center justify-center shadow-md shadow-purple-950/60">
                  <Crown className="h-5 w-5 text-white" />
                </div>
                <span className="absolute -bottom-0.5 -right-0.5 h-3 w-3 rounded-full bg-emerald-400 border-2 border-[#2A1163]" />
              </div>
              {!collapsed && (
                <div className="min-w-0">
                  <p className="text-xs font-bold text-white truncate">Super Admin</p>
                  <p className="text-[11px] text-purple-200/75 truncate">
                    {admin?.fullName || admin?.email || 'Administrator'}
                  </p>
                </div>
              )}
            </div>

            {!collapsed && (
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
            )}
          </div>
        </div>
      </aside>
    </>
  );
}
