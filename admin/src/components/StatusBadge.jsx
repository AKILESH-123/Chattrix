import React from 'react';

export default function StatusBadge({ status, role, type }) {
  const raw = String(status || role || type || '').toUpperCase();

  // Role pills (soft lavender, no dot)
  if (role || raw === 'USER' || raw === 'ADMIN' || raw === 'SUPERADMIN' || raw === 'MODERATOR' || raw === 'SUPPORT') {
    const label =
      raw === 'SUPERADMIN'
        ? 'Super Admin'
        : raw.charAt(0) + raw.slice(1).toLowerCase();
    return (
      <span className="inline-flex items-center justify-center px-3 py-1 rounded-full text-xs font-semibold bg-[#5633C8] text-white shadow-xs">
        {label}
      </span>
    );
  }

  // Status pills with solid leading dot
  let pillClass = 'bg-[var(--bg-muted)] text-[var(--text-secondary)]';
  let dotClass = 'bg-slate-400';
  let label = raw ? raw.charAt(0) + raw.slice(1).toLowerCase() : 'Unknown';

  if (raw === 'ACTIVE' || raw === 'ONLINE' || raw === 'COMPLETED' || raw === 'RESOLVED') {
    pillClass = 'bg-[#E7F9F1] dark:bg-[#10B981]/15 text-[#0F9F6E] dark:text-[#34D399]';
    dotClass = 'bg-[#10B981]';
  } else if (raw === 'BLOCKED' || raw === 'SUSPENDED' || raw === 'FAILED' || raw === 'REJECTED' || raw === 'DELETED') {
    pillClass = 'bg-[#FFE9EE] dark:bg-[#F43F5E]/15 text-[#E11D48] dark:text-[#FB7185]';
    dotClass = 'bg-[#F43F5E]';
  } else if (raw === 'PENDING' || raw === 'MISSED' || raw === 'UNDER_REVIEW') {
    pillClass = 'bg-[#FFF6E5] dark:bg-[#F59E0B]/15 text-[#D97706] dark:text-[#FBBF24]';
    dotClass = 'bg-[#F59E0B]';
  }

  return (
    <span className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold ${pillClass}`}>
      <span className={`h-2 w-2 rounded-full ${dotClass}`} />
      <span>{label}</span>
    </span>
  );
}
