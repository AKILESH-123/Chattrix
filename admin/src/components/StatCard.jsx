import React from 'react';
import { ArrowUpRight, ArrowDownRight } from 'lucide-react';

export default function StatCard({
  title,
  value,
  change,
  period = 'vs last month',
  icon: Icon,
  gradient = 'from-purple-600 to-indigo-600',
  sparklineData = [12, 18, 14, 25, 22, 30, 28, 36]
}) {
  const isPositive = typeof change === 'number' ? change >= 0 : !String(change).startsWith('-');

  // Generate lightweight SVG sparkline
  const min = Math.min(...sparklineData);
  const max = Math.max(...sparklineData);
  const range = max - min || 1;
  const width = 100;
  const height = 32;
  const points = sparklineData
    .map((val, idx) => {
      const x = (idx / (sparklineData.length - 1)) * width;
      const y = height - ((val - min) / range) * (height - 6) - 3;
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    })
    .join(' ');

  return (
    <div className="glass-card rounded-2xl p-5 hover:border-purple-300 dark:hover:border-purple-800/60 transition-all duration-200 group">
      <div className="flex items-center justify-between mb-3">
        <span className="text-xs font-medium text-[var(--text-secondary)] uppercase tracking-wider">
          {title}
        </span>
        <div className={`p-2.5 rounded-xl bg-gradient-to-tr ${gradient} text-white shadow-md shadow-purple-500/10 group-hover:scale-105 transition-transform`}>
          {Icon && <Icon className="h-4 w-4" />}
        </div>
      </div>

      <div className="flex items-baseline justify-between mb-2">
        <div className="text-2xl font-bold tracking-tight text-[var(--text-primary)]">
          {typeof value === 'number' ? value.toLocaleString() : value}
        </div>
        <div className="w-24 h-8 opacity-80 group-hover:opacity-100 transition-opacity">
          <svg className="w-full h-full overflow-visible" viewBox={`0 0 ${width} ${height}`}>
            <polyline
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
              className={isPositive ? 'text-emerald-500' : 'text-rose-500'}
              points={points}
            />
          </svg>
        </div>
      </div>

      <div className="flex items-center gap-1.5 text-xs">
        {change !== undefined && (
          <span
            className={`inline-flex items-center font-semibold px-1.5 py-0.5 rounded-md ${
              isPositive
                ? 'text-emerald-700 bg-emerald-50 dark:bg-emerald-950/40 dark:text-emerald-400'
                : 'text-rose-700 bg-rose-50 dark:bg-rose-950/40 dark:text-rose-400'
            }`}
          >
            {isPositive ? <ArrowUpRight className="h-3 w-3 mr-0.5" /> : <ArrowDownRight className="h-3 w-3 mr-0.5" />}
            {typeof change === 'number' ? `${change > 0 ? '+' : ''}${change}%` : change}
          </span>
        )}
        <span className="text-[var(--text-muted)]">{period}</span>
      </div>
    </div>
  );
}
