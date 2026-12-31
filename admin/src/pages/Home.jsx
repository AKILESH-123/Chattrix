import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import {
  Home as HomeIcon,
  LayoutGrid,
  Image as ImageIcon,
  Info,
  Mail,
  Shield,
  ArrowRight,
  Rocket,
  Play,
  Users,
  Zap,
  ShieldCheck,
  MessageSquare,
  Video,
  Sparkles,
  PhoneOff,
  Mic,
  Volume2,
  Sun,
  Moon,
  Send,
  Star,
} from 'lucide-react';
import { useTheme } from '../context/ThemeContext';

const FEATURES = [
  {
    icon: MessageSquare,
    title: 'Real-Time Messaging',
    desc: 'Instant and secure chats',
    color: 'from-[#7C3AED] to-[#5B21B6]',
  },
  {
    icon: Video,
    title: 'Voice & Video Calls',
    desc: 'High-quality calls',
    color: 'from-[#6366F1] to-[#7C3AED]',
  },
  {
    icon: Users,
    title: 'Groups & Communities',
    desc: 'Connect with everyone',
    color: 'from-[#8B5CF6] to-[#A855F7]',
  },
  {
    icon: ShieldCheck,
    title: 'Bank-Level Security',
    desc: 'Your data, our priority',
    color: 'from-[#5B21B6] to-[#7C3AED]',
  },
];

