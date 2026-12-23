import React, { useState, useEffect } from 'react';

export default function Avatar({ src, name, email, size = 'md', className = '' }) {
  const [imgError, setImgError] = useState(false);

  useEffect(() => {
    setImgError(false);
  }, [src]);

  const initial = (name?.trim() ? name.trim().charAt(0) : email?.trim() ? email.trim().charAt(0) : 'U').toUpperCase();

  // Consistent deterministic gradient based on char code
  const charCode = initial.charCodeAt(0) % 5;
  const colorMap = [
    'from-purple-600 to-indigo-600 text-white',
    'from-indigo-600 to-blue-600 text-white',
    'from-violet-600 to-fuchsia-600 text-white',
    'from-emerald-600 to-teal-600 text-white',
    'from-amber-600 to-rose-600 text-white'
  ];

  const sizeClasses = {
    xs: 'h-6 w-6 text-[10px]',
    sm: 'h-8 w-8 text-xs',
    md: 'h-10 w-10 text-sm',
    lg: 'h-14 w-14 text-lg font-bold',
    xl: 'h-20 w-20 text-2xl font-bold'
  };

  const sizeClass = sizeClasses[size] || sizeClasses.md;

  if (src && !imgError) {
    return (
      <img
        src={src}
        alt={name || email || 'User avatar'}
        onError={() => setImgError(true)}
        className={`rounded-full object-cover shadow-sm shrink-0 bg-[var(--bg-muted)] ${sizeClass} ${className}`}
      />
    );
  }

  return (
    <div
      className={`rounded-full bg-gradient-to-tr ${colorMap[charCode]} flex items-center justify-center font-semibold shadow-sm shrink-0 ${sizeClass} ${className}`}
      aria-label={name || email || 'User avatar'}
    >
      {initial}
    </div>
  );
}
