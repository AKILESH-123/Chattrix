import React, { useMemo, useState, useEffect } from 'react';

function resolveFestival(date = new Date()) {
  const m = date.getMonth() + 1;
  const d = date.getDate();

  if (m === 12 && d >= 20 && d <= 26) {
    return { key: 'christmas', label: 'Merry Christmas', particle: '#60A5FA', tree: '#15803D', emoji: '🎄' };
  }
  if ((m === 12 && d >= 30) || (m === 1 && d <= 2)) {
    return { key: 'newyear', label: 'Happy New Year', particle: '#FDE047', tree: '#7047EB', emoji: '🎆' };
  }
  if (m === 1 && d >= 13 && d <= 17) {
    return { key: 'pongal', label: 'Happy Pongal', particle: '#FDE68A', tree: '#EA580C', emoji: '🌾' };
  }
  if (m === 1 && d >= 25 && d <= 27) {
    return { key: 'republic', label: 'Republic Day', particle: '#FFFFFF', tree: '#138808', emoji: '🇮🇳' };
  }
  if (m === 2 && d >= 12 && d <= 15) {
    return { key: 'valentines', label: "Valentine's Day", particle: '#FBCFE8', tree: '#EC4899', emoji: '💜' };
  }
  if (m === 3 && d >= 2 && d <= 26) {
    return { key: 'holi', label: 'Happy Holi', particle: '#22D3EE', tree: '#8B5CF6', emoji: '🎨' };
  }
  if (m === 8 && d >= 13 && d <= 16) {
    return { key: 'independence', label: 'Independence Day', particle: '#FFFFFF', tree: '#138808', emoji: '🇮🇳' };
  }
  if ((m === 10 && d >= 18) || (m === 11 && d <= 12)) {
    return { key: 'diwali', label: 'Happy Diwali', particle: '#FDE047', tree: '#F59E0B', emoji: '🪔' };
  }
  if (m === 12 || m === 1 || m === 2) {
    return { key: 'winter', label: 'Winter Vibes', particle: '#93C5FD', tree: '#6366F1', emoji: '❄️' };
  }
  if (m >= 3 && m <= 5) {
    return { key: 'summer', label: 'Sunny Days', particle: '#FDE68A', tree: '#F59E0B', emoji: '☀️' };
  }
  if (m >= 6 && m <= 9) {
    return { key: 'monsoon', label: 'Monsoon Season', particle: '#BAE6FD', tree: '#3B82F6', emoji: '🌧️' };
  }
  return { key: 'autumn', label: 'Autumn Breeze', particle: '#FCD34D', tree: '#D97706', emoji: '🍂' };
}

function PineTreeSvg({ color }) {
  return (
    <svg width="36" height="52" viewBox="0 0 36 52" fill="none">
      <rect x="15.5" y="42" width="5" height="9" fill="#78350F" />
      <polygon points="4,42 32,42 18,26" fill={color} />
      <polygon points="7,32 29,32 18,17" fill={color} />
      <polygon points="10,23 26,23 18,10" fill={color} />
      <circle cx="18" cy="8" r="6" fill="#FDE047" fillOpacity="0.28" />
      <circle cx="18" cy="8" r="3.6" fill="#FDE047" />
      <circle cx="14" cy="35" r="1.5" fill="#EF4444" />
      <circle cx="23" cy="37" r="1.5" fill="#FDE047" />
      <circle cx="16" cy="25" r="1.4" fill="#60A5FA" />
    </svg>
  );
}

function GiftBoxSvg({ box, ribbon, size = 14 }) {
  return (
    <svg width={size} height={size} viewBox="0 0 14 14" fill="none">
      <rect width="14" height="14" rx="2" fill={box} />
      <rect x="5.8" width="2.4" height="14" fill={ribbon} />
      <rect y="5.8" width="14" height="2.4" fill={ribbon} />
    </svg>
  );
}

