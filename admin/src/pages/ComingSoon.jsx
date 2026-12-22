import React from 'react';
import { Link } from 'react-router-dom';
import { Construction, ArrowLeft, ShieldCheck } from 'lucide-react';
import { PageHeader } from '../components/PageHeader';

export default function ComingSoon({
  title = 'Module Coming Soon',
  description = 'This module is planned for an upcoming Command Center 2.0 release.',
  group = 'Command Center',
}) {
  return (
    <div className="space-y-6">
      <PageHeader title={title} subtitle={description} />

      <div className="bg-[var(--bg-card)] border border-[var(--border-main)] rounded-2xl p-10 flex flex-col items-center text-center shadow-xs">
        <div className="h-14 w-14 rounded-2xl bg-[var(--brand-light)] border border-[var(--brand-border)] flex items-center justify-center mb-5">
          <Construction className="h-7 w-7 text-[var(--brand-primary)]" />
        </div>

        <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-[11px] font-semibold bg-[var(--brand-light)] text-[var(--brand-primary)] border border-[var(--brand-border)] mb-3">
          <ShieldCheck className="h-3.5 w-3.5" />
          {group} • Backend Integration Pending
        </span>

        <h2 className="text-lg font-bold text-[var(--text-primary)] mb-2">
          {title}
        </h2>
        <p className="text-sm text-[var(--text-secondary)] max-w-md mb-6 leading-relaxed">
          {description} No placeholder or fabricated production data is displayed here until its live backend endpoint is connected.
        </p>

        <Link
          to="/"
          className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl text-xs font-semibold bg-[var(--brand-primary)] text-white hover:opacity-90 transition-opacity"
        >
          <ArrowLeft className="h-4 w-4" />
          Back to Overview Dashboard
        </Link>
      </div>
    </div>
  );
}
