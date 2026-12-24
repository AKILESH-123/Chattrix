import React from 'react';
import { createPortal } from 'react-dom';
import { CheckCircle2, AlertCircle, Info, X } from 'lucide-react';

/**
 * Reusable floating animated toast notification matching Chattrix Command Center design.
 * Slides in smoothly at the top-right with an icon badge, crisp shadow, and auto-dismiss progress bar.
 */
export default function ToastNotification({ type = 'success', message, onClose }) {
  if (!message) return null;

  const isError = type === 'error';
  const isInfo = type === 'info';

  const config = isError
    ? {
        icon: AlertCircle,
        title: 'Action Failed',
        iconBg: 'bg-rose-100 text-rose-600',
        border: 'border-rose-200',
        bar: 'bg-rose-500',
      }
    : isInfo
      ? {
          icon: Info,
          title: 'Notice',
          iconBg: 'bg-[#EFEAFF] text-[#7047EB]',
          border: 'border-[#DDD6FE]',
          bar: 'bg-[#7047EB]',
        }
      : {
          icon: CheckCircle2,
          title: 'Updated Successfully',
          iconBg: 'bg-emerald-100 text-emerald-600',
          border: 'border-emerald-200',
          bar: 'bg-emerald-500',
        };

  const Icon = config.icon;

  return createPortal(
    <div className="fixed top-5 right-5 z-[140] w-full max-w-sm pointer-events-auto">
      <style>{`
        @keyframes chattrix-toast-in {
          0% { opacity: 0; transform: translateX(36px) scale(0.96); }
          100% { opacity: 1; transform: translateX(0) scale(1); }
        }
        @keyframes chattrix-toast-bar {
          0% { width: 100%; }
          100% { width: 0%; }
        }
      `}</style>
      <div
        className={`relative overflow-hidden rounded-2xl bg-white dark:bg-[#1E1A2E] border ${config.border} shadow-[0_14px_40px_rgba(32,16,74,0.14)] p-3.5 flex items-start gap-3`}
        style={{ animation: 'chattrix-toast-in 0.28s cubic-bezier(0.22, 1, 0.36, 1) forwards' }}
      >
        <div className={`h-9 w-9 rounded-xl ${config.iconBg} flex items-center justify-center shrink-0`}>
          <Icon className="h-5 w-5" />
        </div>
        <div className="min-w-0 flex-1 pt-0.5">
          <p className="text-xs font-bold text-[#171321] dark:text-white leading-tight">
            {config.title}
          </p>
          <p className="text-[11.5px] text-[#6B6575] dark:text-purple-100/75 mt-0.5 leading-snug">
            {message}
          </p>
        </div>
        {onClose && (
          <button
            type="button"
            onClick={onClose}
            className="p-1 rounded-lg text-[#958FA1] hover:text-[#171321] hover:bg-black/5 transition-colors cursor-pointer shrink-0"
            aria-label="Close notification"
          >
            <X className="h-3.5 w-3.5" />
          </button>
        )}
        <div
          className={`absolute bottom-0 left-0 h-[3px] ${config.bar}`}
          style={{ animation: 'chattrix-toast-bar 3.5s linear forwards' }}
        />
      </div>
    </div>,
    document.body
  );
}