function SantaSleighSvg() {
  return (
    <svg width="96" height="50" viewBox="-68 -48 96 50" fill="none">
      {/* Gift Sleigh */}
      <path d="M-58,-18 L-22,-18 L-22,-6 Q-40,-3 -54,-8 Z" fill="#DC2626" />
      <path d="M-60,-2 L-20,-2 Q-15,-2 -16,-7" stroke="#F59E0B" strokeWidth="2.2" strokeLinecap="round" />
      {/* Gifts on sleigh */}
      <rect x="-50" y="-28" width="10" height="10" rx="2" fill="#7047EB" />
      <rect x="-46" y="-28" width="2" height="10" fill="#FDE047" />
      <rect x="-50" y="-24" width="10" height="2" fill="#FDE047" />
      <rect x="-38" y="-26" width="9" height="9" rx="2" fill="#10B981" />
      <rect x="-34.5" y="-26" width="2" height="9" fill="#FFFFFF" />
      <rect x="-38" y="-22.5" width="9" height="2" fill="#FFFFFF" />
      {/* Rope */}
      <line x1="-22" y1="-16" x2="-4" y2="-20" stroke="#B45309" strokeWidth="1.4" />
      {/* Gift sack */}
      <circle cx="-5" cy="-25" r="7.5" fill="#92400E" />
      {/* Boots (animated walking swing matching Flutter app) */}
      <rect
        x="-2"
        y="-7"
        width="7"
        height="6"
        rx="2.5"
        fill="#1F2937"
        style={{ animation: 'chattrix-leg-a 0.64s ease-in-out infinite' }}
      />
      <rect
        x="4"
        y="-7"
        width="7"
        height="6"
        rx="2.5"
        fill="#1F2937"
        style={{ animation: 'chattrix-leg-b 0.64s ease-in-out infinite' }}
      />
      {/* Coat */}
      <rect x="-4" y="-24" width="16" height="18" rx="6" fill="#DC2626" />
      {/* Belt & buckle */}
      <rect x="-4" y="-14" width="16" height="3" fill="#111827" />
      <rect x="3" y="-14.5" width="4" height="4" fill="#FBBF24" />
      {/* Head & beard */}
      <circle cx="5" cy="-29" r="6.2" fill="#FED7AA" />
      <circle cx="7" cy="-26" r="5" fill="#FFFFFF" />
      {/* Santa Hat */}
      <path d="M-1,-33 L10,-33 L1,-43 Z" fill="#DC2626" />
      <rect x="-2" y="-34" width="14" height="3.2" rx="1.6" fill="#FFFFFF" />
      <circle cx="0" cy="-43" r="2.5" fill="#FFFFFF" />
    </svg>
  );
}

