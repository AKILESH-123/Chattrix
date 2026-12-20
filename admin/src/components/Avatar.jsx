import React from 'react';

export default function Avatar({ name, email, size = 'md', className = '' }) {
  const initial = (name ? name.charAt(0) : email ? email.charAt(0) : 'U').toUpperCase();
  
  // Consistent color based on char code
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

  return (
    <div
      className={`rounded-xl bg-gradient-to-tr ${colorMap[charCode]} flex items-center justify-center font-semibold shadow-sm shrink-0 ${sizeClasses[size] || sizeClasses.md} ${className}`}
    >
      {initial}
    </div>
  );
}
