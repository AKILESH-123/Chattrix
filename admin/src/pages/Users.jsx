import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { 
  Plus, MoreVertical, Eye, Ban, CheckCircle, Trash2, 
  ShieldAlert, Mail, Calendar, MessageSquare, PhoneCall, 
  ExternalLink, User, Lock, Activity, Users as UsersIcon, Wifi
} from 'lucide-react';
import api from '../services/api';
import Avatar from '../components/Avatar';
import StatusBadge from '../components/StatusBadge';
import StatCard from '../components/StatCard';
import { PageHeader, SearchBar, FilterSelect } from '../components/PageHeader';
import { Drawer, ConfirmDialog, Modal } from '../components/Dialogs';
import { LoadingSkeleton, EmptyState, ErrorState } from '../components/StateFeedback';

export default function Users() {
  const navigate = useNavigate();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleting, setDeleting] = useState(false);
  const [toast, setToast] = useState(null);

  const showToast = (type, message) => {
    setToast({ type, message });
    setTimeout(() => setToast(null), 3500);
  };
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [roleFilter, setRoleFilter] = useState('');
  const [openMenuUserId, setOpenMenuUserId] = useState(null);
  const [metrics, setMetrics] = useState(null);

  useEffect(() => {
    const closeMenu = () => setOpenMenuUserId(null);
    window.addEventListener('click', closeMenu);
    return () => window.removeEventListener('click', closeMenu);
  }, []);

  useEffect(() => {
    api.get('/admin/dashboard')
      .then((res) => {
        if (res?.success) setMetrics(res.data?.metrics || null);
      })
      .catch(() => {});
  }, []);

  // User Drawer details state
  const [selectedUserId, setSelectedUserId] = useState(null);
  const [userDetails, setUserDetails] = useState(null);
  const [detailsLoading, setDetailsLoading] = useState(false);
  const [drawerTab, setDrawerTab] = useState('overview'); // 'overview' | 'activity' | 'calls' | 'reports'

  // Action Dialog state
  const [confirmDialog, setConfirmDialog] = useState({
    isOpen: false,
    title: '',
    description: '',
    confirmText: '',
    isDanger: false,
    action: null
  });

  // Add User Modal state
  const [addUserModalOpen, setAddUserModalOpen] = useState(false);
  const [newUserForm, setNewUserForm] = useState({
    email: '',
    fullName: '',
    role: 'USER',
    password: ''
  });

  const fetchUsers = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await api.get('/admin/users', { 
        params: { 
          search, 
          status: statusFilter || undefined 
        } 
      });
      if (res.success) {
        let list = res.data.users || [];
        if (roleFilter) {
          list = list.filter((u) => u.role === roleFilter);
        }
        setUsers(list);
      }
    } catch (err) {
      console.error('Failed to fetch users:', err);
      setError('Something went wrong while retrieving users from MySQL.');
    } finally {
      setLoading(false);
    }
  }, [search, statusFilter, roleFilter]);

  useEffect(() => {
    fetchUsers();
  }, [fetchUsers]);

  // Open User Detail Drawer and load comprehensive telemetry
  const openUserDetails = async (userId) => {
    setSelectedUserId(userId);
    setDetailsLoading(true);
    setDrawerTab('overview');
    try {
      const res = await api.get(`/admin/users/${userId}`);
      if (res.success) {
        setUserDetails(res.data);
      }
    } catch (err) {
      console.error('Failed to fetch user details:', err);
    } finally {
      setDetailsLoading(false);
    }
  };

  // Status mutation (Activate, Block, Suspend)
  const executeStatusChange = async (userId, newStatus) => {
    try {
      await api.put(`/admin/users/${userId}/status`, { status: newStatus });
      fetchUsers();
      if (selectedUserId === userId) {
        openUserDetails(userId);
      }
    } catch (err) {
      showToast('error', err.message || 'Failed to update user status');
    }
  };

  const confirmStatusChange = (user, newStatus) => {
    const isDanger = newStatus === 'BLOCKED' || newStatus === 'SUSPENDED';
    setConfirmDialog({
      isOpen: true,
      title: `${newStatus === 'ACTIVE' ? 'Activate' : 'Restrict'} User Account`,
      description: `Are you sure you want to mark ${user.full_name || user.email} as ${newStatus}? This will immediately ${isDanger ? 'revoke active sessions' : 'restore account privileges'}.`,
      confirmText: newStatus === 'ACTIVE' ? 'Activate Account' : 'Confirm Restriction',
      isDanger,
      action: () => executeStatusChange(user.id, newStatus)
    });
  };

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Page Header */}
      <PageHeader
        title="All Users"
        subtitle="Manage and monitor all Chattrix users in one place."
        icon={UsersIcon}
        actions={
          <button
            onClick={() => setAddUserModalOpen(true)}
            className="inline-flex items-center gap-2 px-4 py-2.5 bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] text-white text-xs font-semibold rounded-xl shadow-md shadow-purple-600/25 transition-all cursor-pointer"
          >
            <Plus className="h-4 w-4" />
            <span>Add User</span>
          </button>
        }
      />

      {/* KPI Sparkline Cards matching reference screenshot */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Total Users"
          value={metrics?.totalUsers ?? users.length}
          subtitle={`${metrics?.newUsersToday ?? 0} joined today`}
          icon={UsersIcon}
          color="purple"
        />
        <StatCard
          title="Active Users"
          value={metrics?.activeUsers ?? users.filter((u) => u.accountStatus === 'ACTIVE').length}
          subtitle="Active accounts"
          icon={Wifi}
          color="emerald"
        />
        <StatCard
          title="Total Calls"
          value={(metrics?.voiceCalls ?? 0) + (metrics?.videoCalls ?? 0)}
          subtitle={`${metrics?.voiceCalls ?? 0} voice • ${metrics?.videoCalls ?? 0} video`}
          icon={PhoneCall}
          color="indigo"
        />
        <StatCard
          title="Abuse Reports"
          value={metrics?.pendingReports ?? 0}
          subtitle="Pending review"
          icon={ShieldAlert}
          color="rose"
        />
      </div>

      {/* Filter and Search Bar */}
      <div className="glass-card rounded-2xl p-4 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <SearchBar
          value={search}
          onChange={setSearch}
          placeholder="Search by name, email, or username..."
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
              { label: 'Blocked', value: 'BLOCKED' },
              { label: 'Suspended', value: 'SUSPENDED' },
            ]}
          />
          <FilterSelect
            label="Role"
            value={roleFilter}
            onChange={setRoleFilter}
            options={[
              { label: 'All Roles', value: '' },
              { label: 'Admin', value: 'ADMIN' },
              { label: 'User', value: 'USER' },
            ]}
          />
        </div>
      </div>

      {/* Main Users Table */}
      <div className="glass-card rounded-2xl overflow-hidden">
        {loading ? (
          <LoadingSkeleton rows={6} columns={6} />
        ) : error ? (
          <ErrorState message={error} onRetry={fetchUsers} />
        ) : users.length === 0 ? (
          <EmptyState
            title="No users match your criteria"
            description="Try clearing search filters or add a new user."
            actionLabel="Reset Search"
            onAction={() => {
              setSearch('');
              setStatusFilter('');
              setRoleFilter('');
            }}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs sm:text-sm text-[var(--text-secondary)]">
              <thead className="bg-[var(--bg-muted)]/70 text-[11px] uppercase tracking-wider text-[var(--text-muted)] border-b border-[var(--border-main)]">
                <tr>
                  <th className="py-3.5 px-6 font-semibold">User</th>
                  <th className="py-3.5 px-6 font-semibold">Email</th>
                  <th className="py-3.5 px-6 font-semibold">Status</th>
                  <th className="py-3.5 px-6 font-semibold">Role</th>
                  <th className="py-3.5 px-6 font-semibold">Last Active</th>
                  <th className="py-3.5 px-6 font-semibold">Joined</th>
                  <th className="py-3.5 px-6 font-semibold text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--border-light)]">
                {users.map((u) => (
                  <tr
                    key={u.id}
                    className="hover:bg-[var(--bg-hover)] transition-colors group cursor-pointer"
                    onClick={() => navigate(`/users/${u.id}`)}
                  >
                    <td className="py-4 px-6">
                      <div className="flex items-center gap-3">
                        <Avatar src={u.avatar_url || u.profile_image} name={u.full_name} email={u.email} size="sm" />
                        <div>
                          <p className="font-semibold text-[var(--text-primary)] group-hover:text-[var(--brand-primary)] transition-colors">
                            {u.full_name || 'Anonymous User'}
                          </p>
                          <p className="text-xs text-[var(--text-muted)]">@{u.username || 'user'}</p>
                        </div>
                      </div>
                    </td>

                    <td className="py-4 px-6 text-[var(--text-secondary)] font-mono text-xs">
                      {u.email}
                    </td>

                    <td className="py-4 px-6">
                      <StatusBadge status={u.account_status} size="sm" />
                    </td>

                    <td className="py-4 px-6">
                      <StatusBadge role={u.role} />
                    </td>

                    <td className="py-4 px-6 text-xs text-[var(--text-muted)]">
                      {u.last_login_at ? new Date(u.last_login_at).toLocaleDateString() : 'Never'}
                    </td>

                    <td className="py-4 px-6 text-xs text-[var(--text-muted)]">
                      {new Date(u.created_at).toLocaleDateString()}
                    </td>

                    <td className="py-4 px-6 text-right relative" onClick={(e) => e.stopPropagation()}>
                      <div className="inline-flex items-center justify-end gap-1 relative">
                        <button
                          onClick={() => navigate(`/users/${u.id}`)}
                          className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--brand-primary)] hover:bg-[var(--bg-muted)] transition-colors cursor-pointer"
                          title="View Profile"
                        >
                          <Eye className="h-4 w-4" />
                        </button>

                        <button
                          type="button"
                          onClick={() =>
                            setOpenMenuUserId((prev) => (prev === u.id ? null : u.id))
                          }
                          className="p-1.5 rounded-lg text-[var(--text-muted)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-muted)] transition-colors cursor-pointer"
                          title="More Actions"
                          aria-label="More Actions"
                        >
                          <MoreVertical className="h-4 w-4" />
                        </button>

                        {openMenuUserId === u.id && (
                          <div className="absolute right-0 top-9 w-48 rounded-2xl bg-[var(--bg-card)] border border-[var(--border-main)] shadow-xl p-1.5 z-40 text-left">
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuUserId(null);
                                navigate(`/users/${u.id}`);
                              }}
                              className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-medium text-[var(--text-primary)] hover:bg-[var(--bg-hover)] cursor-pointer"
                            >
                              <Eye className="h-3.5 w-3.5 text-[var(--brand-primary)]" />
                              View Profile
                            </button>

                            <a
                              href={`mailto:${u.email}`}
                              onClick={() => setOpenMenuUserId(null)}
                              className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-medium text-[var(--text-primary)] hover:bg-[var(--bg-hover)]"
                            >
                              <Mail className="h-3.5 w-3.5 text-[var(--info-text)]" />
                              Send Email
                            </a>

                            {u.role !== 'ADMIN' && (
                              <>
                                <div className="my-1 border-t border-[var(--border-light)]" />
                                {u.account_status === 'ACTIVE' ? (
                                  <>
                                    <button
                                      type="button"
                                      onClick={() => {
                                        setOpenMenuUserId(null);
                                        confirmStatusChange(u, 'SUSPENDED');
                                      }}
                                      className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-semibold text-[var(--warning-text)] hover:bg-[var(--warning-bg)] transition-colors cursor-pointer"
                                    >
                                      <ShieldAlert className="h-3.5 w-3.5" />
                                      Suspend User
                                    </button>
                                    <button
                                      type="button"
                                      onClick={() => {
                                        setOpenMenuUserId(null);
                                        confirmStatusChange(u, 'BLOCKED');
                                      }}
                                      className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-semibold text-[var(--danger-text)] hover:bg-[var(--danger-bg)] transition-colors cursor-pointer"
                                    >
                                      <Ban className="h-3.5 w-3.5" />
                                      Block User
                                    </button>
                                  </>
                                ) : (
                                  <button
                                    type="button"
                                    onClick={() => {
                                      setOpenMenuUserId(null);
                                      confirmStatusChange(u, 'ACTIVE');
                                    }}
                                    className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-semibold text-[var(--success-text)] hover:bg-[var(--success-bg)] transition-colors cursor-pointer"
                                  >
                                    <CheckCircle className="h-3.5 w-3.5" />
                                    Reactivate User
                                  </button>
                                )}
                                <div className="my-1 border-t border-[var(--border-main)]" />
                                <button
                                  type="button"
                                  onClick={() => {
                                    setOpenMenuUserId(null);
                                    setDeleteTarget(u);
                                  }}
                                  className="w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-xs font-semibold text-rose-600 hover:bg-rose-50 transition-colors cursor-pointer"
                                >
                                  <Trash2 className="h-3.5 w-3.5" />
                                  Remove User
                                </button>
                              </>
                            )}
                          </div>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* User Details Drawer */}
      <Drawer
        isOpen={!!selectedUserId}
        onClose={() => {
          setSelectedUserId(null);
          setUserDetails(null);
        }}
        title="User Intelligence"
        width="max-w-xl"
      >
        {detailsLoading || !userDetails ? (
          <div className="space-y-4 animate-pulse">
            <div className="h-16 bg-slate-200 dark:bg-slate-800 rounded-2xl" />
            <div className="h-32 bg-slate-200 dark:bg-slate-800 rounded-2xl" />
          </div>
        ) : (
          <div className="space-y-6">
            {/* Header Profile Card */}
            <div className="p-4 rounded-2xl bg-[var(--bg-muted)] border border-[var(--border-main)] flex items-center justify-between">
              <div className="flex items-center gap-3">
                <Avatar src={userDetails.user.avatar_url || userDetails.user.profile_image} name={userDetails.user.full_name} email={userDetails.user.email} size="lg" />
                <div>
                  <h4 className="font-bold text-base text-[var(--text-primary)]">
                    {userDetails.user.full_name || 'Anonymous User'}
                  </h4>
                  <p className="text-xs text-[var(--text-muted)] font-mono">{userDetails.user.email}</p>
                  <p className="text-xs text-[var(--brand-primary)]">@{userDetails.user.username}</p>
                </div>
              </div>
              <StatusBadge status={userDetails.user.account_status} />
            </div>

            {/* Multi-Tab Selector */}
            <div className="flex border-b border-[var(--border-main)] text-xs font-semibold">
              {[
                { id: 'overview', label: 'Overview' },
                { id: 'activity', label: 'Sessions & Activity' },
                { id: 'reports', label: `Reports (${userDetails.reports?.length || 0})` }
              ].map((t) => (
                <button
                  key={t.id}
                  onClick={() => setDrawerTab(t.id)}
                  className={`pb-2.5 px-3 -mb-px transition-colors cursor-pointer ${
                    drawerTab === t.id
                      ? 'border-b-2 border-[var(--brand-primary)] text-[var(--brand-primary)] font-bold'
                      : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                  }`}
                >
                  {t.label}
                </button>
              ))}
            </div>

            {/* Tab: Overview */}
            {drawerTab === 'overview' && (
              <div className="space-y-6">
                <div className="grid grid-cols-2 gap-4">
                  <div className="p-3.5 rounded-xl border border-[var(--border-main)] glass-card">
                    <span className="text-[11px] text-[var(--text-muted)] block">Total Messages</span>
                    <span className="text-lg font-bold text-[var(--text-primary)]">
                      {userDetails.stats?.messageCount || 0}
                    </span>
                  </div>
                  <div className="p-3.5 rounded-xl border border-[var(--border-main)] glass-card">
                    <span className="text-[11px] text-[var(--text-muted)] block">Total Calls</span>
                    <span className="text-lg font-bold text-[var(--text-primary)]">
                      {userDetails.stats?.callCount || 0}
                    </span>
                  </div>
                  <div className="p-3.5 rounded-xl border border-[var(--border-main)] glass-card">
                    <span className="text-[11px] text-[var(--text-muted)] block">Active Conversations</span>
                    <span className="text-lg font-bold text-[var(--text-primary)]">
                      {userDetails.stats?.conversationCount || 0}
                    </span>
                  </div>
                  <div className="p-3.5 rounded-xl border border-[var(--border-main)] glass-card">
                    <span className="text-[11px] text-[var(--text-muted)] block">Abuse Reports</span>
                    <span className="text-lg font-bold text-rose-600">
                      {userDetails.stats?.reportsCount || 0}
                    </span>
                  </div>
                </div>

                <div className="space-y-3 text-xs">
                  <h5 className="font-semibold text-[var(--text-primary)] uppercase tracking-wider text-[11px]">
                    Account Metadata
                  </h5>
                  <div className="p-4 rounded-xl bg-[var(--bg-muted)]/50 border border-[var(--border-main)] space-y-2">
                    <div className="flex justify-between py-1 border-b border-[var(--border-light)]">
                      <span className="text-[var(--text-secondary)]">User UUID</span>
                      <span className="font-mono text-[var(--text-primary)] truncate max-w-[200px]">
                        {userDetails.user.uuid}
                      </span>
                    </div>
                    <div className="flex justify-between py-1 border-b border-[var(--border-light)]">
                      <span className="text-[var(--text-secondary)]">Registration Date</span>
                      <span className="text-[var(--text-primary)]">
                        {new Date(userDetails.user.created_at).toLocaleString()}
                      </span>
                    </div>
                    <div className="flex justify-between py-1">
                      <span className="text-[var(--text-secondary)]">Last Authenticated</span>
                      <span className="text-[var(--text-primary)]">
                        {userDetails.user.last_login_at
                          ? new Date(userDetails.user.last_login_at).toLocaleString()
                          : 'Never'}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Status Action Buttons */}
                {userDetails.user.role !== 'ADMIN' && (
                  <div className="pt-4 border-t border-[var(--border-main)] flex gap-3">
                    {userDetails.user.account_status === 'ACTIVE' ? (
                      <button
                        onClick={() => confirmStatusChange(userDetails.user, 'BLOCKED')}
                        className="flex-1 py-2.5 px-4 bg-rose-600 hover:bg-rose-500 text-white font-medium rounded-xl text-xs transition-colors cursor-pointer"
                      >
                        Block Account
                      </button>
                    ) : (
                      <button
                        onClick={() => confirmStatusChange(userDetails.user, 'ACTIVE')}
                        className="flex-1 py-2.5 px-4 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-xl text-xs transition-colors cursor-pointer"
                      >
                        Restore Account
                      </button>
                    )}
                  </div>
                )}
              </div>
            )}

            {/* Tab: Activity & Sessions */}
            {drawerTab === 'activity' && (
              <div className="space-y-4">
                <h5 className="font-semibold text-[var(--text-primary)] text-xs uppercase tracking-wider">
                  Active Sessions ({userDetails.sessions?.length || 0})
                </h5>
                {userDetails.sessions?.length === 0 ? (
                  <p className="text-xs text-[var(--text-muted)]">No active sessions found.</p>
                ) : (
                  <div className="space-y-2 max-h-72 overflow-y-auto">
                    {userDetails.sessions.map((s, idx) => (
                      <div
                        key={idx}
                        className="p-3 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] flex items-center justify-between text-xs"
                      >
                        <div>
                          <p className="font-medium text-[var(--text-primary)]">
                            {s.device_name || 'Standard Web Client'}
                          </p>
                          <p className="text-[11px] text-[var(--text-muted)] font-mono">IP: {s.ip_address || '127.0.0.1'}</p>
                        </div>
                        <span className="text-[11px] text-[var(--text-muted)]">
                          {new Date(s.created_at).toLocaleDateString()}
                        </span>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}

            {/* Tab: Reports */}
            {drawerTab === 'reports' && (
              <div className="space-y-4">
                <h5 className="font-semibold text-[var(--text-primary)] text-xs uppercase tracking-wider">
                  Abuse Reports Filed Against User
                </h5>
                {userDetails.reports?.length === 0 ? (
                  <p className="text-xs text-[var(--text-muted)]">No abuse reports filed against this user.</p>
                ) : (
                  <div className="space-y-3">
                    {userDetails.reports.map((rep) => (
                      <div
                        key={rep.id}
                        className="p-3.5 rounded-xl border border-rose-200 dark:border-rose-900/50 bg-rose-50/50 dark:bg-rose-950/20 text-xs space-y-1.5"
                      >
                        <div className="flex justify-between items-center">
                          <span className="font-bold text-rose-700 dark:text-rose-400">{rep.reason}</span>
                          <StatusBadge status={rep.status} size="sm" />
                        </div>
                        <p className="text-[var(--text-secondary)]">{rep.description || 'No description provided'}</p>
                        <span className="text-[10px] text-[var(--text-muted)] block">
                          Reported on {new Date(rep.created_at).toLocaleDateString()}
                        </span>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </Drawer>

      {/* Add User Modal */}
      <Modal
        isOpen={addUserModalOpen}
        onClose={() => setAddUserModalOpen(false)}
        title="Add New User Account"
      >
        <form
          onSubmit={async (e) => {
            e.preventDefault();
            showToast('success', 'User registration is performed via the Chattrix mobile app or auth APIs.');
            setAddUserModalOpen(false);
          }}
          className="space-y-4"
        >
          <div>
            <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-1.5">
              Full Name
            </label>
            <input
              type="text"
              required
              value={newUserForm.fullName}
              onChange={(e) => setNewUserForm({ ...newUserForm, fullName: e.target.value })}
              placeholder="e.g. John Doe"
              className="w-full px-3.5 py-2.5 bg-[var(--bg-muted)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-1.5">
              Email / Gmail
            </label>
            <input
              type="email"
              required
              value={newUserForm.email}
              onChange={(e) => setNewUserForm({ ...newUserForm, email: e.target.value })}
              placeholder="user@gmail.com"
              className="w-full px-3.5 py-2.5 bg-[var(--bg-muted)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-[var(--text-primary)] uppercase tracking-wider mb-1.5">
              Initial Password
            </label>
            <input
              type="password"
              required
              value={newUserForm.password}
              onChange={(e) => setNewUserForm({ ...newUserForm, password: e.target.value })}
              placeholder="••••••••••••"
              className="w-full px-3.5 py-2.5 bg-[var(--bg-muted)] border border-[var(--border-main)] rounded-xl text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
            />
          </div>

          <div className="flex justify-end gap-3 pt-4 border-t border-[var(--border-main)]">
            <button
              type="button"
              onClick={() => setAddUserModalOpen(false)}
              className="px-4 py-2 text-xs font-medium text-[var(--text-secondary)] hover:bg-[var(--bg-muted)] rounded-xl transition-colors cursor-pointer"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="px-4 py-2 text-xs font-medium text-white bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] rounded-xl transition-colors cursor-pointer"
            >
              Create Account
            </button>
          </div>
        </form>
      </Modal>

      {/* Confirmation Dialog */}
      <ConfirmDialog
        isOpen={confirmDialog.isOpen}
        onClose={() => setConfirmDialog({ ...confirmDialog, isOpen: false })}
        onConfirm={confirmDialog.action || (() => {})}
        title={confirmDialog.title}
        description={confirmDialog.description}
        confirmText={confirmDialog.confirmText}
        isDanger={confirmDialog.isDanger}
      />
      {/* Confirm Remove User Modal */}
      <ConfirmDialog
        isOpen={!!deleteTarget}
        onClose={() => !deleting && setDeleteTarget(null)}
        title={`Remove "${deleteTarget?.full_name || deleteTarget?.email || 'User'}"?`}
        message="This will permanently delete their account from the database, remove them from other users' contacts, and they will need to sign up again."
        confirmText={deleting ? 'Removing...' : 'Remove Permanently'}
        variant="danger"
        loading={deleting}
        onConfirm={async () => {
          if (!deleteTarget) return;
          const target = deleteTarget;
          const label = target.full_name || target.email;
          setDeleting(true);
          try {
            await api.delete(`/admin/users/${target.id}`);
            setUsers((prev) => prev.filter((item) => item.id !== target.id));
            if (selectedUserId === target.id) {
              setSelectedUserId(null);
              setUserDetails(null);
            }
            setDeleteTarget(null);
            showToast('success', `User "${label}" permanently removed.`);
          } catch (err) {
            setDeleteTarget(null);
            showToast('error', err.message || 'Failed to remove user.');
          } finally {
            setDeleting(false);
          }
        }}
      />

      {/* Animated Toast Notification */}
      {toast && (
        <div
          className={`fixed bottom-6 right-6 z-[120] px-4 py-3 rounded-2xl shadow-xl border text-xs font-semibold flex items-center gap-2.5 animate-fade-in ${
            toast.type === 'success'
              ? 'bg-emerald-50 border-emerald-200 text-emerald-700'
              : 'bg-rose-50 border-rose-200 text-rose-700'
          }`}
        >
          {toast.type === 'success' ? (
            <CheckCircle className="h-4 w-4 shrink-0" />
          ) : (
            <ShieldAlert className="h-4 w-4 shrink-0" />
          )}
          <span>{toast.message}</span>
        </div>
      )}
    </div>
  );
}