export default function FestivalAnimationStrip({ collapsed = false }) {
  const festival = useMemo(() => resolveFestival(new Date()), []);
  const [is2027, setIs2027] = useState(true);
  const [isEnabled, setIsEnabled] = useState(() => {
    try {
      const saved = localStorage.getItem('chattrix_festivals_enabled');
      if (saved) {
        const map = JSON.parse(saved);
        return map[festival.key] !== false;
      }
    } catch {}
    return true;
  });

  useEffect(() => {
    const sync = () => {
      try {
        const saved = localStorage.getItem('chattrix_festivals_enabled');
        if (saved) {
          const map = JSON.parse(saved);
          setIsEnabled(map[festival.key] !== false);
        }
      } catch {}
    };
    window.addEventListener('chattrix:festivals-updated', sync);
    window.addEventListener('storage', sync);
    return () => {
      window.removeEventListener('chattrix:festivals-updated', sync);
      window.removeEventListener('storage', sync);
    };
  }, [festival.key]);

  useEffect(() => {
    if (festival.key !== 'newyear' || !isEnabled) return;
    const id = setInterval(() => setIs2027((v) => !v), 2200);
    return () => clearInterval(id);
  }, [festival.key, isEnabled]);

  if (!isEnabled) return null;

  return (
    <div
      className={`pointer-events-none select-none fixed bottom-0 left-0 right-0 z-50 h-16 overflow-hidden transition-all duration-200 ease-in-out ${
        collapsed ? 'lg:left-20' : 'lg:left-64'
      }`}
      aria-hidden="true"
    >
      <style>{`
        @keyframes chattrix-santa-walk {
          0% { transform: translateX(-110px); }
          100% { transform: translateX(calc(100vw + 110px)); }
        }
        @keyframes chattrix-santa-bounce {
          0%, 100% { transform: translateY(0px); }
          50% { transform: translateY(-3px); }
        }
        @keyframes chattrix-leg-a {
          0%, 100% { transform: translateX(-3.5px); }
          50% { transform: translateX(3.5px); }
        }
        @keyframes chattrix-leg-b {
          0%, 100% { transform: translateX(3.5px); }
          50% { transform: translateX(-3.5px); }
        }
        @keyframes chattrix-year-flip {
          0% { transform: translateY(-10px) scale(0.75); opacity: 0; }
          100% { transform: translateY(0px) scale(1); opacity: 1; }
        }
        @keyframes chattrix-snow-fall {
          0% { transform: translateY(-8px) translateX(0px); opacity: 0.9; }
          100% { transform: translateY(64px) translateX(6px); opacity: 0.1; }
        }
      `}</style>

      {/* Stationary left pine tree + gift boxes (exact match with Flutter app) */}
      <div className="absolute left-3 bottom-0 flex items-end gap-0.5">
        <PineTreeSvg color={festival.tree} />
        <GiftBoxSvg box="#EF4444" ribbon="#FDE047" size={14} />
        <GiftBoxSvg box="#7047EB" ribbon="#E9D5FF" size={11} />
      </div>

      {/* Stationary right pine tree + gift box (exact match with Flutter app) */}
      <div className="absolute right-3 bottom-0 flex items-end gap-0.5">
        <GiftBoxSvg box="#10B981" ribbon="#FDE047" size={12} />
        <PineTreeSvg color={festival.tree} />
      </div>

      {/* Falling snowflakes / festive particles */}
      {Array.from({ length: 18 }).map((_, i) => (
        <span
          key={i}
          className="absolute top-0 rounded-full"
          style={{
            left: `${(i + 0.5) * (100 / 18)}%`,
            width: i % 3 === 0 ? '4px' : '3px',
            height: i % 3 === 0 ? '4px' : '3px',
            backgroundColor: festival.particle,
            animation: `chattrix-snow-fall ${2.8 + (i % 4) * 0.6}s linear ${(i * 0.31) % 3}s infinite`,
          }}
        />
      ))}

      {/* Moving illustrated Santa & Sleigh (exact match with Flutter app) */}
      <div
        className="absolute bottom-0 left-0"
        style={{ animation: 'chattrix-santa-walk 9s linear infinite' }}
      >
        <div style={{ animation: 'chattrix-santa-bounce 0.32s ease-in-out infinite' }}>
          {festival.key === 'christmas' ? (
            <SantaSleighSvg />
          ) : festival.key === 'newyear' ? (
            <div className="flex items-center gap-2 px-3 py-1 rounded-full bg-gradient-to-r from-[#261059]/90 via-[#4C1D95]/90 to-[#261059]/90 border border-[#FDE047]/60 shadow-[0_0_18px_rgba(168,85,247,0.6)]">
              <span className="text-lg leading-none">🎆</span>
              <span className="text-lg font-black tracking-wider bg-gradient-to-r from-[#FDE047] via-white to-[#C084FC] bg-clip-text text-transparent inline-flex items-center">
                202
                <span
                  key={is2027 ? '7' : '6'}
                  className="inline-block transition-all duration-300"
                  style={{ animation: 'chattrix-year-flip 0.45s cubic-bezier(0.22, 1, 0.36, 1)' }}
                >
                  {is2027 ? '7' : '6'}
                </span>
              </span>
              <span className="text-lg leading-none">✨</span>
            </div>
          ) : (
            <span className="text-3xl leading-none">{festival.emoji}</span>
          )}
        </div>
      </div>
    </div>
  );
}
