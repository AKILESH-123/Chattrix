import React from 'react';
import { RefreshCw, AlertCircle } from 'lucide-react';

export function LoadingSkeleton({ rows = 5, columns = 5 }) {
  return (
    <div className="w-full space-y-3 p-4 animate-pulse">
      <div className="h-8 bg-slate-200/70 dark:bg-slate-800/60 rounded-xl w-1/4 mb-4" />
      {Array.from({ length: rows }).map((_, rIdx) => (
        <div key={rIdx} className="flex gap-4 py-3 border-b border-slate-100 dark:border-slate-800/40">
          {Array.from({ length: columns }).map((_, cIdx) => (
            <div
              key={cIdx}
              className="h-4 bg-slate-200/60 dark:bg-slate-800/50 rounded-md"
              style={{ width: `${Math.max(40, 100 / columns)}%` }}
            />
          ))}
        </div>
      ))}
    </div>
  );
}

export function CardSkeleton() {
  return (
    <div className="glass-card rounded-2xl p-5 animate-pulse space-y-3">
      <div className="flex justify-between items-center">
        <div className="h-3 bg-slate-200 dark:bg-slate-800 rounded w-1/3" />
        <div className="h-8 w-8 bg-slate-200 dark:bg-slate-800 rounded-xl" />
      </div>
      <div className="h-7 bg-slate-200 dark:bg-slate-800 rounded w-1/2" />
      <div className="h-3 bg-slate-200 dark:bg-slate-800 rounded w-1/4" />
    </div>
  );
}

export function EmptyState({
  icon: Icon,
  title = 'No records found',
  description = 'There are no items matching your criteria at this moment.',
  actionLabel,
  onAction
}) {
  return (
    <div className="flex flex-col items-center justify-center p-12 text-center">
      <div className="h-14 w-14 rounded-2xl bg-purple-50 dark:bg-purple-950/40 text-[var(--brand-primary)] flex items-center justify-center mb-4 border border-purple-200/50 dark:border-purple-800/30">
        {Icon ? <Icon className="h-6 w-6" /> : <AlertCircle className="h-6 w-6" />}
      </div>
      <h3 className="text-base font-semibold text-[var(--text-primary)] mb-1">{title}</h3>
      <p className="text-sm text-[var(--text-secondary)] max-w-sm mb-5">{description}</p>
      {actionLabel && onAction && (
        <button
          onClick={onAction}
          className="px-4 py-2 bg-[var(--brand-primary)] hover:bg-[var(--brand-hover)] text-white text-xs font-medium rounded-xl shadow-sm transition-all cursor-pointer"
        >
          {actionLabel}
        </button>
      )}
    </div>
  );
}

export function ErrorState({ message = 'Something went wrong while loading data.', onRetry }) {
  return (
    <div className="p-8 glass-card rounded-2xl border-rose-200/60 dark:border-rose-900/40 text-center space-y-4">
      <div className="inline-flex p-3 rounded-2xl bg-rose-50 dark:bg-rose-950/40 text-rose-600 dark:text-rose-400">
        <AlertCircle className="h-6 w-6" />
      </div>
      <div>
        <h4 className="text-base font-semibold text-[var(--text-primary)]">Unable to load data</h4>
        <p className="text-xs text-[var(--text-secondary)] mt-1 max-w-md mx-auto">{message}</p>
      </div>
      {onRetry && (
        <button
          onClick={onRetry}
          className="inline-flex items-center gap-2 px-4 py-2 bg-slate-100 hover:bg-slate-200 dark:bg-slate-800 dark:hover:bg-slate-700 text-xs font-medium text-[var(--text-primary)] rounded-xl transition-all cursor-pointer"
        >
          <RefreshCw className="h-3.5 w-3.5" />
          Retry
        </button>
      )}
    </div>
  );
}
