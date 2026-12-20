import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { 
  MessageSquare, Lock, Mail, AlertCircle, ArrowRight, 
  ShieldCheck, Check, Sparkles 
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

export default function Login() {
  const [email, setEmail] = useState('akileshg.ad25@bitsathy.ac.in');
  const [password, setPassword] = useState('abc123');
  const [rememberMe, setRememberMe] = useState(true);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    if (!email || !password) {
      setError('Please provide both admin email and password.');
      return;
    }

    setLoading(true);
    try {
      await login(email, password);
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
    <div className="min-h-screen w-full flex bg-[var(--bg-main)]">
      {/* Left side: Premium Branding & Feature Highlights (Hidden on small mobile) */}
      <div className="hidden lg:flex lg:w-1/2 relative bg-gradient-to-br from-purple-900 via-indigo-950 to-slate-950 p-12 flex-col justify-between overflow-hidden">
        {/* Ambient background glows */}
        <div className="absolute -top-24 -left-24 w-96 h-96 bg-purple-600/30 rounded-full blur-3xl pointer-events-none" />
        <div className="absolute -bottom-24 -right-24 w-96 h-96 bg-indigo-500/20 rounded-full blur-3xl pointer-events-none" />

        {/* Top Header */}
        <div className="relative z-10 flex items-center gap-3">
          <div className="h-10 w-10 rounded-xl bg-purple-600/40 border border-purple-400/30 backdrop-blur-md flex items-center justify-center shadow-lg shadow-purple-500/20">
            <MessageSquare className="h-5 w-5 text-white" />
          </div>
          <div>
            <span className="font-bold text-lg text-white tracking-tight">CHATTRIX</span>
            <span className="text-[10px] block font-semibold text-purple-300 uppercase tracking-widest">
              Administrative Console
            </span>
          </div>
        </div>

        {/* Hero Content */}
        <div className="relative z-10 max-w-lg space-y-6">
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-purple-500/10 border border-purple-400/20 text-purple-300 text-xs font-medium">
            <Sparkles className="h-3.5 w-3.5 text-purple-400" />
            <span>Next-Gen Email-Based Real-time Communication</span>
          </div>

          <h1 className="text-3xl xl:text-4xl font-bold text-white tracking-tight leading-tight">
            Control, moderate, and monitor your global network with confidence.
          </h1>

          <p className="text-slate-300 text-sm leading-relaxed">
            Enterprise administration interface designed specifically for real-time WebRTC audio/video call intelligence, email authentication, and multi-tenant telemetry.
          </p>

          <div className="space-y-3 pt-2">
            {[
              'Email-based authentication & live user moderation',
              'Real-time WebRTC call quality & signaling insights',
              'Fast MySQL-backed analytics with zero-lag metrics'
            ].map((feature, idx) => (
              <div key={idx} className="flex items-center gap-3 text-xs text-purple-100">
                <div className="h-5 w-5 rounded-full bg-purple-500/20 border border-purple-400/30 flex items-center justify-center text-purple-300 shrink-0">
                  <Check className="h-3 w-3" />
                </div>
                <span>{feature}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Bottom Status */}
        <div className="relative z-10 flex items-center justify-between text-xs text-slate-400 border-t border-white/10 pt-6">
          <div className="flex items-center gap-2">
            <ShieldCheck className="h-4 w-4 text-emerald-400" />
            <span>Encrypted Administration Session</span>
          </div>
          <span>v2.4.0 SaaS Engine</span>
        </div>
      </div>

      {/* Right side: Modern Login Form */}
      <div className="w-full lg:w-1/2 flex items-center justify-center p-6 sm:p-12">
        <div className="w-full max-w-md space-y-8 animate-fade-in">
          {/* Mobile brand header */}
          <div className="lg:hidden flex items-center gap-3 mb-6">
            <div className="h-9 w-9 rounded-xl bg-purple-600 flex items-center justify-center text-white">
              <MessageSquare className="h-5 w-5" />
            </div>
            <span className="font-bold text-lg text-[var(--text-primary)]">CHATTRIX Admin</span>
          </div>

          <div>
            <h2 className="text-2xl sm:text-3xl font-bold tracking-tight text-[var(--text-primary)]">
              Welcome back
            </h2>
            <p className="text-sm text-[var(--text-secondary)] mt-1.5">
              Sign in to manage your Chattrix platform and telemetry.
            </p>
          </div>

          {error && (
            <div className="p-4 rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800/40 text-rose-600 dark:text-rose-400 text-xs flex items-start gap-3">
              <AlertCircle className="h-4.5 w-4.5 shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-5">
            <div>
              <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-2">
                Admin Email
              </label>
              <div className="relative">
                <Mail className="absolute left-3.5 top-1/2 -translate-y-1/2 h-4.5 w-4.5 text-[var(--text-muted)]" />
                <input
                  type="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@chattrix.com"
                  className="w-full pl-11 pr-4 py-3 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-sm text-[var(--text-primary)] placeholder-[var(--text-muted)] focus:outline-none focus:border-[var(--brand-primary)] focus:ring-1 focus:ring-[var(--brand-primary)] transition-all shadow-xs"
                />
              </div>
            </div>

            <div>
              <div className="flex items-center justify-between mb-2">
                <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider">
                  Password
                </label>
                <a
                  href="#forgot"
                  onClick={(e) => {
                    e.preventDefault();
                    alert('Contact system root administrator to reset platform credentials.');
                  }}
                  className="text-xs font-medium text-[var(--brand-primary)] hover:underline"
                >
                  Forgot password?
                </a>
              </div>
              <div className="relative">
                <Lock className="absolute left-3.5 top-1/2 -translate-y-1/2 h-4.5 w-4.5 text-[var(--text-muted)]" />
                <input
                  type="password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••••••"
                  className="w-full pl-11 pr-4 py-3 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-xl text-sm text-[var(--text-primary)] placeholder-[var(--text-muted)] focus:outline-none focus:border-[var(--brand-primary)] focus:ring-1 focus:ring-[var(--brand-primary)] transition-all shadow-xs"
                />
              </div>
            </div>

            <div className="flex items-center justify-between">
              <label className="flex items-center gap-2 cursor-pointer text-xs text-[var(--text-secondary)]">
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                  className="h-4 w-4 rounded text-purple-600 focus:ring-purple-500 border-slate-300"
                />
                <span>Remember this device</span>
              </label>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3.5 px-4 bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] text-white text-sm font-semibold rounded-xl shadow-md shadow-purple-600/25 transition-all duration-150 flex items-center justify-center gap-2 disabled:opacity-50 cursor-pointer"
            >
              {loading ? (
                <>
                  <div className="h-4 w-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
                  <span>Authenticating...</span>
                </>
              ) : (
                <>
                  <span>Sign in to dashboard</span>
                  <ArrowRight className="h-4 w-4" />
                </>
              )}
            </button>
          </form>

          <div className="pt-6 border-t border-[var(--border-main)] text-center text-xs text-[var(--text-muted)]">
            CHATTRIX SaaS Administration Suite • MySQL Real-Time Engine
          </div>
        </div>
      </div>
    </div>
  );
}
