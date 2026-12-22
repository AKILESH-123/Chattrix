import React, { useEffect, useState, useCallback } from 'react';
import {
  Database,
  RefreshCw,
  CheckCircle2,
  AlertTriangle,
  Clock,
  HardDrive,
  Table2,
  Activity,
} from 'lucide-react';
import api from '../services/api';
import { PageHeader } from '../components/PageHeader';
import StatCard from '../components/StatCard';
import { LoadingState, ErrorState } from '../components/StateFeedback';

function formatBytes(bytes) {
  if (!bytes || bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB'];
  const i = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
  return `${(bytes / Math.pow(1024, i)).toFixed(i === 0 ? 0 : 2)} ${units[i]}`;
}

export default function DatabaseHealth() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [autoRefresh, setAutoRefresh] = useState(true);

  const fetchHealth = useCallback(async (isManual = false) => {
    if (isManual) setRefreshing(true);
    try {
      const res = await api.get('/admin/database');
      if (res.data?.success) {
        setData(res.data.data);
        setError(null);
      } else {
        setError(res.data?.message || 'Failed to load database health');
      }
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Unable to reach database health endpoint');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    fetchHealth(false);
  }, [fetchHealth]);

  useEffect(() => {
    if (!autoRefresh) return;
    const id = setInterval(() => fetchHealth(false), 30000);
    return () => clearInterval(id);
  }, [autoRefresh, fetchHealth]);

  if (loading) {
    return <LoadingState message="Checking database health and schema..." />;
  }

  if (error && !data) {
    return <ErrorState message={error} onRetry={() => fetchHealth(true)} />;
  }

  const healthy = data?.schemaHealth?.healthy;
  const missingTables = data?.schemaHealth?.missingTables || [];
  const missingColumns = data?.schemaHealth?.missingColumns || [];

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <PageHeader
          title="Database Health"
          subtitle="Live read-only diagnostics for your TiDB / MySQL database and schema."
        />
        <div className="flex items-center gap-2">
          <label className="inline-flex items-center gap-2 px-3 py-2 rounded-xl text-xs font-medium bg-[var(--bg-card)] border border-[var(--border-main)] text-[var(--text-secondary)] cursor-pointer">
            <input
              type="checkbox"
              checked={autoRefresh}
              onChange={(e) => setAutoRefresh(e.target.checked)}
              className="accent-[#7047EB]"
            />
            Auto (30s)
          </label>
          <button
            onClick={() => fetchHealth(true)}
            disabled={refreshing}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-semibold bg-[#7047EB] hover:bg-[#5633C8] text-white transition-colors disabled:opacity-60 cursor-pointer"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${refreshing ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        </div>
      </div>

      {/* Top KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Connection Status"
          value={data?.status === 'connected' ? 'Connected' : 'Error'}
          subtitle={`${data?.provider} • ${data?.database}`}
          icon={Database}
          color={data?.status === 'connected' ? 'emerald' : 'rose'}
        />
        <StatCard
          title="Query Latency"
          value={`${data?.latencyMs ?? 0} ms`}
          subtitle={`Version ${data?.version || 'Unknown'}`}
          icon={Activity}
          color="purple"
        />
        <StatCard
          title="Total Tables"
          value={data?.tableCount ?? 0}
          subtitle={`${data?.schemaHealth?.requiredTablesCount ?? 0} core required`}
          icon={Table2}
          color="indigo"
        />
        <StatCard
          title="Storage Size"
          value={formatBytes(data?.totalSizeBytes)}
          subtitle={`Pool limit: ${data?.pool?.connectionLimit ?? 10}`}
          icon={HardDrive}
          color="amber"
        />
      </div>

      {/* Schema & Migration Health */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-5">
        <div className="flex items-center justify-between gap-3 mb-3">
          <div className="flex items-center gap-2.5">
            {healthy ? (
              <CheckCircle2 className="h-5 w-5 text-emerald-500" />
            ) : (
              <AlertTriangle className="h-5 w-5 text-amber-500" />
            )}
            <h2 className="text-sm font-bold text-[var(--text-primary)]">
              Schema & Migration Consistency
            </h2>
          </div>
          {data?.checkedAt && (
            <span className="inline-flex items-center gap-1.5 text-[11px] text-[var(--text-muted)]">
              <Clock className="h-3.5 w-3.5" />
              Updated {new Date(data.checkedAt).toLocaleTimeString()}
            </span>
          )}
        </div>

        {healthy ? (
          <p className="text-xs text-[var(--text-secondary)]">
            All required Chattrix tables and migrated columns are present in <strong>{data.database}</strong>.
          </p>
        ) : (
          <div className="space-y-2 text-xs">
            {missingTables.length > 0 && (
              <div className="p-3 rounded-xl bg-rose-50 dark:bg-rose-950/30 border border-rose-200 dark:border-rose-900/50 text-rose-700 dark:text-rose-300">
                <strong>Missing tables:</strong> {missingTables.join(', ')}
              </div>
            )}
            {missingColumns.length > 0 && (
              <div className="p-3 rounded-xl bg-amber-50 dark:bg-amber-950/30 border border-amber-200 dark:border-amber-900/50 text-amber-700 dark:text-amber-300">
                <strong>Missing columns:</strong> {missingColumns.join(', ')}
              </div>
            )}
          </div>
        )}
      </div>

      {/* Table Inventory */}
      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl overflow-hidden">
        <div className="px-5 py-4 border-b border-[var(--border-main)]">
          <h2 className="text-sm font-bold text-[var(--text-primary)]">Table Inventory</h2>
          <p className="text-xs text-[var(--text-muted)]">
            Estimated row counts and storage footprint from INFORMATION_SCHEMA (read-only).
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="bg-[var(--bg-muted)]/60 border-b border-[var(--border-main)] text-[11px] uppercase tracking-wider text-[var(--text-muted)]">
                <th className="px-5 py-3 font-semibold">Table Name</th>
                <th className="px-5 py-3 font-semibold">Engine</th>
                <th className="px-5 py-3 font-semibold text-right">Est. Rows</th>
                <th className="px-5 py-3 font-semibold text-right">Size</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--border-main)] text-xs">
              {(data?.tables || []).map((t) => (
                <tr key={t.name} className="hover:bg-[var(--bg-hover)] transition-colors">
                  <td className="px-5 py-3 font-mono font-semibold text-[var(--text-primary)]">
                    {t.name}
                  </td>
                  <td className="px-5 py-3 text-[var(--text-secondary)]">{t.engine}</td>
                  <td className="px-5 py-3 text-right text-[var(--text-primary)] tabular-nums">
                    {t.estimatedRows.toLocaleString()}
                  </td>
                  <td className="px-5 py-3 text-right text-[var(--text-secondary)] tabular-nums">
                    {formatBytes(t.sizeBytes)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
