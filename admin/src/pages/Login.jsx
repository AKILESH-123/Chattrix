import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  MessageSquare,
  Lock,
  Mail,
  AlertCircle,
  ArrowRight,
  ShieldCheck,
  Zap,
  BarChart3,
  Eye,
  EyeOff,
  Sun,
  Moon,
  Users,
  Globe,
  Sparkles,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import ToastNotification from '../components/ToastNotification';

export default function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const { isDark, toggleTheme } = useTheme();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    if (!email.trim() || !password) {
      setError('Please provide both admin email and password.');
      return;
    }

    setLoading(true);
    try {
      await login(email.trim(), password);
      navigate('/');
    } catch (err) {
      setError(
        err.message || 'Invalid credentials or insufficient administrator privileges.'
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen w-full flex flex-col lg:flex-row bg-[#F7F5FF] dark:bg-[#0F0B1D] text-[#17122B] dark:text-white transition-colors">
      <ToastNotification
        type="info"
        message={notice}
        onClose={() => setNotice('')}
      />

      {/* Left Panel: Premium Purple Branding + Mobile App Preview */}
      <div className="hidden lg:flex lg:w-[54%] relative bg-gradient-to-br from-[#230E5A] via-[#4C1D95] to-[#7047EB] p-10 xl:p-12 flex-col justify-between overflow-hidden text-white">
        {/* Ambient glowing orbs */}
        <div className="pointer-events-none absolute -top-24 -left-24 w-80 h-80 rounded-full bg-[#A855F7]/30 blur-3xl" />
        <div className="pointer-events-none absolute bottom-0 right-0 w-96 h-96 rounded-full bg-[#38BDF8]/20 blur-3xl" />

        {/* Top Brand Header */}
        <div className="relative z-10 flex items-center gap-3">
          <img
            src="/chattrix_logo_light.jpg"
            alt="Chattrix"
            className="h-11 w-11 rounded-2xl object-cover shadow-lg shadow-purple-950/40 border border-white/20"
          />
          <div>
            <p className="text-xl font-black tracking-tight leading-none">Chattrix</p>
            <p className="text-[11px] font-medium text-purple-200/85 mt-1 tracking-wide">
              Chat • Call • Connect
            </p>
          </div>
        </div>

        {/* Center Hero + Floating Mobile Preview */}
        <div className="relative z-10 flex items-center justify-between gap-8 my-auto py-8">
          <div className="max-w-md space-y-5">
            <h1 className="text-3xl xl:text-[40px] font-black leading-[1.12] tracking-tight">
              Control, moderate, and monitor your global network with{' '}
              <span className="bg-gradient-to-r from-[#FDE047] via-[#F9A8D4] to-[#C4B5FD] bg-clip-text text-transparent">
                confidence.
              </span>
            </h1>

            <p className="text-xs xl:text-sm text-purple-100/80 leading-relaxed">
              Enterprise administration interface designed specifically for
              real-time WebRTC audio/video call intelligence, email
              authentication, and multi-tenant telemetry.
            </p>

            <div className="space-y-3 pt-1">
              {[
                { icon: ShieldCheck, label: 'Secure & Reliable Platform' },
                { icon: Zap, label: 'Real-time Analytics' },
                { icon: BarChart3, label: 'Multi-Tenant Management' },
              ].map((f) => {
                const Icon = f.icon;
                return (
                  <div key={f.label} className="flex items-center gap-3 text-xs font-semibold text-white">
                    <span className="h-7 w-7 rounded-full bg-white/15 border border-white/20 flex items-center justify-center shrink-0">
                      <Icon className="h-3.5 w-3.5 text-[#FDE047]" />
                    </span>
                    <span>{f.label}</span>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Floating Mobile App Preview */}
          <div className="hidden xl:block shrink-0 relative">
            <div className="absolute -top-6 -left-6 h-11 w-11 rounded-2xl overflow-hidden border border-white/30 shadow-lg animate-bounce">
              <img
                src="/chattrix_logo_light.jpg"
                alt="Chattrix"
                className="h-full w-full object-cover"
              />
            </div>
            <div className="w-[210px] rounded-[32px] bg-[#140A33] p-2 shadow-[0_24px_60px_rgba(12,4,36,0.6)] border border-white/15 rotate-3 hover:rotate-0 transition-transform duration-300">
              <div className="rounded-[25px] bg-white overflow-hidden text-[#17122B]">
                <div className="bg-gradient-to-r from-[#5B21B6] to-[#7C3AED] px-3.5 py-3 text-white flex items-center justify-between">
                  <span className="text-xs font-extrabold">Chattrix</span>
                  <Sparkles className="h-3.5 w-3.5 text-[#FDE047]" />
                </div>
                <div className="p-3 space-y-2.5">
                  {[
                    { name: 'Family Group', msg: 'Happy New Year 2027!', color: 'bg-purple-500' },
                    { name: 'Tech Buddies', msg: "Let's build something", color: 'bg-indigo-500' },
                    { name: 'College Friends', msg: 'See you tomorrow!', color: 'bg-amber-500' },
                    { name: 'Music Lovers', msg: 'New playlist shared', color: 'bg-pink-500' },
                  ].map((c) => (
                    <div key={c.name} className="flex items-center gap-2">
                      <span className={`h-7 w-7 rounded-full ${c.color} text-white text-[10px] font-bold flex items-center justify-center shrink-0`}>
                        {c.name[0]}
                      </span>
                      <div className="min-w-0">
                        <p className="text-[10.5px] font-bold truncate">{c.name}</p>
                        <p className="text-[9px] text-slate-500 truncate">{c.msg}</p>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Bottom 4 Trust Stats */}
        <div className="relative z-10 grid grid-cols-4 gap-3 rounded-2xl bg-white/10 backdrop-blur-md border border-white/15 p-4 text-center">
          {[
            { icon: Users, value: '10K+', label: 'Active Users' },
            { icon: Globe, value: '99.9%', label: 'Uptime' },
            { icon: Zap, value: 'Ultra Fast', label: 'Performance' },
            { icon: ShieldCheck, value: 'Enterprise', label: 'Grade' },
          ].map((stat) => {
            const Icon = stat.icon;
            return (
              <div key={stat.label} className="flex flex-col items-center gap-1">
                <Icon className="h-4 w-4 text-[#FDE047]" />
                <span className="text-xs font-extrabold leading-tight">{stat.value}</span>
                <span className="text-[10px] text-purple-200/80 leading-tight">{stat.label}</span>
              </div>
            );
          })}
        </div>
      </div>

      {/* Right Panel: Clean Centered Login Form */}
      <div className="flex-1 flex flex-col justify-between p-6 sm:p-10 relative">
        {/* Top Row: Compact Mobile Brand + Theme Toggle */}
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2.5 lg:invisible">
            <img
              src="/chattrix_logo_light.jpg"
              alt="Chattrix"
              className="h-9 w-9 rounded-xl object-cover shadow-sm"
            />
            <span className="text-lg font-black">
              Chattr<span className="text-[#7047EB]">ix</span>
            </span>
          </div>

          <button
            type="button"
            onClick={toggleTheme}
            className="inline-flex items-center gap-1.5 p-1 rounded-full bg-white dark:bg-[#1C1632] border border-purple-100 dark:border-white/10 shadow-sm cursor-pointer"
            aria-label="Toggle theme"
          >
            <span className={`p-1.5 rounded-full transition-colors ${!isDark ? 'bg-[#FEF3C7] text-[#F59E0B]' : 'text-slate-400'}`}>
              <Sun className="h-3.5 w-3.5" />
            </span>
            <span className={`p-1.5 rounded-full transition-colors ${isDark ? 'bg-[#312E81] text-[#FDE047]' : 'text-slate-400'}`}>
              <Moon className="h-3.5 w-3.5" />
            </span>
          </button>
        </div>

        {/* Centered Form */}
        <div className="w-full max-w-md mx-auto my-auto py-8 space-y-6">
          <div className="text-center space-y-2">
            <div className="mx-auto h-16 w-16 rounded-2xl overflow-hidden shadow-lg shadow-purple-500/20 border border-[#DDD6FE] dark:border-white/15">
              <img
                src="/chattrix_logo_light.jpg"
                alt="Chattrix"
                className="h-full w-full object-cover"
              />
            </div>
            <h2 className="text-2xl sm:text-3xl font-black tracking-tight text-[#17122B] dark:text-white pt-1">
              Welcome back 👋
            </h2>
            <p className="text-xs sm:text-sm text-[#6B6575] dark:text-purple-200/75">
              Sign in to manage your Chattrix platform
            </p>
          </div>

          {error && (
            <div className="p-3.5 rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800/40 text-rose-700 dark:text-rose-300 text-xs font-medium flex items-center gap-2.5">
              <AlertCircle className="h-4 w-4 shrink-0" />
              <span>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            {/* Admin Email */}
            <div className="space-y-1.5">
              <label className="block text-xs font-bold text-[#17122B] dark:text-purple-100">
                Admin Email
              </label>
              <div className="relative">
                <Mail className="h-4 w-4 text-[#7047EB] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="Enter your admin email"
                  autoComplete="email"
                  required
                  className="w-full h-12 pl-10 pr-4 rounded-xl bg-white dark:bg-[#1A142D] border border-[#E4DDF8] dark:border-white/15 focus:border-[#7047EB] focus:outline-none focus:ring-4 focus:ring-[#7047EB]/10 text-sm text-[#17122B] dark:text-white transition-all"
                />
              </div>
            </div>

            {/* Password */}
            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label className="block text-xs font-bold text-[#17122B] dark:text-purple-100">
                  Password
                </label>
                <button
                  type="button"
                  onClick={() =>
                    setNotice('Contact your system root administrator to reset admin credentials.')
                  }
                  className="text-xs font-semibold text-[#7047EB] hover:underline cursor-pointer"
                >
                  Forgot password?
                </button>
              </div>
              <div className="relative">
                <Lock className="h-4 w-4 text-[#7047EB] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Enter your password"
                  autoComplete="current-password"
                  required
                  className="w-full h-12 pl-10 pr-11 rounded-xl bg-white dark:bg-[#1A142D] border border-[#E4DDF8] dark:border-white/15 focus:border-[#7047EB] focus:outline-none focus:ring-4 focus:ring-[#7047EB]/10 text-sm text-[#17122B] dark:text-white transition-all"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((s) => !s)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 p-1 text-[#958FA1] hover:text-[#7047EB] cursor-pointer"
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                >
                  {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
            </div>

            {/* Remember this device */}
            <label className="inline-flex items-center gap-2 text-xs text-[#5C5573] dark:text-purple-100/80 cursor-pointer pt-1">
              <input
                type="checkbox"
                checked={rememberMe}
                onChange={(e) => setRememberMe(e.target.checked)}
                className="h-4 w-4 accent-[#7047EB] rounded"
              />
              <span>Remember this device</span>
            </label>

            {/* Sign in button */}
            <button
              type="submit"
              disabled={loading}
              className="w-full h-12 rounded-xl bg-gradient-to-r from-[#6C3CE9] to-[#8050F5] hover:opacity-95 text-white text-sm font-bold shadow-lg shadow-purple-600/25 flex items-center justify-center gap-2 transition-all disabled:opacity-60 cursor-pointer"
            >
              {loading ? (
                <>
                  <span className="h-4 w-4 border-2 border-white/40 border-t-white rounded-full animate-spin" />
                  <span>Signing in...</span>
                </>
              ) : (
                <>
                  <span>Sign in to dashboard</span>
                  <ArrowRight className="h-4 w-4" />
                </>
              )}
            </button>
          </form>

          {/* Security notice */}
          <div className="rounded-xl bg-[#EFEAFF]/70 dark:bg-purple-950/35 border border-[#E0D6FF] dark:border-white/10 px-4 py-2.5 flex items-center justify-center gap-2 text-[11.5px] font-medium text-[#5B32D6] dark:text-purple-200">
            <ShieldCheck className="h-4 w-4 shrink-0" />
            <span>Your data is protected with enterprise-grade security</span>
          </div>
        </div>

        {/* Footer */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-2 text-[11px] text-[#6B6575] dark:text-purple-200/60">
          <span>© 2027 Chattrix. All rights reserved.</span>
          <div className="flex items-center gap-3">
            <span>Privacy Policy</span>
            <span>•</span>
            <span>Terms of Service</span>
            <span>•</span>
            <span>Support</span>
          </div>
        </div>
      </div>
    </div>
  );
}
