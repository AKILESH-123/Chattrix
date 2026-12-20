import React from 'react';

export default function StatusBadge({ status, size = 'md' }) {
  const norm = (status || '').toUpperCase();

  const getStyle = () => {
    switch (norm) {
      case 'ACTIVE':
      case 'RESOLVED':
      case 'CONNECTED':
      case 'ENDED':
      case 'ONLINE':
      case 'CONFIGURED':
        return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/40 dark:text-emerald-400 dark:border-emerald-800/40';
      case 'PENDING':
      case 'REVIEWING':
      case 'UNDER_REVIEW':
      case 'MISSED':
      case 'MEDIUM':
      case 'CONNECTING':
        return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/40 dark:text-amber-400 dark:border-amber-800/40';
      case 'BLOCKED':
      case 'SUSPENDED':
      case 'BANNED':
      case 'FAILED':
      case 'HIGH':
      case 'CRITICAL':
        return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/40 dark:text-rose-400 dark:border-rose-800/40';
      case 'ONGOING':
      case 'RINGING':
        return 'bg-purple-50 text-purple-700 border-purple-200 dark:bg-purple-950/40 dark:text-purple-400 dark:border-purple-800/40';
      case 'DISMISSED':
      case 'REJECTED':
      case 'DECLINED':
      case 'LOW':
      case 'OFFLINE':
      case 'NOT_CONFIGURED':
      default:
        return 'bg-slate-100 text-slate-600 border-slate-200 dark:bg-slate-800/60 dark:text-slate-300 dark:border-slate-700/50';
    }
  };

  const getDotStyle = () => {
    switch (norm) {
      case 'ACTIVE':
      case 'RESOLVED':
      case 'CONNECTED':
      case 'ENDED':
      case 'ONLINE':
      case 'CONFIGURED':
        return 'bg-emerald-500';
      case 'PENDING':
      case 'REVIEWING':
      case 'UNDER_REVIEW':
      case 'MISSED':
      case 'MEDIUM':
      case 'CONNECTING':
        return 'bg-amber-500';
      case 'BLOCKED':
      case 'SUSPENDED':
      case 'BANNED':
      case 'FAILED':
      case 'HIGH':
      case 'CRITICAL':
        return 'bg-rose-500';
      case 'ONGOING':
      case 'RINGING':
        return 'bg-purple-500 animate-pulse';
      default:
        return 'bg-slate-400';
    }
  };

  const sizeClass = size === 'sm' ? 'px-2 py-0.5 text-[11px]' : 'px-2.5 py-1 text-xs';

  return (
    <span className={`inline-flex items-center gap-1.5 font-medium rounded-full border ${getStyle()} ${sizeClass}`}>
      <span className={`h-1.5 w-1.5 rounded-full ${getDotStyle()}`} />
      {norm}
    </span>
  );
}