export default function Home() {
  const { isDark, toggleTheme } = useTheme();
  const [activeNav, setActiveNav] = useState('Home');

  const navLinks = [
    { label: 'Home', icon: HomeIcon, href: '#top' },
    { label: 'Features', icon: LayoutGrid, href: '#features' },
    { label: 'Screenshots', icon: ImageIcon, href: '#showcase' },
    { label: 'About', icon: Info, href: '#why' },
    { label: 'Contact', icon: Mail, href: '#cta' },
  ];

  return (
    <div
      id="top"
      className="min-h-screen bg-[#F6F3FF] dark:bg-[#100C1E] text-[#17122B] dark:text-white overflow-x-hidden transition-colors"
    >
      {/* Top Navbar */}
      <header className="sticky top-0 z-40 backdrop-blur-md bg-[#F6F3FF]/80 dark:bg-[#100C1E]/80 border-b border-purple-200/40 dark:border-white/10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-18 flex items-center justify-between gap-4">
          {/* Brand */}
          <Link to="/home" className="flex items-center gap-2.5 shrink-0">
            <img
              src="/chattrix_logo_light.jpg"
              alt="Chattrix"
              className="h-9 w-9 rounded-xl object-cover shadow-md shadow-purple-500/20"
            />
            <span className="text-xl font-black tracking-tight">
              <span className="text-[#17122B] dark:text-white">Chat</span>
              <span className="text-[#7047EB]">trix</span>
            </span>
          </Link>

          {/* Center Pill Navigation */}
          <nav className="hidden md:flex items-center gap-1 p-1.5 rounded-full bg-white/90 dark:bg-[#1B1530] border border-purple-100 dark:border-white/10 shadow-sm">
            {navLinks.map((n) => {
              const Icon = n.icon;
              const active = activeNav === n.label;
              return (
                <a
                  key={n.label}
                  href={n.href}
                  onClick={() => setActiveNav(n.label)}
                  className={`inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full text-xs font-semibold transition-all ${
                    active
                      ? 'bg-[#7047EB] text-white shadow-sm'
                      : 'text-[#524B68] dark:text-purple-100/80 hover:text-[#7047EB]'
                  }`}
                >
                  <Icon className="h-3.5 w-3.5" />
                  {n.label}
                </a>
              );
            })}
          </nav>

          {/* Right Controls */}
          <div className="flex items-center gap-2.5 shrink-0">
            <button
              type="button"
              onClick={toggleTheme}
              className="p-2 rounded-full bg-white dark:bg-[#1B1530] border border-purple-100 dark:border-white/10 text-[#5B32D6] dark:text-yellow-300 shadow-sm cursor-pointer"
              aria-label="Toggle theme"
            >
              {isDark ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </button>
            <Link
              to="/login"
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-full bg-[#24105F] hover:bg-[#341882] text-white text-xs font-bold shadow-md shadow-purple-900/20 transition-colors"
            >
              <Shield className="h-3.5 w-3.5" />
              Admin Login
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section id="showcase" className="relative pt-10 pb-14 lg:pt-14 lg:pb-16">
        {/* Decorative purple gradient wave behind right phones */}
        <div className="pointer-events-none absolute -top-10 right-0 w-[55%] h-[520px] rounded-bl-[140px] bg-gradient-to-br from-[#9D7BFF]/35 via-[#7047EB]/60 to-[#4C1D95]/85 blur-2xl opacity-75 dark:opacity-45" />

        <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-10 items-center">
          {/* Left Hero Copy */}
          <div className="lg:col-span-6 space-y-6">
            <span className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white dark:bg-[#1E1736] border border-purple-200/70 dark:border-white/10 text-[#5B32D6] dark:text-purple-200 text-xs font-bold shadow-xs">
              <Sparkles className="h-3.5 w-3.5 text-[#F59E0B]" />
              Next-Gen Communication Platform
            </span>

            <h1 className="text-4xl sm:text-5xl lg:text-6xl font-black tracking-tight leading-[1.06]">
              Connect, Chat, Call
              <br />
              with{' '}
              <span className="text-[#17122B] dark:text-white">Chat</span>
              <span className="bg-gradient-to-r from-[#7047EB] via-[#8B5CF6] to-[#6366F1] bg-clip-text text-transparent">
                trix
              </span>
            </h1>

            <p className="text-sm sm:text-base text-[#5C5573] dark:text-purple-100/75 max-w-lg leading-relaxed">
              A modern, secure and feature-rich chat application with real-time
              messaging, voice &amp; video calls, festival animations, and more.
              Stay connected always!
            </p>

            {/* CTA Buttons */}
            <div className="flex flex-wrap items-center gap-3">
              <Link
                to="/login"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] hover:opacity-95 text-white text-sm font-bold shadow-lg shadow-purple-600/30 transition-all"
              >
                <Rocket className="h-4 w-4" />
                Get Started Free
                <ArrowRight className="h-4 w-4" />
              </Link>
              <a
                href="#features"
                className="inline-flex items-center gap-2 px-6 py-3 rounded-full bg-white dark:bg-[#1B1530] border border-purple-200/70 dark:border-white/15 text-[#17122B] dark:text-white text-sm font-bold shadow-sm hover:border-[#7047EB] transition-colors"
              >
                <Play className="h-3.5 w-3.5 fill-current text-[#7047EB]" />
                Watch Demo
              </a>
            </div>

            {/* Trust Stats */}
            <div className="flex flex-wrap items-center gap-6 pt-3">
              <div className="flex items-center gap-2.5">
                <div className="h-9 w-9 rounded-xl bg-[#EFEAFF] dark:bg-purple-950/60 text-[#7047EB] flex items-center justify-center">
                  <Users className="h-4.5 w-4.5" />
                </div>
                <div>
                  <p className="text-sm font-extrabold leading-none">10K+</p>
                  <p className="text-[11px] text-[#6B6575] dark:text-purple-200/70 mt-0.5">Active Users</p>
                </div>
              </div>
              <div className="flex items-center gap-2.5">
                <div className="h-9 w-9 rounded-xl bg-[#EFEAFF] dark:bg-purple-950/60 text-[#7047EB] flex items-center justify-center">
                  <Zap className="h-4.5 w-4.5" />
                </div>
                <div>
                  <p className="text-sm font-extrabold leading-none">99.9%</p>
                  <p className="text-[11px] text-[#6B6575] dark:text-purple-200/70 mt-0.5">Uptime</p>
                </div>
              </div>
              <div className="flex items-center gap-2.5">
                <div className="h-9 w-9 rounded-xl bg-emerald-50 dark:bg-emerald-950/50 text-emerald-600 flex items-center justify-center">
                  <ShieldCheck className="h-4.5 w-4.5" />
                </div>
                <div>
                  <p className="text-sm font-extrabold leading-none">End-to-End</p>
                  <p className="text-[11px] text-[#6B6575] dark:text-purple-200/70 mt-0.5">Encryption</p>
                </div>
              </div>
            </div>
          </div>

          {/* Right Dual-Phone Mockup */}
          <div className="lg:col-span-6 flex items-center justify-center gap-4 sm:gap-6 relative">
            {/* Phone 1: Chats */}
            <div className="w-[215px] sm:w-[240px] rounded-[34px] bg-[#1E1044] p-2 shadow-2xl shadow-purple-900/35 -rotate-3 hover:rotate-0 transition-transform duration-300">
              <div className="rounded-[27px] bg-white overflow-hidden">
                <div className="bg-gradient-to-r from-[#5B21B6] to-[#7C3AED] px-4 py-3 text-white flex items-center justify-between">
                  <span className="text-sm font-extrabold">Chattrix</span>
                  <span className="h-2 w-2 rounded-full bg-emerald-400" />
                </div>
                <div className="p-3 space-y-2.5 text-[#17122B]">
                  {[
                    { name: 'Family Group', msg: 'Happy New Year 2027! 🎉', time: '9:24 AM', color: 'bg-purple-500' },
                    { name: 'Tech Buddies', msg: "Let's build something 🚀", time: '8:50 AM', color: 'bg-indigo-500' },
                    { name: 'College Friends', msg: 'See you tomorrow!', time: '7:45 AM', color: 'bg-amber-500' },
                    { name: 'Gaming Squad', msg: 'Ready for a match?', time: 'Yesterday', color: 'bg-emerald-500' },
                  ].map((c) => (
                    <div key={c.name} className="flex items-center gap-2.5">
                      <div className={`h-8 w-8 rounded-full ${c.color} text-white text-xs font-bold flex items-center justify-center shrink-0`}>
                        {c.name[0]}
                      </div>
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center justify-between gap-1">
                          <p className="text-[11px] font-bold truncate">{c.name}</p>
                          <span className="text-[9px] text-slate-400 shrink-0">{c.time}</span>
                        </div>
                        <p className="text-[10px] text-slate-500 truncate">{c.msg}</p>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>

            {/* Phone 2: Live Call */}
            <div className="hidden sm:block w-[205px] rounded-[34px] bg-[#1E1044] p-2 shadow-2xl shadow-purple-900/40 rotate-3 translate-y-4 hover:rotate-0 transition-transform duration-300">
              <div className="rounded-[27px] bg-gradient-to-b from-[#170F2E] to-[#2B1460] px-4 py-8 text-white flex flex-col items-center gap-4">
                <div className="h-16 w-16 rounded-2xl overflow-hidden shadow-lg shadow-purple-500/40 border border-white/20">
                  <img
                    src="/chattrix_logo_light.jpg"
                    alt="Chattrix"
                    className="h-full w-full object-cover"
                  />
                </div>
                <div className="text-center">
                  <p className="text-xs font-bold">Chattrix Call</p>
                  <p className="text-[10px] text-purple-200/80 mt-0.5">00:12:34</p>
                </div>
                <div className="flex items-center gap-3 pt-4">
                  <span className="h-8 w-8 rounded-full bg-white/15 flex items-center justify-center">
                    <Mic className="h-3.5 w-3.5" />
                  </span>
                  <span className="h-8 w-8 rounded-full bg-white/15 flex items-center justify-center">
                    <Volume2 className="h-3.5 w-3.5" />
                  </span>
                  <span className="h-8 w-8 rounded-full bg-white/15 flex items-center justify-center">
                    <Video className="h-3.5 w-3.5" />
                  </span>
                </div>
                <span className="h-10 w-10 rounded-full bg-rose-500 flex items-center justify-center shadow-lg shadow-rose-600/40 mt-2">
                  <PhoneOff className="h-4 w-4" />
                </span>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 4 Feature Cards Row */}
      <section id="features" className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-8">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {FEATURES.map((f) => {
            const Icon = f.icon;
            return (
              <div
                key={f.title}
                className="group p-4 rounded-2xl bg-white dark:bg-[#1A142D] border border-purple-100 dark:border-white/10 shadow-sm hover:shadow-md hover:border-[#C4B5FD] transition-all flex items-center gap-3.5"
              >
                <div className={`h-12 w-12 rounded-2xl bg-gradient-to-br ${f.color} text-white flex items-center justify-center shadow-md shadow-purple-500/20 shrink-0`}>
                  <Icon className="h-5 w-5" />
                </div>
                <div className="min-w-0 flex-1">
                  <h3 className="text-sm font-extrabold truncate">{f.title}</h3>
                  <p className="text-xs text-[#6B6575] dark:text-purple-200/70 truncate mt-0.5">{f.desc}</p>
                </div>
                <span className="h-7 w-7 rounded-full bg-[#EFEAFF] dark:bg-purple-950/60 text-[#7047EB] flex items-center justify-center shrink-0 group-hover:translate-x-0.5 transition-transform">
                  <ArrowRight className="h-3.5 w-3.5" />
                </span>
              </div>
            );
          })}
        </div>
      </section>

      {/* Bottom 3-Column Bento Row */}
      <section id="why" className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-14">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
          {/* Why Choose Chattrix */}
          <div className="lg:col-span-5 p-6 rounded-3xl bg-gradient-to-br from-white to-[#EFEAFF] dark:from-[#1A142D] dark:to-[#241846] border border-purple-100 dark:border-white/10 shadow-sm flex flex-col justify-between gap-4">
            <div className="space-y-2">
              <div className="inline-flex items-center gap-2 text-[#5B32D6] dark:text-purple-300 font-extrabold text-base">
                <Star className="h-5 w-5 fill-current" />
                Why Choose Chattrix?
              </div>
              <p className="text-xs sm:text-sm text-[#5C5573] dark:text-purple-100/75 max-w-sm leading-relaxed">
                Experience the next level of communication with powerful features,
                real-time sync, and a seamless experience across devices.
              </p>
            </div>
            <div>
              <a
                href="#features"
                className="inline-flex items-center gap-2 px-5 py-2.5 rounded-full bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-bold shadow-md shadow-purple-600/25 transition-colors"
              >
                Explore Features
                <ArrowRight className="h-3.5 w-3.5" />
              </a>
            </div>
          </div>

          {/* Festival Animations */}
          <div className="lg:col-span-4 p-6 rounded-3xl bg-gradient-to-br from-[#F3EFFF] to-[#E5D9FF] dark:from-[#211742] dark:to-[#2E1E5C] border border-purple-200/70 dark:border-white/10 shadow-sm flex flex-col justify-between gap-4 relative overflow-hidden">
            <span className="absolute top-4 right-4 inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-100 text-emerald-700 text-[10.5px] font-bold">
              <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
              Live Now
            </span>
            <div className="space-y-2 pr-16">
              <div className="inline-flex items-center gap-2 text-[#17122B] dark:text-white font-extrabold text-base">
                <Sparkles className="h-5 w-5 text-[#F59E0B]" />
                Festival Animations
              </div>
              <p className="text-xs text-[#5C5573] dark:text-purple-100/75 leading-relaxed">
                Enjoy festive vibes with New Year 2027, Pongal, Diwali, Christmas &amp; more!
              </p>
            </div>
            <div className="flex items-center justify-between">
              <Link
                to="/admin/festival-settings"
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-full bg-white dark:bg-[#17122A] border border-purple-200 dark:border-white/15 text-[#5B32D6] dark:text-purple-200 text-xs font-bold shadow-xs hover:bg-purple-50 transition-colors"
              >
                View Details
                <ArrowRight className="h-3.5 w-3.5" />
              </Link>
              <span className="text-3xl leading-none select-none">🎆</span>
            </div>
          </div>

          {/* Join Chattrix Today CTA */}
          <div
            id="cta"
            className="lg:col-span-3 p-6 rounded-3xl bg-gradient-to-br from-[#6C3CE9] to-[#4C1D95] text-white shadow-lg shadow-purple-700/30 flex flex-col items-center justify-center text-center gap-3"
          >
            <div className="h-11 w-11 rounded-2xl bg-white/15 flex items-center justify-center">
              <Send className="h-5 w-5 text-white" />
            </div>
            <h3 className="text-lg font-extrabold leading-tight">Join Chattrix Today!</h3>
            <p className="text-xs text-purple-100/85">Be part of our growing community</p>
            <Link
              to="/login"
              className="mt-1 inline-flex items-center gap-1.5 px-5 py-2.5 rounded-full bg-white text-[#5B21B6] text-xs font-extrabold shadow-md hover:scale-105 transition-transform"
            >
              Sign Up Free
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-purple-200/50 dark:border-white/10 bg-white/60 dark:bg-[#120D22]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-5 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-[#6B6575] dark:text-purple-200/70">
          <div className="flex items-center gap-2 font-bold text-[#17122B] dark:text-white">
            <img src="/chattrix_logo_light.jpg" alt="Chattrix" className="h-6 w-6 rounded-lg object-cover" />
            <span>Chattrix</span>
            <span className="font-normal text-[#6B6575] dark:text-purple-200/60">Chat • Call • Connect</span>
          </div>
          <div className="flex flex-wrap items-center gap-4">
            <a href="#top" className="hover:text-[#7047EB]">Privacy Policy</a>
            <a href="#top" className="hover:text-[#7047EB]">Terms of Service</a>
            <a href="#cta" className="hover:text-[#7047EB]">Support</a>
            <a href="#why" className="hover:text-[#7047EB]">About Us</a>
          </div>
          <p>© 2027 Chattrix. All rights reserved. 💜</p>
        </div>
      </footer>
    </div>
  );
}
