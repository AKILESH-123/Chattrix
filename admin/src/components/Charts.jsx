import React, { useState } from 'react';

export function InteractiveAreaChart({
  title,
  subtitle,
  data = [], // [{ label: 'Mon', value1: 20, value2: 35 }]
  series1Label = 'Active Users',
  series2Label = 'New Users',
  filters = ['7 Days', '30 Days', '90 Days', '1 Year'],
  activeFilter = '7 Days',
  onFilterChange
}) {
  const [hoverIndex, setHoverIndex] = useState(null);

  if (!data || data.length === 0) {
    return (
      <div className="glass-card rounded-2xl p-6 flex flex-col justify-center items-center h-72 text-sm text-[var(--text-muted)]">
        No analytics data available for selected duration.
      </div>
    );
  }

  const maxVal = Math.max(...data.map(d => Math.max(d.value1 || 0, d.value2 || 0)), 10);
  const width = 600;
  const height = 200;
  const paddingX = 20;
  const paddingY = 20;

  const getPoints = (key) => {
    return data.map((d, i) => {
      const x = paddingX + (i / (data.length - 1)) * (width - paddingX * 2);
      const y = height - paddingY - ((d[key] || 0) / maxVal) * (height - paddingY * 2);
      return { x, y, val: d[key] || 0, label: d.label };
    });
  };

  const points1 = getPoints('value1');
  const points2 = getPoints('value2');

  const path1 = points1.map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x} ${p.y}`).join(' ');
  const area1 = `${path1} L ${points1[points1.length - 1].x} ${height - paddingY} L ${points1[0].x} ${height - paddingY} Z`;

  const path2 = points2.map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x} ${p.y}`).join(' ');
  const area2 = `${path2} L ${points2[points2.length - 1].x} ${height - paddingY} L ${points2[0].x} ${height - paddingY} Z`;

  return (
    <div className="glass-card rounded-2xl p-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <div>
          <h2 className="text-base font-semibold text-[var(--text-primary)]">{title}</h2>
          {subtitle && <p className="text-xs text-[var(--text-secondary)] mt-0.5">{subtitle}</p>}
        </div>

        <div className="flex items-center gap-3">
          {/* Legend */}
          <div className="flex items-center gap-4 text-xs font-medium mr-2">
            <span className="flex items-center gap-1.5 text-[var(--text-secondary)]">
              <span className="h-2.5 w-2.5 rounded-full bg-purple-600" /> {series1Label}
            </span>
            <span className="flex items-center gap-1.5 text-[var(--text-secondary)]">
              <span className="h-2.5 w-2.5 rounded-full bg-cyan-500" /> {series2Label}
            </span>
          </div>

          {/* Time range buttons */}
          {filters && filters.length > 0 && (
            <div className="inline-flex p-1 bg-[var(--bg-muted)] rounded-xl border border-[var(--border-main)] text-xs">
              {filters.map((f) => (
                <button
                  key={f}
                  onClick={() => onFilterChange && onFilterChange(f)}
                  className={`px-2.5 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                    activeFilter === f
                      ? 'bg-[var(--bg-card)] text-[var(--brand-primary)] shadow-xs font-semibold'
                      : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                  }`}
                >
                  {f}
                </button>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* SVG Chart */}
      <div className="relative w-full h-56">
        <svg className="w-full h-full overflow-visible" viewBox={`0 0 ${width} ${height}`} preserveAspectRatio="none">
          <defs>
            <linearGradient id="purpleGrad" x1="0%" y1="0%" x2="0%" y2="100%">
              <stop offset="0%" stopColor="#7C3AED" stopOpacity="0.35" />
              <stop offset="100%" stopColor="#7C3AED" stopOpacity="0.0" />
            </linearGradient>
            <linearGradient id="cyanGrad" x1="0%" y1="0%" x2="0%" y2="100%">
              <stop offset="0%" stopColor="#06B6D4" stopOpacity="0.25" />
              <stop offset="100%" stopColor="#06B6D4" stopOpacity="0.0" />
            </linearGradient>
          </defs>

          {/* Grid lines */}
          {[0, 0.25, 0.5, 0.75, 1].map((ratio, idx) => {
            const y = paddingY + ratio * (height - paddingY * 2);
            return (
              <line
                key={idx}
                x1={paddingX}
                y1={y}
                x2={width - paddingX}
                y2={y}
                stroke="currentColor"
                className="text-slate-200 dark:text-slate-800/60"
                strokeDasharray="3 3"
              />
            );
          })}

          {/* Areas */}
          <path d={area1} fill="url(#purpleGrad)" />
          <path d={area2} fill="url(#cyanGrad)" />

          {/* Lines */}
          <path d={path1} fill="none" stroke="#7C3AED" strokeWidth="2.5" strokeLinecap="round" />
          <path d={path2} fill="none" stroke="#06B6D4" strokeWidth="2.5" strokeLinecap="round" />

          {/* Interactive hover points */}
          {points1.map((p, i) => (
            <circle
              key={i}
              cx={p.x}
              cy={p.y}
              r={hoverIndex === i ? 5 : 3}
              fill="#7C3AED"
              className="cursor-pointer transition-all"
              onMouseEnter={() => setHoverIndex(i)}
              onMouseLeave={() => setHoverIndex(null)}
            />
          ))}
          {points2.map((p, i) => (
            <circle
              key={i}
              cx={p.x}
              cy={p.y}
              r={hoverIndex === i ? 5 : 3}
              fill="#06B6D4"
              className="cursor-pointer transition-all"
              onMouseEnter={() => setHoverIndex(i)}
              onMouseLeave={() => setHoverIndex(null)}
            />
          ))}
        </svg>

        {/* Hover tooltip */}
        {hoverIndex !== null && data[hoverIndex] && (
          <div
            className="absolute top-2 pointer-events-none p-2 rounded-xl glass-card text-xs shadow-lg border border-[var(--border-main)] animate-fade-in"
            style={{
              left: `${(hoverIndex / (data.length - 1)) * 90}%`
            }}
          >
            <div className="font-semibold text-[var(--text-primary)] mb-1">{data[hoverIndex].label}</div>
            <div className="text-purple-600 dark:text-purple-400 font-medium">
              {series1Label}: {data[hoverIndex].value1}
            </div>
            <div className="text-cyan-600 dark:text-cyan-400 font-medium">
              {series2Label}: {data[hoverIndex].value2}
            </div>
          </div>
        )}
      </div>

      {/* X-axis labels */}
      <div className="flex justify-between items-center text-[11px] text-[var(--text-muted)] mt-3 px-2">
        {data.map((d, i) => (
          <span key={i}>{d.label}</span>
        ))}
      </div>
    </div>
  );
}

export function DonutChartCard({ title, items = [] }) {
  // items: [{ label: 'Audio Calls', value: 120, color: '#7C3AED' }]
  const total = items.reduce((acc, it) => acc + (it.value || 0), 0);

  let currentAngle = 0;
  const radius = 38;
  const center = 50;
  const strokeWidth = 14;
  const circumference = 2 * Math.PI * radius;

  return (
    <div className="glass-card rounded-2xl p-6 flex flex-col justify-between">
      <div>
        <h3 className="text-base font-semibold text-[var(--text-primary)] mb-1">{title}</h3>
        <p className="text-xs text-[var(--text-secondary)]">Distribution breakdown</p>
      </div>

      <div className="my-6 flex items-center justify-center gap-6">
        <div className="relative w-36 h-36">
          <svg className="w-full h-full -rotate-90" viewBox="0 0 100 100">
            {total === 0 ? (
              <circle
                cx={center}
                cy={center}
                r={radius}
                fill="none"
                stroke="currentColor"
                strokeWidth={strokeWidth}
                className="text-slate-200 dark:text-slate-800"
              />
            ) : (
              items.map((it, idx) => {
                const percentage = it.value / total;
                const strokeDasharray = `${percentage * circumference} ${circumference}`;
                const strokeDashoffset = -currentAngle * circumference;
                currentAngle += percentage;
                return (
                  <circle
                    key={idx}
                    cx={center}
                    cy={center}
                    r={radius}
                    fill="none"
                    stroke={it.color}
                    strokeWidth={strokeWidth}
                    strokeDasharray={strokeDasharray}
                    strokeDashoffset={strokeDashoffset}
                    strokeLinecap="round"
                    className="transition-all duration-500"
                  />
                );
              })
            )}
          </svg>
          <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
            <span className="text-xl font-bold text-[var(--text-primary)]">{total.toLocaleString()}</span>
            <span className="text-[10px] text-[var(--text-muted)] uppercase tracking-wider">Total</span>
          </div>
        </div>

        <div className="space-y-2">
          {items.map((it, idx) => {
            const pct = total > 0 ? Math.round((it.value / total) * 100) : 0;
            return (
              <div key={idx} className="flex items-center gap-2 text-xs">
                <span className="h-2.5 w-2.5 rounded-full shrink-0" style={{ backgroundColor: it.color }} />
                <span className="text-[var(--text-secondary)]">{it.label}</span>
                <span className="font-semibold text-[var(--text-primary)] ml-auto">{it.value} ({pct}%)</span>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
