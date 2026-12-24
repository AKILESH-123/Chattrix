import React, { useState, useEffect, useCallback } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import {
  ArrowLeft,
  Mail,
  Calendar,
  Shield,
  MessageSquare,
  PhoneCall,
  Copy,
  Check,
  Ban,
  CheckCircle,
  User as UserIcon,
  History,
  ShieldAlert,
  Globe,
} from 'lucide-react';
import api from '../services/api';
import Avatar from '../components/Avatar';
import StatusBadge from '../components/StatusBadge';
import { ConfirmDialog } from '../components/Dialogs';
import { LoadingSkeleton, ErrorState } from '../components/StateFeedback';

function formatUtcToLocal(value) {
  if (!value) return null;
  let str = String(value).trim();
  // Convert MySQL "YYYY-MM-DD HH:mm:ss" to ISO format
  if (/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}/.test(str)) {
    str = str.replace(' ', 'T');
  }
  // Treat naive timestamps (no Z or offset) as UTC
  if (!/[zZ]$|[+-]\d{2}:\d{2}$/.test(str)) {
    str = `${str}Z`;
  }
  const d = new Date(str);
  if (Number.isNaN(d.getTime())) return String(value);
  return d.toLocaleString(undefined, {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  });
}

export default function UserProfile() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [activeTab, setActiveTab] = useState('info');
  const [copied, setCopied] = useState(false);
  const [confirmDialog, setConfirmDialog] = useState({
    isOpen: false,
    title: '',
    description: '',
    confirmText: '',
    isDanger: false,
    action: null,
  });

  const fetchUser = useCallback(async () => {
    try {
      setLoading(true);
      const res = await api.get(`/admin/users/${id}`);
      const payload = res?.data?.data || res?.data;
      if (payload) {
        setData(payload);
        setError(null);
      } else {
        setError('User not found.');
      }
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Unable to load user profile.');
    } finally {
      setLoading(false);
    }
  }, [id]);

  useEffect(() => {
    fetchUser();
  }, [fetchUser]);

  const handleStatusChange = async (newStatus) => {
    try {
      await api.put(`/admin/users/${id}/status`, { status: newStatus });
      fetchUser();
    } catch (err) {
      alert(err.response?.data?.message || err.message || 'Failed to update status');
    }
  };

  const openConfirm = (newStatus) => {
    const isDanger = newStatus !== 'ACTIVE';
    setConfirmDialog({
      isOpen: true,
      title: newStatus === 'ACTIVE' ? 'Reactivate User Account' : 'Restrict User Account',
      description: `Are you sure you want to mark ${data?.user?.full_name || data?.user?.email} as ${newStatus}? This will immediately ${isDanger ? 'revoke active sessions' : 'restore account access'}.`,
      confirmText: newStatus === 'ACTIVE' ? 'Reactivate Account' : 'Confirm Restriction',
      isDanger,
      action: () => handleStatusChange(newStatus),
    });
  };

  const copyEmail = (email) => {
    if (!email) return;
    navigator.clipboard?.writeText(email);
    setCopied(true);
    setTimeout(() => setCopied(false), 1500);
  };

  if (loading) return <LoadingSkeleton rows={6} columns={3} />;
  if (error || !data?.user) {
    return <ErrorState message={error || 'User not found.'} onRetry={fetchUser} />;
  }

  const u = data.user;
  const stats = data.stats || {};
  const sessions = data.sessions || [];
  const calls = data.calls || data.recentCalls || [];
  const reports = data.reports || [];

  return (
    <div className="space-y-6">
      {/* Top Bar */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={() => navigate('/users')}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl text-xs font-semibold bg-[var(--bg-card)] border border-[var(--border-main)] text-[var(--text-primary)] hover:bg-[var(--bg-hover)] transition-colors cursor-pointer"
          >
            <ArrowLeft className="h-3.5 w-3.5" />
            Back to Users
          </button>
          <div>
            <h1 className="text-2xl font-bold tracking-tight text-[var(--text-primary)]">
              View Profile
            </h1>
            <p className="text-xs text-[var(--text-secondary)]">
              User details and account information
            </p>
          </div>
        </div>

        {u.role !== 'ADMIN' && (
          <div className="flex items-center gap-2">
            {u.account_status === 'ACTIVE' ? (
              <>
                <button
                  type="button"
                  onClick={() => openConfirm('SUSPENDED')}
                  className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--warning-bg)] text-[var(--warning-text)] border border-[var(--warning-border)] hover:opacity-90 cursor-pointer"
                >
                  <ShieldAlert className="h-3.5 w-3.5" />
                  Suspend Account
                </button>
                <button
                  type="button"
                  onClick={() => openConfirm('BLOCKED')}
                  className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--danger-bg)] text-[var(--danger-text)] border border-[var(--danger-border)] hover:opacity-90 cursor-pointer"
                >
                  <Ban className="h-3.5 w-3.5" />
                  Block Account
                </button>
              </>
            ) : (
              <button
                type="button"
                onClick={() => openConfirm('ACTIVE')}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--success-bg)] text-[var(--success-text)] border border-[var(--success-border)] hover:opacity-90 cursor-pointer"
              >
                <CheckCircle className="h-3.5 w-3.5" />
                Reactivate Account
              </button>
            )}
          </div>
        )}
      </div>

      {/* Main Two-Column Grid matching reference screenshot */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
        {/* Left Profile Card */}
        <div className="lg:col-span-4 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-3xl overflow-hidden shadow-xs">
          {/* Curved purple hero banner */}
          <div className="relative h-28 bg-gradient-to-tr from-[#5633C8] via-[#7047EB] to-[#9B72FF]">
            <svg
              viewBox="0 0 400 48"
              preserveAspectRatio="none"
              className="absolute bottom-0 left-0 right-0 w-full h-10"
            >
              <path
                d="M0,48 Q200,-10 400,48 L400,48 L0,48 Z"
                className="fill-[var(--bg-card)]"
              />
            </svg>
          </div>

          <div className="px-6 pb-6 -mt-14 relative flex flex-col items-center text-center">
            <div className="p-1 rounded-full bg-[var(--bg-card)] shadow-md">
              <Avatar
                src={u.profile_image}
                name={u.full_name || u.email}
                email={u.email}
                size="xl"
              />
            </div>

            <h2 className="mt-3 text-lg font-bold text-[var(--text-primary)]">
              {u.full_name || u.username || 'Chattrix User'}
            </h2>

            <div className="mt-2">
              <StatusBadge status={u.account_status} />
            </div>

            <div className="w-full mt-5 space-y-3 text-left text-xs border-t border-[var(--border-light)] pt-4">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2.5 min-w-0 text-[var(--text-secondary)]">
                  <Mail className="h-4 w-4 shrink-0 text-[var(--brand-primary)]" />
                  <span className="truncate text-[var(--text-primary)]">{u.email}</span>
                </div>
                <button
                  type="button"
                  onClick={() => copyEmail(u.email)}
                  className="p-1 rounded-lg hover:bg-[var(--bg-muted)] text-[var(--text-muted)] cursor-pointer"
                  title="Copy email"
                >
                  {copied ? <Check className="h-3.5 w-3.5 text-emerald-500" /> : <Copy className="h-3.5 w-3.5" />}
                </button>
              </div>
              <div className="flex items-center gap-2.5 text-[var(--text-secondary)]">
                <Calendar className="h-4 w-4 shrink-0 text-[var(--brand-primary)]" />
                <span>
                  Joined on{' '}
                  <strong className="text-[var(--text-primary)]">
                    {u.created_at ? new Date(u.created_at).toLocaleDateString() : '—'}
                  </strong>
                </span>
              </div>
              <div className="flex items-center gap-2.5 text-[var(--text-secondary)]">
                <Shield className="h-4 w-4 shrink-0 text-[var(--brand-primary)]" />
                <StatusBadge role={u.role} />
              </div>
            </div>

            {/* Mini KPI cards */}
            <div className="w-full grid grid-cols-2 gap-3 mt-5">
              <div className="rounded-2xl bg-[var(--bg-muted)] p-3.5 text-center">
                <MessageSquare className="h-4 w-4 mx-auto mb-1 text-[var(--brand-primary)]" />
                <p className="text-xl font-bold text-[var(--text-primary)] tabular-nums">
                  {stats.messageCount ?? stats.messagesCount ?? 0}
                </p>
                <p className="text-[11px] text-[var(--text-muted)]">Messages</p>
              </div>
              <div className="rounded-2xl bg-[var(--bg-muted)] p-3.5 text-center">
                <PhoneCall className="h-4 w-4 mx-auto mb-1 text-[var(--brand-primary)]" />
                <p className="text-xl font-bold text-[var(--text-primary)] tabular-nums">
                  {stats.callCount ?? stats.callsCount ?? calls.length}
                </p>
                <p className="text-[11px] text-[var(--text-muted)]">Calls Made</p>
              </div>
            </div>

            <a
              href={`mailto:${u.email}`}
              className="w-full mt-5 h-11 inline-flex items-center justify-center gap-2 rounded-2xl text-sm font-semibold text-white bg-gradient-to-r from-[#5633C8] to-[#7047EB] hover:opacity-95 shadow-md shadow-purple-600/20 transition-opacity"
            >
              <Mail className="h-4 w-4" />
              Send Email
            </a>
          </div>
        </div>

        {/* Right Column */}
        <div className="lg:col-span-8 space-y-5">
          {/* Tabs */}
          <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-2 flex flex-wrap gap-1.5">
            {[
              { id: 'info', label: 'Personal Info', icon: UserIcon },
              { id: 'sessions', label: 'Account Activity', icon: History },
              { id: 'reports', label: 'Reports', icon: ShieldAlert },
            ].map((t) => {
              const Icon = t.icon;
              const active = activeTab === t.id;
              return (
                <button
                  key={t.id}
                  type="button"
                  onClick={() => setActiveTab(t.id)}
                  className={`inline-flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-semibold transition-colors cursor-pointer ${
                    active
                      ? 'bg-[var(--brand-light)] text-[var(--brand-primary)]'
                      : 'text-[var(--text-secondary)] hover:bg-[var(--bg-hover)]'
                  }`}
                >
                  <Icon className="h-3.5 w-3.5" />
                  {t.label}
                </button>
              );
            })}
          </div>

          {activeTab === 'info' && (
            <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-3xl p-6">
              <div className="flex items-center justify-between mb-5">
                <div className="flex items-center gap-2.5">
                  <div className="h-8 w-8 rounded-lg bg-[var(--brand-light)] flex items-center justify-center">
                    <UserIcon className="h-4 w-4 text-[var(--brand-primary)]" />
                  </div>
                  <h3 className="text-base font-bold text-[var(--text-primary)]">
                    Personal Information
                  </h3>
                </div>
                <span className="px-3 py-1 rounded-full text-[11px] font-semibold bg-[var(--brand-light)] text-[var(--brand-primary)]">
                  User ID: #{u.id}
                </span>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-x-8 gap-y-4 text-xs">
                <InfoRow label="Full Name" value={u.full_name || '—'} />
                <InfoRow label="Account Status" value={<StatusBadge status={u.account_status} />} />
                <InfoRow label="Email Address" value={u.email} />
                <InfoRow
                  label="Joined Date"
                  value={formatUtcToLocal(u.created_at) || '—'}
                />
                <InfoRow label="Username" value={u.username ? `@${u.username}` : '—'} />
                <InfoRow
                  label="Last Login"
                  value={formatUtcToLocal(u.last_login_at) || 'Never'}
                />
                <InfoRow label="Role" value={<StatusBadge role={u.role} />} />
                <InfoRow
                  label="Bio"
                  value={
                    <span className="inline-flex items-center gap-1">
                      <Globe className="h-3.5 w-3.5 text-[var(--text-muted)]" />
                      {u.about || u.bio || 'No bio added'}
                    </span>
                  }
                />
              </div>
            </div>
          )}

          {activeTab === 'sessions' && (
            <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-3xl p-6">
              <h3 className="text-base font-bold text-[var(--text-primary)] mb-4">
                Sessions & Account Activity ({sessions.length})
              </h3>
              {sessions.length === 0 ? (
                <p className="text-xs text-[var(--text-muted)] py-8 text-center">
                  No session records found for this user.
                </p>
              ) : (
                <div className="divide-y divide-[var(--border-light)] text-xs">
                  {sessions.map((s) => (
                    <div key={s.id} className="py-3 flex items-center justify-between gap-3">
                      <div className="min-w-0">
                        <p className="font-semibold text-[var(--text-primary)] truncate">
                          {s.device_name || s.user_agent || `Session #${s.id}`}
                        </p>
                        <p className="text-[11px] text-[var(--text-muted)]">
                          {s.created_at ? new Date(s.created_at).toLocaleString() : '—'}
                          {s.ip_address ? ` • ${s.ip_address}` : ''}
                        </p>
                      </div>
                      <StatusBadge status={s.revoked_at ? 'BLOCKED' : 'ACTIVE'} />
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {activeTab === 'reports' && (
            <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-3xl p-6">
              <h3 className="text-base font-bold text-[var(--text-primary)] mb-4">Reports</h3>
              {reports.length === 0 ? (
                <p className="text-xs text-[var(--text-muted)] py-8 text-center">
                  No reports filed against this user.
                </p>
              ) : (
                <div className="divide-y divide-[var(--border-light)] text-xs">
                  {reports.map((r) => (
                    <div key={r.id} className="py-3 flex items-center justify-between gap-3">
                      <div>
                        <p className="font-semibold text-[var(--text-primary)]">{r.reason}</p>
                        <p className="text-[11px] text-[var(--text-muted)]">
                          {r.created_at ? new Date(r.created_at).toLocaleString() : '—'}
                        </p>
                      </div>
                      <StatusBadge status={r.status} />
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </div>

      <ConfirmDialog
        isOpen={confirmDialog.isOpen}
        onClose={() => setConfirmDialog((p) => ({ ...p, isOpen: false }))}
        onConfirm={() => confirmDialog.action?.()}
        title={confirmDialog.title}
        description={confirmDialog.description}
        confirmText={confirmDialog.confirmText}
        isDanger={confirmDialog.isDanger}
      />
    </div>
  );
}

function InfoRow({ label, value }) {
  return (
    <div className="flex items-center justify-between sm:justify-start gap-3 py-2 border-b border-[var(--border-light)]">
      <span className="w-32 shrink-0 text-[var(--text-muted)] font-medium">{label}</span>
      <span className="text-[var(--text-primary)] font-semibold truncate">{value}</span>
    </div>
  );
}
