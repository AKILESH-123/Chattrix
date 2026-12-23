import React, { useState, useEffect, useCallback, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  BadgeCheck,
  UserCheck,
  UserPlus,
  UserX,
  RefreshCw,
  Download,
  Eye,
  Mail,
  ShieldAlert,
  CheckCircle,
} from 'lucide-react';
import api from '../services/api';
import Avatar from '../components/Avatar';
import StatusBadge from '../components/StatusBadge';
import StatCard from '../components/StatCard';
import { PageHeader, SearchBar, FilterSelect } from '../components/PageHeader';
import { ConfirmDialog } from '../components/Dialogs';
import { LoadingSkeleton, EmptyState, ErrorState } from '../components/StateFeedback';

export default function VerifiedUsers() {
  const navigate = useNavigate();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [sortOrder, setSortOrder] = useState('newest');
  const [confirmDialog, setConfirmDialog] = useState({
    isOpen: false,
    title: '',
    description: '',
    confirmText: '',
    isDanger: false,
    action: null,
  });

  const fetchVerified = useCallback(async (isManual = false) => {
    if (isManual) setRefreshing(true);
    try {
      const res = await api.get('/admin/users', {
        params: {
          search: search || undefined,
          status: statusFilter || undefined,
        },
      });
      const payload = res?.data?.data || res?.data;
      const all = payload?.users || (Array.isArray(payload) ? payload : []);
      const verified = all.filter(
        (u) => u.is_email_verified === 1 || u.is_email_verified === true
      );
      setUsers(verified);
      setError(null);
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Failed to load verified users.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, [search, statusFilter]);

  useEffect(() => {
    fetchVerified(false);
  }, [fetchVerified]);

  const sortedUsers = useMemo(() => {
    const copy = [...users];
    copy.sort((a, b) => {
      if (sortOrder === 'alpha') {
        return (a.full_name || a.email || '').localeCompare(b.full_name || b.email || '');
      }
      const tA = new Date(a.created_at || 0).getTime();
      const tB = new Date(b.created_at || 0).getTime();
      return sortOrder === 'newest' ? tB - tA : tA - tB;
    });
    return copy;
  }, [users, sortOrder]);

  const stats = useMemo(() => {
    const todayStr = new Date().toDateString();
    let todayCount = 0;
    let activeCount = 0;
    let suspendedCount = 0;

    for (const u of users) {
      if (u.created_at && new Date(u.created_at).toDateString() === todayStr) todayCount++;
      if (u.account_status === 'ACTIVE') activeCount++;
      if (u.account_status === 'SUSPENDED' || u.account_status === 'BLOCKED') suspendedCount++;
    }
    return { total: users.length, todayCount, activeCount, suspendedCount };
  }, [users]);

  const handleStatusChange = async (userId, newStatus) => {
    try {
      await api.put(`/admin/users/${userId}/status`, { status: newStatus });
      fetchVerified(true);
    } catch (err) {
      alert(err.response?.data?.message || err.message || 'Failed to update status.');
    }
  };

  const confirmStatus = (user, newStatus) => {
    const isDanger = newStatus !== 'ACTIVE';
    setConfirmDialog({
      isOpen: true,
      title: newStatus === 'ACTIVE' ? 'Reactivate Account' : 'Restrict User Account',
      description: `Are you sure you want to mark ${user.full_name || user.email} as ${newStatus}? This will immediately ${isDanger ? 'revoke active sessions' : 'restore account access'}.`,
      confirmText: newStatus === 'ACTIVE' ? 'Reactivate' : 'Confirm Restriction',
      isDanger,
      action: () => handleStatusChange(user.id, newStatus),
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
    a.download = `chattrix-verified-users-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Verified Users"
        subtitle="Manage and monitor all verified Chattrix users."
        icon={BadgeCheck}
        actions={
          <>
            <button
              type="button"
              onClick={() => fetchVerified(true)}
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
              Export Users
            </button>
          </>
        }
      />

      {/* 4 Live KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Total Verified Users"
          value={stats.total}
          subtitle="Email verified accounts"
          icon={BadgeCheck}
          color="purple"
        />
        <StatCard
          title="Verified Today"
          value={stats.todayCount}
          subtitle="Joined & verified today"
          icon={UserPlus}
          color="indigo"
        />
        <StatCard
          title="Active Verified"
          value={stats.activeCount}
          subtitle="Currently active"
          icon={UserCheck}
          color="emerald"
        />
        <StatCard
          title="Restricted Verified"
          value={stats.suspendedCount}
          subtitle="Suspended or blocked"
          icon={UserX}
          color="rose"
        />
      </div>

      {/* Search & Filter Bar */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-4 flex flex-col md:flex-row md:items-center justify-between gap-3">
        <SearchBar
          value={search}
          onChange={setSearch}
          placeholder="Search verified users by name or email..."
          className="w-full md:w-80"
        />
        <div className="flex flex-wrap items-center gap-3">
          <FilterSelect
            label="Status"
            value={statusFilter}
            onChange={setStatusFilter}
            options={[
              { label: 'All Statuses', value: '' },
              { label: 'Active', value: 'ACTIVE' },
              { label: 'Suspended', value: 'SUSPENDED' },
              { label: 'Blocked', value: 'BLOCKED' },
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
          <ErrorState message={error} onRetry={() => fetchVerified(true)} />
        ) : sortedUsers.length === 0 ? (
          <EmptyState
            icon={BadgeCheck}
            title="No verified users found"
            description="No verified user accounts match your current search or filter."
            actionLabel="Clear Filters"
            onAction={() => {
              setSearch('');
              setStatusFilter('');
            }}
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
                  <th className="py-3.5 px-5 font-semibold">Last Active</th>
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
                          <div className="flex items-center gap-1.5">
                            <p className="font-semibold text-[var(--text-primary)] truncate">
                              {u.full_name || u.username || 'Chattrix User'}
                            </p>
                            <BadgeCheck className="h-3.5 w-3.5 text-emerald-500 shrink-0" />
                          </div>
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
                          title="View Profile"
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
                        {u.role !== 'ADMIN' &&
                          (u.account_status === 'ACTIVE' ? (
                            <button
                              type="button"
                              onClick={() => confirmStatus(u, 'SUSPENDED')}
                              className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--warning-text)] hover:bg-[var(--warning-bg)] cursor-pointer"
                              title="Suspend User"
                            >
                              <ShieldAlert className="h-4 w-4" />
                            </button>
                          ) : (
                            <button
                              type="button"
                              onClick={() => confirmStatus(u, 'ACTIVE')}
                              className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--success-text)] hover:bg-[var(--success-bg)] cursor-pointer"
                              title="Reactivate User"
                            >
                              <CheckCircle className="h-4 w-4" />
                            </button>
                          ))}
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
