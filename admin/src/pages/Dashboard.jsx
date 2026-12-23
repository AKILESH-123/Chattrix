import React, { useState, useEffect, useCallback } from 'react';
import { Link } from 'react-router-dom';
import {
  Users,
  Wifi,
  PhoneCall,
  ShieldAlert,
  RefreshCw,
  Download,
  ArrowRight,
  HardDrive,
  Database,
  Server,
  Radio,
  MessageSquare,
  CheckCircle2,
  AlertTriangle,
} from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../context/AuthContext';
import StatCard from '../components/StatCard';
import { InteractiveAreaChart, DonutChartCard } from '../components/Charts';
import { CardSkeleton, ErrorState } from '../components/StateFeedback';
import Avatar from '../components/Avatar';

function formatBytes(bytes) {
  if (!bytes || bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB'];
  const i = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
  return `${(bytes / Math.pow(1024, i)).toFixed(i === 0 ? 0 : 2)} ${units[i]}`;
}

export default function Dashboard() {
  const { admin } = useAuth();
  const [data, setData] = useState(null);
  const [recentUsers, setRecentUsers] = useState([]);
  const [dbHealth, setDbHealth] = useState(null);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [activeTab, setActiveTab] = useState('Messages');

  const fetchAll = useCallback(async (isManual = false) => {
    if (isManual) setRefreshing(true);
    try {
      const [dashRes, usersRes, dbRes] = await Promise.allSettled([
        api.get('/admin/dashboard'),
        api.get('/admin/users?limit=5'),
        api.get('/admin/database'),
      ]);

      if (dashRes.status === 'fulfilled' && dashRes.value?.data?.success) {
        setData(dashRes.value.data.data);
        setError(null);
      } else if (dashRes.status === 'fulfilled' && dashRes.value?.success) {
        setData(dashRes.value.data);
        setError(null);
      } else {
        setError('Unable to load real-time analytics from backend.');
      }

      if (usersRes.status === 'fulfilled') {
        const uBody = usersRes.value?.data?.data || usersRes.value?.data;
        const list = uBody?.users || (Array.isArray(uBody) ? uBody : []);
        setRecentUsers(list.slice(0, 5));
      }

      if (dbRes.status === 'fulfilled') {
        const dBody = dbRes.value?.data?.data || dbRes.value?.data;
        if (dBody) setDbHealth(dBody);
      }
    } catch (err) {
      setError(err.message || 'Unable to load dashboard analytics.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    fetchAll(false);
    const interval = setInterval(() => fetchAll(false), 30000);
    return () => clearInterval(interval);
  }, [fetchAll]);

  const handleExportCsv = () => {
    const m = data?.metrics || {};
    const rows = [
      ['Metric', 'Value'],
      ['Total Users', m.totalUsers ?? 0],
      ['Active Users', m.activeUsers ?? 0],
      ['New Users Today', m.newUsersToday ?? 0],
      ['Total Messages', m.totalMessages ?? 0],
      ['Messages Today', m.messagesToday ?? 0],
      ['Total Conversations', m.totalConversations ?? 0],
      ['Voice Calls', m.voiceCalls ?? 0],
      ['Video Calls', m.videoCalls ?? 0],
      ['Pending Reports', m.pendingReports ?? 0],
      ['Storage Used (Bytes)', m.storageUsageBytes ?? 0],
    ];
    const csv = rows.map((r) => r.join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `chattrix-dashboard-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  if (loading) {
    return (
      <div className="space-y-6">
        <div className="h-8 bg-[var(--bg-muted)] rounded-xl w-56 animate-pulse" />
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          <CardSkeleton />
          <CardSkeleton />
          <CardSkeleton />
          <CardSkeleton />
        </div>
      </div>
    );
  }

  if (error && !data) {
    return <ErrorState message={error} onRetry={() => fetchAll(true)} />;
  }

  const m = data?.metrics || {};
  const weekly = data?.charts?.weeklyMessages || [];
  const totalCalls = (m.voiceCalls || 0) + (m.videoCalls || 0);
  const totalActivity = (m.totalMessages || 0) + totalCalls;

  const areaChartData = weekly.map((w) => ({
    label: new Date(w.date).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }),
    value1: Number(w.count || 0),
    value2: 0,
  }));

  const commItems = [
    { label: 'Messages', value: m.totalMessages || 0, color: '#7047EB' },
    { label: 'Voice Calls', value: m.voiceCalls || 0, color: '#3B82F6' },
    { label: 'Video Calls', value: m.videoCalls || 0, color: '#A78BFA' },
  ];

  return (
    <div className="space-y-6">
      {/* Header matching reference screenshot */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="h-11 w-11 rounded-2xl bg-gradient-to-tr from-[#5633C8] to-[#7047EB] flex items-center justify-center shadow-md shadow-purple-600/20">
            <MessageSquare className="h-5 w-5 text-white" />
          </div>
          <div>
            <h1 className="text-2xl font-bold tracking-tight text-[var(--text-primary)]">
              Dashboard
            </h1>
            <p className="text-xs text-[var(--text-secondary)]">
              Welcome back, {admin?.fullName || 'Super Admin'}! Here&apos;s what&apos;s happening with Chattrix today.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={() => fetchAll(true)}
            disabled={refreshing}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[#7047EB] hover:bg-[#5633C8] text-white transition-colors disabled:opacity-60 cursor-pointer"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${refreshing ? 'animate-spin' : ''}`} />
            Refresh
          </button>
          <button
            onClick={handleExportCsv}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--bg-card)] border border-[var(--border-main)] hover:bg-[var(--bg-hover)] text-[var(--text-primary)] transition-colors cursor-pointer"
          >
            <Download className="h-3.5 w-3.5" />
            Export
          </button>
        </div>
      </div>

      {/* 4 KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Total Users"
          value={m.totalUsers ?? 0}
          subtitle={`${m.newUsersToday ?? 0} joined today`}
          icon={Users}
          color="purple"
        />
        <StatCard
          title="Active Users"
          value={m.activeUsers ?? 0}
          subtitle="Active accounts in DB"
          icon={Wifi}
          color="emerald"
        />
        <StatCard
          title="Total Calls"
          value={totalCalls}
          subtitle={`${m.voiceCalls ?? 0} voice • ${m.videoCalls ?? 0} video`}
          icon={PhoneCall}
          color="indigo"
        />
        <StatCard
          title="Abuse Reports"
          value={m.pendingReports ?? 0}
          subtitle="Pending review"
          icon={ShieldAlert}
          color="rose"
        />
      </div>

      {/* Main Analytics Two-Column Layout */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <div className="lg:col-span-2 bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5 flex flex-col">
          <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
            <h2 className="text-sm font-bold text-[var(--text-primary)]">
              Platform Analytics
            </h2>
            <div className="inline-flex items-center p-1 rounded-xl bg-[var(--bg-muted)] gap-1">
              {['Messages', 'Users', 'Calls'].map((tab) => (
                <button
                  key={tab}
                  type="button"
                  onClick={() => setActiveTab(tab)}
                  className={`px-3 py-1 rounded-lg text-[11px] font-semibold transition-all cursor-pointer ${
                    activeTab === tab
                      ? 'bg-[#7047EB] text-white shadow-xs'
                      : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                  }`}
                >
                  {tab}
                </button>
              ))}
            </div>
          </div>

          {areaChartData.length > 0 ? (
            <InteractiveAreaChart
              data={areaChartData}
              label1={activeTab === 'Messages' ? 'Messages Sent' : activeTab}
              label2="Baseline"
            />
          ) : (
            <div className="flex-1 min-h-[220px] flex items-center justify-center text-xs text-[var(--text-muted)]">
              No message activity recorded in the last 7 days yet.
            </div>
          )}
        </div>

        <div className="space-y-5">
          <DonutChartCard
            title="Communication Overview"
            total={totalActivity}
            items={commItems}
          />

          <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5">
            <div className="flex items-center justify-between mb-3">
              <div>
                <h3 className="text-sm font-bold text-[var(--text-primary)]">Storage Usage</h3>
                <p className="text-lg font-bold text-[var(--text-primary)] mt-1 tabular-nums">
                  {formatBytes(m.storageUsageBytes)}
                </p>
              </div>
              <div className="h-10 w-10 rounded-xl bg-[var(--brand-light)] border border-[var(--brand-border)] flex items-center justify-center">
                <HardDrive className="h-5 w-5 text-[var(--brand-primary)]" />
              </div>
            </div>
            <p className="text-[11px] text-[var(--text-muted)]">
              Total size of tracked files in <code className="font-mono">media_files</code>.
            </p>
          </div>
        </div>
      </div>

      {/* Bottom Three-Panel Section */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        {/* Recent Users */}
        <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-sm font-bold text-[var(--text-primary)]">Recent Users</h3>
            <Link
              to="/users"
              className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--brand-primary)] hover:underline"
            >
              View All <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
          {recentUsers.length === 0 ? (
            <p className="text-xs text-[var(--text-muted)] py-6 text-center">No users found.</p>
          ) : (
            <div className="space-y-3">
              {recentUsers.map((u) => (
                <div key={u.id} className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5 min-w-0">
                    <Avatar name={u.fullName || u.email} email={u.email} size="sm" />
                    <div className="min-w-0">
                      <p className="text-xs font-semibold text-[var(--text-primary)] truncate">
                        {u.fullName || u.username || 'User'}
                      </p>
                      <p className="text-[11px] text-[var(--text-muted)] truncate">{u.email}</p>
                    </div>
                  </div>
                  <span
                    className={`shrink-0 px-2 py-0.5 rounded-full text-[10px] font-semibold ${
                      u.isOnline
                        ? 'bg-[var(--success-bg)] text-[var(--success-text)]'
                        : 'bg-[var(--bg-muted)] text-[var(--text-muted)]'
                    }`}
                  >
                    {u.isOnline ? 'Online' : 'Offline'}
                  </span>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Platform Summary */}
        <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5">
          <h3 className="text-sm font-bold text-[var(--text-primary)] mb-4">Today&apos;s Snapshot</h3>
          <div className="space-y-3 text-xs">
            <div className="flex items-center justify-between py-2 border-b border-[var(--border-light)]">
              <span className="text-[var(--text-secondary)]">New registrations</span>
              <span className="font-bold text-[var(--text-primary)] tabular-nums">{m.newUsersToday ?? 0}</span>
            </div>
            <div className="flex items-center justify-between py-2 border-b border-[var(--border-light)]">
              <span className="text-[var(--text-secondary)]">Messages sent today</span>
              <span className="font-bold text-[var(--text-primary)] tabular-nums">{m.messagesToday ?? 0}</span>
            </div>
            <div className="flex items-center justify-between py-2 border-b border-[var(--border-light)]">
              <span className="text-[var(--text-secondary)]">Total conversations</span>
              <span className="font-bold text-[var(--text-primary)] tabular-nums">{m.totalConversations ?? 0}</span>
            </div>
            <div className="flex items-center justify-between py-2">
              <span className="text-[var(--text-secondary)]">Pending reports</span>
              <span className="font-bold text-[var(--text-primary)] tabular-nums">{m.pendingReports ?? 0}</span>
            </div>
          </div>
        </div>

        {/* System Health */}
        <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-sm font-bold text-[var(--text-primary)]">System Health</h3>
            <Link
              to="/system/database"
              className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--brand-primary)] hover:underline"
            >
              View Details <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
          <div className="grid grid-cols-3 gap-2.5">
            <div className="rounded-xl p-3 bg-[var(--success-bg)] border border-[var(--success-border)] text-center">
              <Database className="h-5 w-5 mx-auto mb-1.5 text-[var(--success-text)]" />
              <p className="text-[11px] font-bold text-[var(--text-primary)]">Database</p>
              <p className="text-[10px] font-medium text-[var(--success-text)]">
                {dbHealth?.status === 'connected' ? `${dbHealth.latencyMs}ms` : 'Checking'}
              </p>
            </div>
            <div className="rounded-xl p-3 bg-[var(--brand-light)] border border-[var(--brand-border)] text-center">
              <Server className="h-5 w-5 mx-auto mb-1.5 text-[var(--brand-primary)]" />
              <p className="text-[11px] font-bold text-[var(--text-primary)]">Server</p>
              <p className="text-[10px] font-medium text-[var(--brand-primary)]">
                {error ? 'Degraded' : 'Healthy'}
              </p>
            </div>
            <div className="rounded-xl p-3 bg-[var(--info-bg)] border border-[var(--info-border)] text-center">
              <Radio className="h-5 w-5 mx-auto mb-1.5 text-[var(--info-text)]" />
              <p className="text-[11px] font-bold text-[var(--text-primary)]">Tables</p>
              <p className="text-[10px] font-medium text-[var(--info-text)]">
                {dbHealth?.tableCount ?? '—'}
              </p>
            </div>
          </div>
          {dbHealth && !dbHealth.schemaHealth?.healthy && (
            <div className="mt-3 p-2.5 rounded-xl bg-[var(--warning-bg)] border border-[var(--warning-border)] flex items-center gap-2 text-[11px] text-[var(--warning-text)]">
              <AlertTriangle className="h-3.5 w-3.5 shrink-0" />
              <span className="truncate">Schema check found missing items.</span>
            </div>
          )}
          {dbHealth?.schemaHealth?.healthy && (
            <div className="mt-3 p-2.5 rounded-xl bg-[var(--success-bg)] border border-[var(--success-border)] flex items-center gap-2 text-[11px] text-[var(--success-text)]">
              <CheckCircle2 className="h-3.5 w-3.5 shrink-0" />
              <span>All required tables healthy.</span>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
