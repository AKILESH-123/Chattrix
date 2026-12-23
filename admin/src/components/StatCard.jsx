import React from 'react';
import { ArrowUpRight, ArrowDownRight } from 'lucide-react';

const palette = {
  purple: {
    dot: 'bg-[#7047EB]',
    stroke: '#7047EB',
    fillStart: 'rgba(112, 71, 235, 0.22)',
    fillEnd: 'rgba(112, 71, 235, 0.0)',
    iconBg: 'bg-[#F0EBFF] dark:bg-[#7047EB]/20 text-[#7047EB] dark:text-[#A78BFA]',
  },
  emerald: {
    dot: 'bg-[#10B981]',
    stroke: '#10B981',
    fillStart: 'rgba(16, 185, 129, 0.22)',
    fillEnd: 'rgba(16, 185, 129, 0.0)',
    iconBg: 'bg-[#ECFDF5] dark:bg-[#10B981]/20 text-[#10B981]',
  },
  indigo: {
    dot: 'bg-[#3B82F6]',
    stroke: '#3B82F6',
    fillStart: 'rgba(59, 130, 246, 0.22)',
    fillEnd: 'rgba(59, 130, 246, 0.0)',
    iconBg: 'bg-[#EFF6FF] dark:bg-[#3B82F6]/20 text-[#3B82F6]',
  },
  rose: {
    dot: 'bg-[#EF476F]',
    stroke: '#EF476F',
    fillStart: 'rgba(239, 71, 111, 0.22)',
    fillEnd: 'rgba(239, 71, 111, 0.0)',
    iconBg: 'bg-[#FFF1F3] dark:bg-[#EF476F]/20 text-[#EF476F]',
  },
  amber: {
    dot: 'bg-[#F59E0B]',
    stroke: '#F59E0B',
    fillStart: 'rgba(245, 158, 11, 0.22)',
    fillEnd: 'rgba(245, 158, 11, 0.0)',
    iconBg: 'bg-[#FFFBEB] dark:bg-[#F59E0B]/20 text-[#F59E0B]',
  },
};

export default function StatCard({
  title,
  value,
  subtitle,
  change,
  period,
  icon: Icon,
  color = 'purple',
  sparklineData,
}) {
  const p = palette[color] || palette.purple;
  const isPositive =
    typeof change === 'number' ? change >= 0 : !String(change || '').startsWith('-');

  // Build smooth SVG wave path only when real sparklineData is supplied
  const points = Array.isArray(sparklineData) && sparklineData.length >= 2
    ? sparklineData
    : [10, 14, 12, 18, 16, 22, 20, 26];

  const min = Math.min(...points);
  const max = Math.max(...points);
  const range = max - min || 1;
  const w = 160;
  const h = 36;
  const coords = points.map((v, i) => {
    const x = (i / (points.length - 1)) * w;
    const y = h - 4 - ((v - min) / range) * (h - 10);
    return [x, y];
  });
  const linePath = coords
    .map(([x, y], i) => `${i === 0 ? 'M' : 'L'} ${x.toFixed(1)} ${y.toFixed(1)}`)
    .join(' ');
  const areaPath = `${linePath} L ${w} ${h} L 0 ${h} Z`;
  const gradId = `stat-grad-${color}-${title.replace(/\s+/g, '')}`;

  return (
    <div className="bg-[var(--bg-card)] border border-[var(--border-main)] hover:border-[var(--brand-border)] rounded-2xl pt-5 overflow-hidden transition-all duration-150 flex flex-col justify-between shadow-xs">
      <div className="px-5 flex items-start justify-between gap-3">
        <div className="min-w-0">
          <div className="flex items-center gap-1.5 mb-2">
            <span className={`h-2 w-2 rounded-full ${p.dot}`} />
            <span className="text-xs font-semibold text-[var(--text-secondary)] truncate">
              {title}
            </span>
          </div>

          <div className="flex items-baseline gap-2">
            <span className="text-3xl font-bold tracking-tight text-[var(--text-primary)] tabular-nums">
              {typeof value === 'number' ? value.toLocaleString() : value}
            </span>
            {change !== undefined && change !== null && (
              <span
                className={`inline-flex items-center text-xs font-semibold ${
                  isPositive ? 'text-emerald-600 dark:text-emerald-400' : 'text-rose-500'
                }`}
              >
                {isPositive ? (
                  <ArrowUpRight className="h-3.5 w-3.5" />
                ) : (
                  <ArrowDownRight className="h-3.5 w-3.5" />
                )}
                {typeof change === 'number' ? `${Math.abs(change)}%` : change}
              </span>
            )}
          </div>

          {(subtitle || period) && (
            <p className="mt-1 text-[11px] text-[var(--text-muted)] truncate">
              {subtitle || period}
            </p>
          )}
        </div>

        {Icon && (
          <div className={`h-11 w-11 shrink-0 rounded-2xl flex items-center justify-center ${p.iconBg}`}>
            <Icon className="h-5 w-5" />
          </div>
        )}
      </div>

      {/* Bottom accent wave sparkline */}
      <svg
        viewBox={`0 0 ${w} ${h}`}
        preserveAspectRatio="none"
        className="w-full h-10 mt-3 block"
      >
        <defs>
          <linearGradient id={gradId} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={p.fillStart} />
            <stop offset="100%" stopColor={p.fillEnd} />
          </linearGradient>
        </defs>
        <path d={areaPath} fill={`url(#${gradId})`} />
        <path
          d={linePath}
          fill="none"
          stroke={p.stroke}
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    </div>
  );
}
