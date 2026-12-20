import React, { useState, useEffect, useCallback } from 'react';
import { 
  ShieldAlert, CheckCircle, XCircle, AlertTriangle, 
  Ban, UserX, Clock, MessageSquare, ShieldCheck, 
  Eye, FileText
} from 'lucide-react';
import api from '../services/api';
import StatCard from '../components/StatCard';
import StatusBadge from '../components/StatusBadge';
import { PageHeader, SearchBar, FilterSelect } from '../components/PageHeader';
import { Drawer, ConfirmDialog } from '../components/Dialogs';
import { LoadingSkeleton, EmptyState, ErrorState } from '../components/StateFeedback';
import Avatar from '../components/Avatar';

export default function Reports() {
  const [reports, setReports] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [reasonFilter, setReasonFilter] = useState('');

  // Selected Report for moderation inspection drawer
  const [selectedReport, setSelectedReport] = useState(null);
  const [adminNotes, setAdminNotes] = useState('');

  // Action Dialog state
  const [confirmDialog, setConfirmDialog] = useState({
    isOpen: false,
    title: '',
    description: '',
    confirmText: '',
    isDanger: false,
    action: null
  });

  const fetchReports = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await api.get('/admin/reports');
      if (res.success) {
        setReports(res.data.reports || []);
      }
    } catch (err) {
      console.error('Failed to fetch reports:', err);
      setError('Unable to load abuse reports from MySQL.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchReports();
  }, [fetchReports]);

  // Moderation status updates
  const handleUpdateStatus = async (reportId, newStatus, notes = null) => {
    try {
      await api.put(`/admin/reports/${reportId}`, {
        status: newStatus,
        adminNotes: notes || adminNotes
      });
      fetchReports();
      setSelectedReport(null);
    } catch (err) {
      alert(err.message || 'Failed to update report status');
    }
  };

  const confirmAction = (report, newStatus, isDestructive = false) => {
    setConfirmDialog({
      isOpen: true,
      title: `${newStatus} Moderation Report`,
      description: `Are you sure you want to change report #${report.id} to ${newStatus}?`,
      confirmText: `Confirm ${newStatus}`,
      isDanger: isDestructive,
      action: () => handleUpdateStatus(report.id, newStatus)
    });
  };

  // Filter reports locally
  let filtered = reports;
  if (search) {
    const q = search.toLowerCase();
    filtered = filtered.filter(
      (r) =>
        (r.reporter_name && r.reporter_name.toLowerCase().includes(q)) ||
        (r.reported_name && r.reported_name.toLowerCase().includes(q)) ||
        (r.reason && r.reason.toLowerCase().includes(q))
    );
  }
  if (statusFilter) {
    filtered = filtered.filter((r) => r.status === statusFilter);
  }
  if (reasonFilter) {
    filtered = filtered.filter((r) => r.reason === reasonFilter);
  }

  // Count aggregates
  const pendingCount = reports.filter((r) => r.status === 'PENDING').length;
  const reviewingCount = reports.filter((r) => r.status === 'REVIEWING').length;
  const resolvedCount = reports.filter((r) => r.status === 'RESOLVED').length;
  const dismissedCount = reports.filter((r) => r.status === 'DISMISSED').length;

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Page Header */}
      <PageHeader
        title="Reports"
        subtitle="Review and manage reported users, abusive messaging, and spam submissions"
        actions={
          <div className="flex items-center gap-2 px-3 py-1.5 rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200/80 dark:border-rose-800/40 text-xs font-semibold text-rose-600 dark:text-rose-400">
            <ShieldAlert className="h-4 w-4" />
            <span>{pendingCount} Pending Action</span>
          </div>
        }
      />

      {/* Metric Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
        <StatCard
          title="Pending"
          value={pendingCount}
          change={pendingCount > 0 ? `+${pendingCount}` : 0}
          period="requiring review"
          icon={AlertTriangle}
          gradient="from-amber-600 to-orange-600"
          sparklineData={[4, 5, 3, 6, 8, 5, 4, pendingCount || 2]}
        />
        <StatCard
          title="Under Review"
          value={reviewingCount}
          change={reviewingCount}
          period="in investigation"
          icon={Clock}
          gradient="from-purple-600 to-indigo-600"
          sparklineData={[2, 3, 2, 4, 3, 2, 4, reviewingCount || 1]}
        />
        <StatCard
          title="Resolved"
          value={resolvedCount}
          change={resolvedCount}
          period="action completed"
          icon={CheckCircle}
          gradient="from-emerald-600 to-teal-600"
          sparklineData={[10, 12, 14, 18, 20, 24, 28, resolvedCount || 30]}
        />
        <StatCard
          title="Dismissed"
          value={dismissedCount}
          change={dismissedCount}
          period="rejected / false reports"
          icon={XCircle}
          gradient="from-slate-600 to-slate-800"
          sparklineData={[5, 6, 4, 7, 5, 6, 8, dismissedCount || 10]}
        />
      </div>

      {/* Filter and Search Bar */}
      <div className="glass-card rounded-2xl p-4 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <SearchBar
          value={search}
          onChange={setSearch}
          placeholder="Search reporter or reported user..."
          className="w-full md:w-80"
        />

        <div className="flex flex-wrap items-center gap-3">
          <FilterSelect
            label="Status"
            value={statusFilter}
            onChange={setStatusFilter}
            options={[
              { label: 'All Statuses', value: '' },
              { label: 'Pending', value: 'PENDING' },
              { label: 'Reviewing', value: 'REVIEWING' },
              { label: 'Resolved', value: 'RESOLVED' },
              { label: 'Dismissed', value: 'DISMISSED' },
            ]}
          />
          <FilterSelect
            label="Reason"
            value={reasonFilter}
            onChange={setReasonFilter}
            options={[
              { label: 'All Reasons', value: '' },
              { label: 'Spam', value: 'SPAM' },
              { label: 'Harassment', value: 'HARASSMENT' },
              { label: 'Abuse', value: 'ABUSE' },
              { label: 'Impersonation', value: 'IMPERSONATION' },
              { label: 'Suspicious Activity', value: 'SUSPICIOUS_ACTIVITY' },
            ]}
          />
        </div>
      </div>

      {/* Moderation Table */}
      <div className="glass-card rounded-2xl overflow-hidden">
        {loading ? (
          <LoadingSkeleton rows={5} columns={6} />
        ) : error ? (
          <ErrorState message={error} onRetry={fetchReports} />
        ) : filtered.length === 0 ? (
          <EmptyState
            title="No reports match your filters"
            description="All user reports have been moderated or no matching entries were found."
            actionLabel="Clear Filters"
            onAction={() => {
              setSearch('');
              setStatusFilter('');
              setReasonFilter('');
            }}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs sm:text-sm text-[var(--text-secondary)]">
              <thead className="bg-[var(--bg-muted)]/70 text-[11px] uppercase tracking-wider text-[var(--text-muted)] border-b border-[var(--border-main)]">
                <tr>
                  <th className="py-3.5 px-6 font-semibold">Reporter</th>
                  <th className="py-3.5 px-6 font-semibold">Reported User</th>
                  <th className="py-3.5 px-6 font-semibold">Reason</th>
                  <th className="py-3.5 px-6 font-semibold">Status</th>
                  <th className="py-3.5 px-6 font-semibold">Created</th>
                  <th className="py-3.5 px-6 font-semibold text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--border-light)]">
                {filtered.map((r) => (
                  <tr
                    key={r.id}
                    onClick={() => {
                      setSelectedReport(r);
                      setAdminNotes(r.admin_notes || '');
                    }}
                    className="hover:bg-[var(--bg-hover)] transition-colors group cursor-pointer"
                  >
                    <td className="py-4 px-6">
                      <div className="flex items-center gap-2">
                        <Avatar name={r.reporter_name} size="xs" />
                        <span className="font-medium text-[var(--text-primary)]">
                          {r.reporter_name || 'Anonymous'}
                        </span>
                      </div>
                    </td>

                    <td className="py-4 px-6">
                      <div className="flex items-center gap-2">
                        <Avatar name={r.reported_name} size="xs" />
                        <span className="font-semibold text-rose-600 dark:text-rose-400">
                          {r.reported_name || 'Flagged User'}
                        </span>
                      </div>
                    </td>

                    <td className="py-4 px-6">
                      <span className="inline-block px-2.5 py-0.5 rounded-md text-xs font-semibold bg-purple-50 text-[var(--brand-primary)] border border-purple-200 dark:bg-purple-950/40 dark:border-purple-800/40">
                        {r.reason}
                      </span>
                    </td>

                    <td className="py-4 px-6">
                      <StatusBadge status={r.status} size="sm" />
                    </td>

                    <td className="py-4 px-6 text-xs text-[var(--text-muted)]">
                      {new Date(r.created_at).toLocaleDateString()}
                    </td>

                    <td className="py-4 px-6 text-right" onClick={(e) => e.stopPropagation()}>
                      <div className="flex items-center justify-end gap-1.5">
                        <button
                          onClick={() => {
                            setSelectedReport(r);
                            setAdminNotes(r.admin_notes || '');
                          }}
                          className="px-2.5 py-1 text-xs font-medium text-[var(--brand-primary)] bg-[var(--brand-light)] hover:bg-[var(--brand-border)] rounded-lg transition-colors cursor-pointer"
                        >
                          Review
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

      {/* Moderation Detail Drawer */}
      <Drawer
        isOpen={!!selectedReport}
        onClose={() => setSelectedReport(null)}
        title="Moderation Case Review"
        width="max-w-lg"
      >
        {selectedReport && (
          <div className="space-y-6">
            <div className="p-4 rounded-2xl bg-[var(--bg-muted)] border border-[var(--border-main)] flex items-center justify-between">
              <div>
                <span className="text-[10px] uppercase font-bold text-[var(--text-muted)]">Case ID</span>
                <p className="font-bold text-sm text-[var(--text-primary)]">#REP-{selectedReport.id}</p>
              </div>
              <StatusBadge status={selectedReport.status} />
            </div>

            {/* Reporter & Reported Profile */}
            <div className="grid grid-cols-2 gap-4">
              <div className="p-3.5 rounded-xl border border-[var(--border-main)] glass-card">
                <span className="text-[11px] text-[var(--text-muted)] block mb-1">Reporter</span>
                <p className="font-semibold text-xs text-[var(--text-primary)]">{selectedReport.reporter_name || 'User'}</p>
                <p className="text-[11px] text-[var(--text-muted)]">@{selectedReport.reporter_username || 'user'}</p>
              </div>
              <div className="p-3.5 rounded-xl border border-rose-200 dark:border-rose-900/50 bg-rose-50/30 dark:bg-rose-950/20">
                <span className="text-[11px] text-rose-600 dark:text-rose-400 block mb-1">Reported Target</span>
                <p className="font-bold text-xs text-rose-700 dark:text-rose-400">{selectedReport.reported_name || 'Flagged User'}</p>
                <p className="text-[11px] text-rose-500">@{selectedReport.reported_username || 'target'}</p>
              </div>
            </div>

            {/* Description & Evidence */}
            <div className="space-y-2">
              <h5 className="font-semibold text-[var(--text-primary)] text-xs uppercase tracking-wider">
                Infraction Details
              </h5>
              <div className="p-4 rounded-xl bg-[var(--bg-muted)]/70 border border-[var(--border-main)] space-y-3 text-xs">
                <div>
                  <span className="text-[var(--text-muted)] block text-[11px]">Primary Category:</span>
                  <span className="font-bold text-[var(--text-primary)]">{selectedReport.reason}</span>
                </div>
                <div>
                  <span className="text-[var(--text-muted)] block text-[11px]">Report Description:</span>
                  <p className="text-[var(--text-secondary)] mt-1">{selectedReport.description || 'No descriptive comments supplied.'}</p>
                </div>
                {selectedReport.reported_message_text && (
                  <div className="pt-2 border-t border-[var(--border-light)]">
                    <span className="text-[var(--text-muted)] block text-[11px] mb-1">Attached Message Transcript:</span>
                    <div className="p-2.5 rounded-lg bg-[var(--bg-card)] border border-[var(--border-main)] font-mono text-[11px] text-slate-800 dark:text-slate-200">
                      "{selectedReport.reported_message_text}"
                    </div>
                  </div>
                )}
              </div>
            </div>

            {/* Admin Moderation Notes */}
            <div className="space-y-2">
              <label className="font-semibold text-[var(--text-primary)] text-xs uppercase tracking-wider block">
                Internal Reviewer Notes
              </label>
              <textarea
                rows={3}
                value={adminNotes}
                onChange={(e) => setAdminNotes(e.target.value)}
                placeholder="Log internal notes regarding this moderation decision..."
                className="w-full p-3 rounded-xl bg-[var(--bg-muted)] border border-[var(--border-main)] text-xs text-[var(--text-primary)] focus:outline-none focus:border-[var(--brand-primary)]"
              />
            </div>

            {/* Moderation Actions */}
            <div className="pt-4 border-t border-[var(--border-main)] space-y-3">
              <h5 className="font-semibold text-[var(--text-primary)] text-xs uppercase tracking-wider">
                Execute Moderation Action
              </h5>
              <div className="grid grid-cols-2 gap-3">
                <button
                  onClick={() => confirmAction(selectedReport, 'RESOLVED')}
                  className="py-2.5 px-3 bg-emerald-600 hover:bg-emerald-500 text-white rounded-xl text-xs font-semibold shadow-sm transition-colors cursor-pointer"
                >
                  Resolve Case
                </button>
                <button
                  onClick={() => confirmAction(selectedReport, 'DISMISSED')}
                  className="py-2.5 px-3 bg-slate-200 dark:bg-slate-800 hover:bg-slate-300 dark:hover:bg-slate-700 text-[var(--text-primary)] rounded-xl text-xs font-semibold transition-colors cursor-pointer"
                >
                  Dismiss / Invalid
                </button>
              </div>
            </div>
          </div>
        )}
      </Drawer>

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
    </div>
  );
}
