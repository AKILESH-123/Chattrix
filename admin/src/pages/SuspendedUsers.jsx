import React, { useState, useEffect, useCallback, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  UserX,
  Ban,
  ShieldAlert,
  CheckCircle,
  RefreshCw,
  Download,
  Eye,
  Mail,
  Clock,
} from 'lucide-react';
import api from '../services/api';
import Avatar from '../components/Avatar';
import StatusBadge from '../components/StatusBadge';
import StatCard from '../components/StatCard';
import { PageHeader, SearchBar, FilterSelect } from '../components/PageHeader';
import { ConfirmDialog } from '../components/Dialogs';
import { LoadingSkeleton, EmptyState, ErrorState } from '../components/StateFeedback';

export default function SuspendedUsers() {
  const navigate = useNavigate();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('ALL_RESTRICTED');
  const [sortOrder, setSortOrder] = useState('newest');
  const [confirmDialog, setConfirmDialog] = useState({
    isOpen: false,
    title: '',
    description: '',
    confirmText: '',
    isDanger: false,
    action: null,
  });

  const fetchSuspended = useCallback(async (isManual = false) => {
    if (isManual) setRefreshing(true);
    try {
      const res = await api.get('/admin/users', {
        params: {
          search: search || undefined,
        },
      });
      const payload = res?.data?.data || res?.data;
      const all = payload?.users || (Array.isArray(payload) ? payload : []);
      const restricted = all.filter((u) => {
        if (statusFilter === 'SUSPENDED') return u.account_status === 'SUSPENDED';
        if (statusFilter === 'BLOCKED') return u.account_status === 'BLOCKED';
        return u.account_status === 'SUSPENDED' || u.account_status === 'BLOCKED';
      });
      setUsers(restricted);
      setError(null);
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Failed to load suspended users.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, [search, statusFilter]);

  useEffect(() => {
    fetchSuspended(false);
  }, [fetchSuspended]);

  const sortedUsers = useMemo(() => {
    const copy = [...users];
    copy.sort((a, b) => {
      if (sortOrder === 'alpha') {
        return (a.full_name || a.email || '').localeCompare(b.full_name || b.email || '');
      }
      const tA = new Date(a.updated_at || a.created_at || 0).getTime();
      const tB = new Date(b.updated_at || b.created_at || 0).getTime();
      return sortOrder === 'newest' ? tB - tA : tA - tB;
    });
    return copy;
  }, [users, sortOrder]);

  const stats = useMemo(() => {
    const suspendedCount = users.filter((u) => u.account_status === 'SUSPENDED').length;
    const blockedCount = users.filter((u) => u.account_status === 'BLOCKED').length;
    const todayStr = new Date().toDateString();
    const todayCount = users.filter(
      (u) => u.updated_at && new Date(u.updated_at).toDateString() === todayStr
    ).length;

    return {
      total: users.length,
      suspendedCount,
      blockedCount,
      todayCount,
    };
  }, [users]);

  const handleReactivate = async (userId) => {
    try {
      await api.put(`/admin/users/${userId}/status`, { status: 'ACTIVE' });
      fetchSuspended(true);
    } catch (err) {
      alert(err.response?.data?.message || err.message || 'Failed to reactivate user.');
    }
  };

  const confirmReactivate = (user) => {
    setConfirmDialog({
      isOpen: true,
      title: 'Reactivate User Account',
      description: `Are you sure you want to reactivate ${user.full_name || user.email}? Their account status will be restored to ACTIVE.`,
      confirmText: 'Reactivate Account',
      isDanger: false,
      action: () => handleReactivate(user.id),
    });
  };

  const exportCsv = () => {
    const rows = [
      ['ID', 'Name', 'Email', 'Role', 'Status', 'Joined At', 'Last Login'],
      ...sortedUsers.map((u) => [
        u.id,
        `"${(u.full_name || '').replace(/"/g, '""')}"`,
        u.email || '',
        u.role || '',
        u.account_status || '',
        u.created_at || '',
        u.last_login_at || '',
      ]),
    ];
    const blob = new Blob([rows.map((r) => r.join(',')).join('\n')], {
      type: 'text/csv;charset=utf-8;',
    });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `chattrix-suspended-users-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Suspended Users"
        subtitle="Monitor and manage users whose accounts have been suspended or blocked."
        icon={UserX}
        actions={
          <>
            <button
              type="button"
              onClick={() => fetchSuspended(true)}
              disabled={refreshing}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[#8050F5] hover:bg-[#6C3CE9] text-white transition-colors disabled:opacity-60 cursor-pointer"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${refreshing ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <button
              type="button"
              onClick={exportCsv}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-semibold bg-[var(--bg-card)] border border-[var(--border-main)] hover:bg-[var(--bg-hover)] text-[var(--text-primary)] transition-colors cursor-pointer"
            >
              <Download className="h-3.5 w-3.5" />
              Export
            </button>
          </>
        }
      />

      {/* 4 Live KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Total Restricted"
          value={stats.total}
          subtitle="Suspended & blocked"
          icon={UserX}
          color="rose"
        />
        <StatCard
          title="Suspended Accounts"
          value={stats.suspendedCount}
          subtitle="Temporary / admin pause"
          icon={ShieldAlert}
          color="amber"
        />
        <StatCard
          title="Blocked Accounts"
          value={stats.blockedCount}
          subtitle="Access blocked"
          icon={Ban}
          color="rose"
        />
        <StatCard
          title="Updated Today"
          value={stats.todayCount}
          subtitle="Modified today"
          icon={Clock}
          color="purple"
        />
      </div>

      {/* Search & Filter Bar */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-4 flex flex-col md:flex-row md:items-center justify-between gap-3">
        <SearchBar
          value={search}
          onChange={setSearch}
          placeholder="Search restricted users by name or email..."
          className="w-full md:w-80"
        />
        <div className="flex flex-wrap items-center gap-3">
          <FilterSelect
            label="Type"
            value={statusFilter}
            onChange={setStatusFilter}
            options={[
              { label: 'All Restricted', value: 'ALL_RESTRICTED' },
              { label: 'Suspended Only', value: 'SUSPENDED' },
              { label: 'Blocked Only', value: 'BLOCKED' },
            ]}
          />
          <FilterSelect
            label="Sort"
            value={sortOrder}
            onChange={setSortOrder}
            options={[
              { label: 'Newest First', value: 'newest' },
              { label: 'Oldest First', value: 'oldest' },
              { label: 'Alphabetical', value: 'alpha' },
            ]}
          />
        </div>
      </div>

      {/* Table */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl overflow-hidden shadow-xs">
        {loading ? (
          <LoadingSkeleton rows={6} columns={6} />
        ) : error ? (
          <ErrorState message={error} onRetry={() => fetchSuspended(true)} />
        ) : sortedUsers.length === 0 ? (
          <EmptyState
            icon={CheckCircle}
            title="No suspended or blocked users"
            description="All Chattrix user accounts are currently active and in good standing."
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-[var(--text-secondary)]">
              <thead className="bg-[var(--bg-muted)]/70 text-[11px] uppercase tracking-wider text-[var(--text-muted)] border-b border-[var(--border-main)]">
                <tr>
                  <th className="py-3.5 px-5 font-semibold">User</th>
                  <th className="py-3.5 px-5 font-semibold">Email</th>
                  <th className="py-3.5 px-5 font-semibold">Status</th>
                  <th className="py-3.5 px-5 font-semibold">Role</th>
                  <th className="py-3.5 px-5 font-semibold">Joined</th>
                  <th className="py-3.5 px-5 font-semibold">Last Login</th>
                  <th className="py-3.5 px-5 font-semibold text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--border-light)]">
                {sortedUsers.map((u) => (
                  <tr
                    key={u.id}
                    onClick={() => navigate(`/users/${u.id}`)}
                    className="hover:bg-[var(--bg-hover)] transition-colors cursor-pointer"
                  >
                    <td className="py-3.5 px-5">
                      <div className="flex items-center gap-3 min-w-0">
                        <Avatar
                          src={u.profile_image}
                          name={u.full_name || u.email}
                          email={u.email}
                          size="sm"
                        />
                        <div className="min-w-0">
                          <p className="font-semibold text-[var(--text-primary)] truncate">
                            {u.full_name || u.username || 'Chattrix User'}
                          </p>
                          {u.username && (
                            <p className="text-[11px] text-[var(--text-muted)] truncate">
                              @{u.username}
                            </p>
                          )}
                        </div>
                      </div>
                    </td>
                    <td className="py-3.5 px-5 truncate max-w-[200px]">{u.email}</td>
                    <td className="py-3.5 px-5">
                      <StatusBadge status={u.account_status} />
                    </td>
                    <td className="py-3.5 px-5">
                      <StatusBadge role={u.role} />
                    </td>
                    <td className="py-3.5 px-5 whitespace-nowrap">
                      {u.created_at ? new Date(u.created_at).toLocaleDateString() : '—'}
                    </td>
                    <td className="py-3.5 px-5 whitespace-nowrap text-[var(--text-muted)]">
                      {u.last_login_at ? new Date(u.last_login_at).toLocaleDateString() : 'Never'}
                    </td>
                    <td
                      className="py-3.5 px-5 text-right whitespace-nowrap"
                      onClick={(e) => e.stopPropagation()}
                    >
                      <div className="inline-flex items-center gap-1">
                        <button
                          type="button"
                          onClick={() => navigate(`/users/${u.id}`)}
                          className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--brand-primary)] hover:bg-[var(--bg-muted)] cursor-pointer"
                          title="View Details"
                        >
                          <Eye className="h-4 w-4" />
                        </button>
                        <a
                          href={`mailto:${u.email}`}
                          className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--info-text)] hover:bg-[var(--info-bg)]"
                          title="Send Email"
                        >
                          <Mail className="h-4 w-4" />
                        </a>
                        <button
                          type="button"
                          onClick={() => confirmReactivate(u)}
                          className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--success-text)] hover:bg-[var(--success-bg)] cursor-pointer"
                          title="Reactivate User"
                        >
                          <CheckCircle className="h-4 w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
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
