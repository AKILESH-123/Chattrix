import React, { useState } from 'react';
import {
  Sparkles,
  Lock,
  CalendarDays,
  Play,
  Pause,
  RotateCcw,
  Rocket,
  CheckCircle2,
  List,
  Smartphone,
  Monitor,
  Settings,
  X,
} from 'lucide-react';
import ToastNotification from '../components/ToastNotification';

const FESTIVALS = [
  { key: 'pongal', emoji: '🐄', name: 'Pongal', range: 'Jan 13 – Jan 17', desc: 'Walking decorated Indian cow, Pongal pot & sugarcane.', bg: 'from-[#FEF3C7] via-[#FFFBEB] to-[#FDE68A]', particle: '✿', treeColor: '#16A34A' },
  { key: 'christmas', emoji: '🎅', name: 'Christmas', range: 'Dec 20 – Dec 26', desc: 'Running Santa, sleigh, gifts & snowfall.', bg: 'from-[#DDD6FE] via-[#EDE9FE] to-[#F5F3FF]', particle: '❄', treeColor: '#15803D' },
  { key: 'diwali', emoji: '🪔', name: 'Diwali', range: 'Oct 18 – Nov 12', desc: 'Character with glowing diya & golden sparkles.', bg: 'from-[#FEF3C7] via-[#FDE68A] to-[#FFEDD5]', particle: '✦', treeColor: '#F59E0B' },
  { key: 'holi', emoji: '🎨', name: 'Holi', range: 'Mar 2 – Mar 26', desc: 'Dancing character with colourful powder splashes.', bg: 'from-[#CFFAFE] via-[#F3E8FF] to-[#FCE7F3]', particle: '●', treeColor: '#8B5CF6' },
  { key: 'newyear', emoji: '🎆', name: 'New Year', range: 'Dec 30 – Jan 2', desc: 'Celebration character, fireworks & confetti.', bg: 'from-[#E0E7FF] via-[#EDE9FE] to-[#FAE8FF]', particle: '✨', treeColor: '#7047EB' },
  { key: 'republic', emoji: '🇮🇳', name: 'Republic Day', range: 'Jan 25 – Jan 27', desc: 'Walking character with waving Indian flag.', bg: 'from-[#FFEDD5] via-[#FFFFFF] to-[#DCFCE7]', particle: '✦', treeColor: '#16A34A' },
  { key: 'independence', emoji: '🇮🇳', name: 'Independence Day', range: 'Aug 13 – Aug 16', desc: 'Walking character with waving Indian flag.', bg: 'from-[#FFEDD5] via-[#FFFFFF] to-[#DCFCE7]', particle: '✦', treeColor: '#16A34A' },
  { key: 'valentines', emoji: '💜', name: "Valentine's Day", range: 'Feb 12 – Feb 15', desc: 'Floating hearts and gentle purple petals.', bg: 'from-[#FCE7F3] via-[#FDF2F8] to-[#EDE9FE]', particle: '♥', treeColor: '#EC4899' },
];

const SEASONS = [
  { key: 'winter', emoji: '⛄', name: 'Winter Season', range: 'Dec – Feb', desc: 'Snowfall and winter vibes.', bg: 'from-[#DBEAFE] via-[#EFF6FF] to-[#EDE9FE]', particle: '❄', treeColor: '#3B82F6' },
  { key: 'summer', emoji: '☀️', name: 'Summer Season', range: 'Mar – May', desc: 'Sunshine and warm breeze.', bg: 'from-[#FEF3C7] via-[#FFFBEB] to-[#FFEDD5]', particle: '✦', treeColor: '#F59E0B' },
  { key: 'monsoon', emoji: '🌧️', name: 'Monsoon Season', range: 'Jun – Sep', desc: 'Raindrops and calm clouds.', bg: 'from-[#E0F2FE] via-[#F0F9FF] to-[#E0E7FF]', particle: '•', treeColor: '#0EA5E9' },
  { key: 'autumn', emoji: '🍂', name: 'Autumn Season', range: 'Oct – Nov', desc: 'Falling amber autumn leaves.', bg: 'from-[#FFEDD5] via-[#FFF7ED] to-[#FEF3C7]', particle: '🍂', treeColor: '#D97706' },
];

function PongalCowSvg({ playState }) {
  const legA = { animation: 'fest-leg-a 0.6s ease-in-out infinite', animationPlayState: playState, transformOrigin: 'top center' };
  const legB = { animation: 'fest-leg-b 0.6s ease-in-out infinite', animationPlayState: playState, transformOrigin: 'top center' };
  return (
    <svg width="118" height="72" viewBox="-62 -56 124 72" fill="none">
      {/* Swaying tail */}
      <g style={{ animation: 'fest-tail 0.9s ease-in-out infinite', animationPlayState: playState, transformOrigin: '-34px -26px' }}>
        <path d="M-34,-26 Q-48,-22 -46,-8" stroke="#F8FAFC" strokeWidth="3.2" strokeLinecap="round" fill="none" />
        <circle cx="-46" cy="-7" r="4" fill="#92400E" />
      </g>

      {/* Back legs */}
      <g style={legB}><rect x="-28" y="-14" width="7" height="16" rx="3" fill="#E2E8F0" /><rect x="-28" y="0" width="7" height="4" rx="1.5" fill="#78350F" /></g>
      <g style={legA}><rect x="10" y="-14" width="7" height="16" rx="3" fill="#E2E8F0" /><rect x="10" y="0" width="7" height="4" rx="1.5" fill="#78350F" /></g>

      {/* Cow body */}
      <ellipse cx="-6" cy="-24" rx="30" ry="15" fill="#FFFFFF" stroke="#E2E8F0" strokeWidth="1.2" />
      {/* Brown/orange traditional spots */}
      <ellipse cx="-16" cy="-26" rx="9" ry="6" fill="#F59E0B" fillOpacity="0.85" />
      <ellipse cx="4" cy="-28" rx="6" ry="4" fill="#EA580C" fillOpacity="0.7" />
      {/* Decorated saddle cloth */}
      <path d="M-22,-36 Q-6,-42 12,-36 L10,-22 Q-6,-18 -20,-22 Z" fill="#EC4899" />
      <path d="M-20,-26 Q-6,-22 10,-26" stroke="#FDE047" strokeWidth="2.5" strokeDasharray="3 2" fill="none" />

      {/* Front legs */}
      <g style={legA}><rect x="-20" y="-13" width="7.5" height="16" rx="3" fill="#FFFFFF" stroke="#CBD5E1" strokeWidth="0.8" /><rect x="-20" y="1" width="7.5" height="4" rx="1.5" fill="#78350F" /></g>
      <g style={legB}><rect x="18" y="-13" width="7.5" height="16" rx="3" fill="#FFFFFF" stroke="#CBD5E1" strokeWidth="0.8" /><rect x="18" y="1" width="7.5" height="4" rx="1.5" fill="#78350F" /></g>

      {/* Colourful flower garland */}
      <path d="M16,-32 Q24,-18 28,-22" stroke="#F97316" strokeWidth="4" strokeLinecap="round" fill="none" />
      <path d="M16,-32 Q24,-18 28,-22" stroke="#FDE047" strokeWidth="2" strokeDasharray="3 4" strokeLinecap="round" fill="none" />
      {/* Swinging brass bell */}
      <g style={{ animation: 'fest-tail 0.6s ease-in-out infinite', animationPlayState: playState, transformOrigin: '24px -18px' }}>
        <circle cx="24" cy="-14" r="3.4" fill="#FBBF24" stroke="#B45309" strokeWidth="1" />
      </g>

      {/* Gently bobbing head */}
      <g style={{ animation: 'fest-head 1.1s ease-in-out infinite', animationPlayState: playState, transformOrigin: '24px -32px' }}>
        {/* Painted horns */}
        <path d="M26,-42 Q22,-54 16,-50" stroke="#EF4444" strokeWidth="3.5" strokeLinecap="round" fill="none" />
        <path d="M33,-41 Q38,-53 43,-48" stroke="#16A34A" strokeWidth="3.5" strokeLinecap="round" fill="none" />
        {/* Head */}
        <ellipse cx="32" cy="-33" rx="13" ry="11" fill="#FFFFFF" stroke="#E2E8F0" strokeWidth="1" />
        {/* Cute muzzle */}
        <ellipse cx="40" cy="-29" rx="7" ry="5.5" fill="#FECACA" />
        <circle cx="38" cy="-29" r="1" fill="#7F1D1D" />
        <circle cx="42" cy="-29" r="1" fill="#7F1D1D" />
        {/* Eye */}
        <circle cx="31" cy="-35" r="2.2" fill="#1E293B" />
        <circle cx="31.7" cy="-35.8" r="0.7" fill="#FFFFFF" />
        {/* Forehead tilak */}
        <circle cx="28" cy="-39" r="1.6" fill="#EF4444" />
      </g>
    </svg>
  );
}

function PongalPotProps({ playState }) {
  return (
    <div className="absolute left-5 bottom-2 flex items-end gap-1.5 z-10">
      {/* Pair of sugarcane stalks */}
      <svg width="20" height="64" viewBox="0 0 20 64" fill="none">
        <line x1="6" y1="62" x2="6" y2="8" stroke="#16A34A" strokeWidth="4" strokeLinecap="round" />
        <line x1="13" y1="62" x2="13" y2="12" stroke="#15803D" strokeWidth="4" strokeLinecap="round" />
        <path d="M6,10 Q0,2 10,0 M13,12 Q20,4 11,2" stroke="#22C55E" strokeWidth="2.5" strokeLinecap="round" fill="none" />
      </svg>
      {/* Bubbling overflowing Pongal pot */}
      <svg width="42" height="44" viewBox="0 0 42 44" fill="none">
        {/* Overflowing steam */}
        <g style={{ animation: 'fest-steam 1.6s ease-in-out infinite', animationPlayState: playState }}>
          <path d="M16,12 Q14,6 17,2" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" opacity="0.85" />
          <path d="M25,12 Q27,6 24,2" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" opacity="0.85" />
        </g>
        {/* Pot body */}
        <ellipse cx="21" cy="30" rx="14" ry="12" fill="#C2410C" />
        <path d="M11,24 Q21,29 31,24" stroke="#FDE047" strokeWidth="2" fill="none" />
        {/* Pot rim */}
        <ellipse cx="21" cy="18" rx="9" ry="3.5" fill="#9A3412" />
        {/* Overflowing white rice */}
        <ellipse cx="21" cy="17" rx="8" ry="4" fill="#FFFFFF" />
        <circle cx="15" cy="20" r="3" fill="#FFFFFF" />
        <circle cx="27" cy="20" r="3" fill="#FFFFFF" />
      </svg>
    </div>
  );
}

function NewYearFlipPill({ playState }) {
  const [is2027, setIs2027] = React.useState(true);
  React.useEffect(() => {
    if (playState === 'paused') return;
    const id = setInterval(() => setIs2027((v) => !v), 2200);
    return () => clearInterval(id);
  }, [playState]);

  return (
    <div
      className="flex items-center gap-2 px-4 py-1.5 rounded-full bg-gradient-to-r from-[#261059] via-[#4C1D95] to-[#261059] border border-[#FDE047]/60 shadow-[0_0_24px_rgba(168,85,247,0.6)]"
      style={{ animation: 'fest-bounce 1.2s ease-in-out infinite', animationPlayState: playState }}
    >
      <span className="text-xl leading-none">🎆</span>
      <span className="text-2xl font-black tracking-wider bg-gradient-to-r from-[#FDE047] via-white to-[#C084FC] bg-clip-text text-transparent inline-flex items-center">
        202
        <span key={is2027 ? '7' : '6'} className="inline-block">
          {is2027 ? '7' : '6'}
        </span>
      </span>
      <span className="text-xl leading-none">✨</span>
    </div>
  );
}

function CharacterForFestival({ itemKey, playState }) {
  if (itemKey === 'pongal') return <PongalCowSvg playState={playState} />;
  if (itemKey === 'christmas') {
    return (
      <svg width="116" height="62" viewBox="-68 -48 96 50" fill="none">
        <path d="M-58,-18 L-22,-18 L-22,-6 Q-40,-3 -54,-8 Z" fill="#DC2626" />
        <path d="M-60,-2 L-20,-2 Q-15,-2 -16,-7" stroke="#F59E0B" strokeWidth="2.2" strokeLinecap="round" />
        <rect x="-50" y="-28" width="10" height="10" rx="2" fill="#7047EB" />
        <rect x="-46" y="-28" width="2" height="10" fill="#FDE047" />
        <rect x="-38" y="-26" width="9" height="9" rx="2" fill="#10B981" />
        <line x1="-22" y1="-16" x2="-4" y2="-20" stroke="#B45309" strokeWidth="1.4" />
        <circle cx="-5" cy="-25" r="7.5" fill="#92400E" />
        <rect x="-2" y="-7" width="7" height="6" rx="2.5" fill="#1F2937" style={{ animation: 'fest-leg-a 0.45s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="4" y="-7" width="7" height="6" rx="2.5" fill="#1F2937" style={{ animation: 'fest-leg-b 0.45s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="-4" y="-24" width="16" height="18" rx="6" fill="#DC2626" />
        <rect x="-4" y="-14" width="16" height="3" fill="#111827" />
        <rect x="3" y="-14.5" width="4" height="4" fill="#FBBF24" />
        <circle cx="5" cy="-29" r="6.2" fill="#FED7AA" />
        <circle cx="7" cy="-26" r="5" fill="#FFFFFF" />
        <path d="M-1,-33 L10,-33 L1,-43 Z" fill="#DC2626" />
        <rect x="-2" y="-34" width="14" height="3.2" rx="1.6" fill="#FFFFFF" />
        <circle cx="0" cy="-43" r="2.5" fill="#FFFFFF" />
      </svg>
    );
  }
  if (itemKey === 'diwali') {
    return (
      <svg width="72" height="62" viewBox="-36 -54 72 62" fill="none">
        <rect x="-8" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-a 0.55s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="2" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-b 0.55s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="-11" y="-30" width="22" height="22" rx="8" fill="#F59E0B" />
        <circle cx="0" cy="-38" r="9" fill="#FED7AA" />
        <circle cx="-3" cy="-39" r="1.4" fill="#1E293B" />
        <circle cx="3" cy="-39" r="1.4" fill="#1E293B" />
        {/* Glowing flickering diya */}
        <path d="M12,-18 Q20,-10 28,-18 Z" fill="#B45309" />
        <ellipse cx="20" cy="-23" rx="4" ry="6" fill="#FDE047" style={{ animation: 'fest-steam 0.5s ease-in-out infinite', animationPlayState: playState }} />
      </svg>
    );
  }
  if (itemKey === 'republic' || itemKey === 'independence') {
    return (
      <svg width="78" height="66" viewBox="-36 -58 78 66" fill="none">
        <rect x="-8" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-a 0.55s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="2" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-b 0.55s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="-11" y="-30" width="22" height="22" rx="8" fill="#FFFFFF" stroke="#CBD5E1" strokeWidth="1" />
        <circle cx="0" cy="-38" r="9" fill="#FED7AA" />
        {/* Indian Tricolour Flag */}
        <line x1="14" y1="-8" x2="14" y2="-54" stroke="#78350F" strokeWidth="2.5" strokeLinecap="round" />
        <rect x="14" y="-54" width="22" height="5" fill="#FF9933" />
        <rect x="14" y="-49" width="22" height="5" fill="#FFFFFF" />
        <circle cx="25" cy="-46.5" r="1.9" stroke="#000080" strokeWidth="0.9" fill="none" />
        <rect x="14" y="-44" width="22" height="5" fill="#138808" />
      </svg>
    );
  }
  if (itemKey === 'holi') {
    return (
      <svg width="72" height="62" viewBox="-36 -54 72 62" fill="none">
        <circle cx="-18" cy="-34" r="6" fill="#EC4899" fillOpacity="0.6" />
        <circle cx="20" cy="-38" r="7" fill="#22D3EE" fillOpacity="0.6" />
        <rect x="-8" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-a 0.35s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="2" y="-10" width="6" height="12" rx="3" fill="#1E293B" style={{ animation: 'fest-leg-b 0.35s ease-in-out infinite', animationPlayState: playState }} />
        <rect x="-11" y="-30" width="22" height="22" rx="8" fill="#8B5CF6" />
        <circle cx="0" cy="-38" r="9" fill="#FED7AA" />
      </svg>
    );
  }
  if (itemKey === 'newyear') {
    return (
      <div className="flex items-center gap-3">
        <svg width="56" height="62" viewBox="-28 -54 56 62" fill="none">
          <rect x="-7" y="-10" width="5.5" height="12" rx="2.5" fill="#E2E8F0" style={{ animation: 'fest-leg-a 0.4s ease-in-out infinite', animationPlayState: playState }} />
          <rect x="2" y="-10" width="5.5" height="12" rx="2.5" fill="#E2E8F0" style={{ animation: 'fest-leg-b 0.4s ease-in-out infinite', animationPlayState: playState }} />
          <rect x="-10" y="-30" width="20" height="22" rx="8" fill="#A855F7" />
          <circle cx="0" cy="-38" r="8.5" fill="#FED7AA" />
          <path d="M-10,-26 L-20,-42 M10,-26 L20,-42" stroke="#A855F7" strokeWidth="4.5" strokeLinecap="round" />
        </svg>
        <NewYearFlipPill playState={playState} />
      </div>
    );
  }
  return <span className="text-5xl leading-none drop-shadow-sm">{FESTIVALS.concat(SEASONS).find((f) => f.key === itemKey)?.emoji || '✨'}</span>;
}

function FestivalLiveBanner({ item, replayKey, isPlaying, speed, previewMode }) {
  const playState = isPlaying ? 'running' : 'paused';
  const duration = Math.max(2.5, 7 / speed);
  const particles = [
    { left: '12%', top: '20%', size: 12 },
    { left: '26%', top: '34%', size: 11 },
    { left: '42%', top: '16%', size: 13 },
    { left: '60%', top: '22%', size: 11 },
    { left: '74%', top: '36%', size: 12 },
    { left: '86%', top: '18%', size: 13 },
  ];

  return (
    <div className={previewMode === 'mobile' ? 'max-w-md mx-auto' : 'w-full'}>
      <div
        key={`${item.key}-${replayKey}`}
        className={`relative h-32 rounded-2xl bg-gradient-to-r ${item.bg} border border-[#E0D6FF] overflow-hidden flex items-end justify-center px-6 pb-3`}
      >
        <style>{`
          @keyframes fest-walk {
            0% { transform: translateX(-180px); }
            100% { transform: translateX(180px); }
          }
          @keyframes fest-bounce {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-3px); }
          }
          @keyframes fest-leg-a {
            0%, 100% { transform: rotate(-14deg); }
            50% { transform: rotate(14deg); }
          }
          @keyframes fest-leg-b {
            0%, 100% { transform: rotate(14deg); }
            50% { transform: rotate(-14deg); }
          }
          @keyframes fest-tail {
            0%, 100% { transform: rotate(-10deg); }
            50% { transform: rotate(12deg); }
          }
          @keyframes fest-head {
            0%, 100% { transform: translateY(0px) rotate(-2deg); }
            50% { transform: translateY(-2px) rotate(3deg); }
          }
          @keyframes fest-steam {
            0%, 100% { transform: translateY(0px); opacity: 0.7; }
            50% { transform: translateY(-4px); opacity: 1; }
          }
        `}</style>

        {particles.map((p, i) => (
          <span
            key={i}
            className="pointer-events-none select-none absolute text-[#60A5FA]/80 leading-none"
            style={{ left: p.left, top: p.top, fontSize: `${p.size}px` }}
          >
            {item.particle}
          </span>
        ))}

        <div className="pointer-events-none absolute inset-x-0 bottom-0 h-5 bg-white/65 rounded-t-[50%]" />

        {item.key === 'pongal' ? (
          <PongalPotProps playState={playState} />
        ) : (
          <div className="absolute left-6 bottom-2 flex items-end gap-1 z-10">
            <svg width="42" height="58" viewBox="0 0 36 52" fill="none">
              <rect x="15.5" y="42" width="5" height="9" fill="#78350F" />
              <polygon points="4,42 32,42 18,26" fill={item.treeColor} />
              <polygon points="7,32 29,32 18,17" fill={item.treeColor} />
              <polygon points="10,23 26,23 18,10" fill={item.treeColor} />
              <circle cx="18" cy="8" r="4" fill="#FDE047" />
            </svg>
          </div>
        )}

        <div
          className="relative z-10"
          style={{
            animation: `fest-walk ${duration}s linear infinite`,
            animationPlayState: playState,
          }}
        >
          <div style={{ animation: 'fest-bounce 0.45s ease-in-out infinite', animationPlayState: playState }}>
            <CharacterForFestival itemKey={item.key} playState={playState} />
          </div>
        </div>

        <div className="absolute right-6 bottom-2 flex items-end gap-1 z-10">
          <svg width="42" height="58" viewBox="0 0 36 52" fill="none">
            <rect x="15.5" y="42" width="5" height="9" fill="#78350F" />
            <polygon points="4,42 32,42 18,26" fill={item.treeColor} />
            <polygon points="7,32 29,32 18,17" fill={item.treeColor} />
            <polygon points="10,23 26,23 18,10" fill={item.treeColor} />
            <circle cx="18" cy="8" r="4" fill="#FDE047" />
          </svg>
        </div>
      </div>
    </div>
  );
}

export default function FestivalSettings() {
  const [tab, setTab] = useState('festivals');
  const [selected, setSelected] = useState(FESTIVALS.find((f) => f.key === 'newyear') || FESTIVALS[0]);
  const [replayKey, setReplayKey] = useState(0);
  const [isPlaying, setIsPlaying] = useState(true);
  const [speed, setSpeed] = useState(1);
  const [previewMode, setPreviewMode] = useState('website');
  const [showFullCelebration, setShowFullCelebration] = useState(false);
  const [enabledMap, setEnabledMap] = useState(() => {
    try {
      const saved = localStorage.getItem('chattrix_festivals_enabled');
      if (saved) return JSON.parse(saved);
    } catch {}
    return Object.fromEntries([...FESTIVALS, ...SEASONS].map((f) => [f.key, true]));
  });
  const [editingFestival, setEditingFestival] = useState(null);
  const [toast, setToast] = useState('');

  const list = tab === 'festivals' ? FESTIVALS : SEASONS;

  const showNotice = (msg) => {
    setToast(msg);
    setTimeout(() => setToast(''), 3000);
  };

  return (
    <div className="space-y-5 animate-fade-in">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="h-11 w-11 rounded-2xl bg-[#EFEAFF] text-[#7047EB] border border-[#E0D6FF] flex items-center justify-center shrink-0">
            <Sparkles className="h-5 w-5" />
          </div>
          <div>
            <h1 className="text-2xl font-extrabold tracking-tight text-[var(--text-primary)]">
              Festival Animations
            </h1>
            <p className="text-xs text-[var(--text-secondary)]">
              Articulated animated characters synced automatically with the Chattrix mobile app.
            </p>
          </div>
        </div>

        <span className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full bg-white text-[#5B32D6] border border-[#E0D6FF] text-xs font-semibold shrink-0 self-start sm:self-auto shadow-xs">
          <Lock className="h-3.5 w-3.5" />
          Read-only Schedule
        </span>
      </div>

      <ToastNotification
        type="success"
        message={toast}
        onClose={() => setToast('')}
      />

      {/* Live Preview with Play/Pause/Restart + Mobile/Website + Speed */}
      <div className="bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm p-5 space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <CalendarDays className="h-4.5 w-4.5 text-[#7047EB]" />
            <div>
              <h2 className="text-sm font-bold text-[var(--text-primary)]">
                Live Character Preview — {selected.name}
              </h2>
              <p className="text-[11px] text-[var(--text-secondary)]">
                {selected.desc}
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <div className="inline-flex rounded-lg border border-[var(--border-main)] bg-[var(--bg-muted)] p-0.5">
              <button
                type="button"
                onClick={() => setPreviewMode('website')}
                className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-[11px] font-semibold cursor-pointer ${previewMode === 'website' ? 'bg-white text-[#7047EB] shadow-xs' : 'text-[var(--text-secondary)]'}`}
              >
                <Monitor className="h-3 w-3" /> Web
              </button>
              <button
                type="button"
                onClick={() => setPreviewMode('mobile')}
                className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-[11px] font-semibold cursor-pointer ${previewMode === 'mobile' ? 'bg-white text-[#7047EB] shadow-xs' : 'text-[var(--text-secondary)]'}`}
              >
                <Smartphone className="h-3 w-3" /> Mobile
              </button>
            </div>

            <button
              type="button"
              onClick={() => setIsPlaying((p) => !p)}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-[#DDD6FE] bg-white text-[#6C3CE9] text-[11px] font-semibold cursor-pointer"
            >
              {isPlaying ? <Pause className="h-3 w-3" /> : <Play className="h-3 w-3" />}
              {isPlaying ? 'Pause' : 'Play'}
            </button>

            <button
              type="button"
              onClick={() => { setIsPlaying(true); setReplayKey((k) => k + 1); }}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-[var(--border-main)] bg-white text-[var(--text-primary)] text-[11px] font-semibold cursor-pointer"
            >
              <RotateCcw className="h-3 w-3" /> Restart
            </button>

            <label className="inline-flex items-center gap-1.5 text-[11px] font-medium text-[var(--text-secondary)]">
              Speed {speed.toFixed(1)}×
              <input
                type="range"
                min="0.5"
                max="2"
                step="0.1"
                value={speed}
                onChange={(e) => setSpeed(Number(e.target.value))}
                className="w-16 accent-[#7047EB]"
              />
            </label>
          </div>
        </div>

        <FestivalLiveBanner
          item={selected}
          replayKey={replayKey}
          isPlaying={isPlaying}
          speed={speed}
          previewMode={previewMode}
        />
      </div>

      {/* Festival / Season Cards Grid */}
      <div className="bg-[var(--bg-card)] rounded-2xl border border-[var(--border-main)] shadow-sm p-5 space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <List className="h-4.5 w-4.5 text-[#7047EB]" />
            <div>
              <h2 className="text-sm font-bold text-[var(--text-primary)]">
                {tab === 'festivals' ? `Festival Animations (${FESTIVALS.length})` : `Seasonal Themes (${SEASONS.length})`}
              </h2>
              <p className="text-[11px] text-[var(--text-secondary)]">
                Click Preview on any festival to watch its unique animated character
              </p>
            </div>
          </div>

          <div className="inline-flex items-center gap-1.5 p-1 rounded-full bg-[var(--bg-muted)] border border-[var(--border-main)] self-start sm:self-auto">
            <button
              type="button"
              onClick={() => setTab('festivals')}
              className={`px-4 py-1.5 rounded-full text-xs font-semibold transition-all cursor-pointer ${tab === 'festivals' ? 'bg-[#7047EB] text-white shadow-sm' : 'text-[var(--text-secondary)]'
                }`}
            >
              Festivals
            </button>
            <button
              type="button"
              onClick={() => setTab('seasons')}
              className={`px-4 py-1.5 rounded-full text-xs font-semibold transition-all cursor-pointer ${tab === 'seasons' ? 'bg-[#7047EB] text-white shadow-sm' : 'text-[var(--text-secondary)]'
                }`}
            >
              Seasons
            </button>
          </div>
        </div>

        <div className="grid grid-cols-1 xl:grid-cols-2 gap-4">
          {list.map((item) => {
            const isSelected = selected.key === item.key;
            const isEnabled = enabledMap[item.key] !== false;
            return (
              <div
                key={item.key}
                className={`p-3 rounded-2xl border transition-all flex items-center gap-3.5 ${
                  isSelected
                    ? 'bg-[#F8F5FF] border-[#C4B5FD] shadow-sm'
                    : 'bg-white border-[#E9E5FF] hover:border-[#C4B5FD]'
                }`}
              >
                <div className={`w-36 h-[88px] rounded-xl bg-gradient-to-br ${item.bg} border border-black/5 flex items-center justify-center shrink-0 overflow-hidden`}>
                  {item.key === 'pongal' ? (
                    <svg width="118" height="72" viewBox="-65 -52 130 68" fill="none">
                      <line x1="-50" y1="12" x2="-50" y2="-44" stroke="#16A34A" strokeWidth="4" strokeLinecap="round" />
                      <line x1="-42" y1="12" x2="-42" y2="-38" stroke="#15803D" strokeWidth="4" strokeLinecap="round" />
                      <ellipse cx="-24" cy="-6" rx="14" ry="12" fill="#C2410C" />
                      <ellipse cx="-24" cy="-16" rx="9" ry="4" fill="#FFFFFF" />
                      <ellipse cx="20" cy="-14" rx="22" ry="12" fill="#FFFFFF" stroke="#E2E8F0" strokeWidth="1.2" />
                      <path d="M8,-23 Q20,-28 34,-23 L32,-12 Q20,-8 10,-12 Z" fill="#EC4899" />
                      <ellipse cx="46" cy="-22" rx="10" ry="8.5" fill="#FFFFFF" stroke="#E2E8F0" strokeWidth="1.2" />
                      <path d="M41,-29 Q38,-38 34,-35" stroke="#EF4444" strokeWidth="2.8" strokeLinecap="round" />
                      <path d="M48,-29 Q52,-38 56,-35" stroke="#16A34A" strokeWidth="2.8" strokeLinecap="round" />
                      <circle cx="45" cy="-23" r="1.8" fill="#1E293B" />
                      <ellipse cx="53" cy="-19" rx="5" ry="3.5" fill="#FECACA" />
                    </svg>
                  ) : item.key === 'newyear' ? (
                    <div className="flex flex-col items-center justify-center">
                      <span className="text-2xl font-black tracking-wider bg-gradient-to-r from-[#FDE047] via-white to-[#C084FC] bg-clip-text text-transparent">
                        2027
                      </span>
                      <span className="text-xs text-yellow-200 tracking-widest">✦ 🎆 ✦</span>
                    </div>
                  ) : item.key === 'christmas' ? (
                    <svg width="112" height="72" viewBox="0 0 106 68" fill="none">
                      <polygon points="8,58 34,58 21,28" fill="#15803D" />
                      <polygon points="12,42 30,42 21,18" fill="#16A34A" />
                      <circle cx="21" cy="14" r="3.5" fill="#FDE047" />
                      <polygon points="72,58 98,58 85,28" fill="#15803D" />
                      <polygon points="76,42 94,42 85,18" fill="#16A34A" />
                      <circle cx="85" cy="14" r="3.5" fill="#FDE047" />
                      <rect x="44" y="34" width="18" height="20" rx="7" fill="#DC2626" />
                      <circle cx="53" cy="27" r="7.5" fill="#FED7AA" />
                      <circle cx="53" cy="31" r="6" fill="#FFFFFF" />
                      <path d="M46,22 L60,22 L53,10 Z" fill="#DC2626" />
                    </svg>
                  ) : item.key === 'diwali' ? (
                    <svg width="106" height="68" viewBox="0 0 100 64" fill="none">
                      <path d="M18,40 Q50,62 82,40 Z" fill="#C2410C" />
                      <ellipse cx="50" cy="40" rx="32" ry="8" fill="#F59E0B" />
                      <path d="M50,12 Q36,28 50,38 Q64,28 50,12 Z" fill="#FDE047" />
                      <path d="M50,20 Q42,30 50,36 Q58,30 50,20 Z" fill="#F97316" />
                    </svg>
                  ) : item.key === 'republic' || item.key === 'independence' ? (
                    <svg width="102" height="68" viewBox="0 0 96 64" fill="none">
                      <line x1="20" y1="8" x2="20" y2="58" stroke="#78350F" strokeWidth="3.5" strokeLinecap="round" />
                      <rect x="20" y="12" width="54" height="11" fill="#FF9933" />
                      <rect x="20" y="23" width="54" height="11" fill="#FFFFFF" />
                      <circle cx="47" cy="28.5" r="4" stroke="#000080" strokeWidth="1.5" fill="none" />
                      <rect x="20" y="34" width="54" height="11" fill="#138808" />
                    </svg>
                  ) : (
                    <span className="text-4xl leading-none">{item.emoji}</span>
                  )}
                </div>

                <div className="min-w-0 flex-1">
                  <p className="text-sm font-extrabold text-[#1E1B4B] truncate">
                    {item.name} <span className="ml-0.5">{item.emoji}</span>
                  </p>
                  <p className="text-[11.5px] text-[#6B6575] line-clamp-2 mt-0.5 leading-snug">
                    {item.desc}
                  </p>
                </div>

                <div className="flex flex-col items-end gap-2 shrink-0">
                  <div className="flex items-center gap-2">
                    <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-[#EFEAFF] text-[#5B32D6] text-[10.5px] font-semibold">
                      <CalendarDays className="h-3 w-3" />
                      {item.range}
                    </span>
                    <button
                      type="button"
                      onClick={() => {
                        setEnabledMap((prev) => {
                          const next = { ...prev, [item.key]: !isEnabled };
                          try {
                            localStorage.setItem('chattrix_festivals_enabled', JSON.stringify(next));
                            window.dispatchEvent(new Event('chattrix:festivals-updated'));
                          } catch {}
                          return next;
                        });
                        showNotice(`${item.name} ${isEnabled ? 'disabled' : 'enabled'}.`);
                      }}
                      className={`relative inline-flex h-[22px] w-10 items-center rounded-full transition-colors cursor-pointer ${
                        isEnabled ? 'bg-[#7047EB]' : 'bg-slate-300'
                      }`}
                      aria-label={`Toggle ${item.name}`}
                    >
                      <span
                        className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${
                          isEnabled ? 'translate-x-5' : 'translate-x-1'
                        }`}
                      />
                    </button>
                  </div>

                  <div className="flex items-center gap-2">
                    <span
                      className={`inline-flex items-center gap-1 text-[11px] font-semibold ${
                        isEnabled ? 'text-emerald-600' : 'text-slate-400'
                      }`}
                    >
                      <span
                        className={`h-1.5 w-1.5 rounded-full ${
                          isEnabled ? 'bg-emerald-500' : 'bg-slate-400'
                        }`}
                      />
                      {isEnabled ? 'Active' : 'Disabled'}
                    </span>

                    <button
                      type="button"
                      onClick={() => {
                        setSelected(item);
                        setIsPlaying(true);
                        setReplayKey((k) => k + 1);
                      }}
                      className="inline-flex items-center gap-1 px-3 py-1 rounded-xl border border-[#DDD6FE] bg-white text-[#5B32D6] hover:bg-[#F5F3FF] text-[11px] font-bold cursor-pointer"
                    >
                      Preview <Play className="h-2.5 w-2.5 fill-current" />
                    </button>

                    <button
                      type="button"
                      onClick={() => setEditingFestival(item)}
                      className="p-1.5 rounded-xl border border-[#E9E5FF] bg-white text-[#5B32D6] hover:bg-[#F5F3FF] cursor-pointer"
                      title="Configure festival"
                    >
                      <Settings className="h-3.5 w-3.5" />
                    </button>
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {editingFestival && (
          <div className="fixed inset-0 z-[150] flex items-center justify-center bg-slate-950/50 backdrop-blur-xs p-4">
            <div className="w-full max-w-sm rounded-2xl bg-white border border-[#E9E5FF] shadow-2xl p-5 space-y-4">
              <div className="flex items-center justify-between">
                <h3 className="text-sm font-bold text-[#1E1B4B]">
                  {editingFestival.name} {editingFestival.emoji}
                </h3>
                <button
                  type="button"
                  onClick={() => setEditingFestival(null)}
                  className="p-1 text-slate-400 hover:text-slate-700 cursor-pointer"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>
              <p className="text-xs text-[#6B6575]">{editingFestival.desc}</p>
              <div className="text-xs font-semibold text-[#5B32D6] bg-[#EFEAFF] rounded-xl px-3 py-2">
                Schedule Window: {editingFestival.range}
              </div>
              <div className="flex justify-end">
                <button
                  type="button"
                  onClick={() => setEditingFestival(null)}
                  className="px-4 py-2 rounded-xl bg-[#7047EB] text-white text-xs font-semibold cursor-pointer"
                >
                  Done
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Quick Actions Footer */}
      <div className="bg-[#F3EFFF] rounded-2xl border border-[#E0D6FF] p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="h-9 w-9 rounded-full bg-white text-[#7047EB] flex items-center justify-center shadow-xs shrink-0">
            <CheckCircle2 className="h-4.5 w-4.5" />
          </div>
          <div>
            <p className="text-xs font-bold text-[#1E1B4B]">Quick Actions</p>
            <p className="text-[11px] text-[#6B6575]">Test festival animations and sync status</p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onClick={() => {
              setTab('festivals');
              setSelected(FESTIVALS[0]);
              setSpeed(1);
              setIsPlaying(true);
              setReplayKey((k) => k + 1);
              showNotice('Preview reset to Pongal (decorated walking cow).');
            }}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-white border border-[#DDD6FE] text-[#1E1B4B] hover:bg-[#F8F5FF] text-xs font-semibold cursor-pointer"
          >
            <RotateCcw className="h-3.5 w-3.5 text-[#7047EB]" /> Reset to Default
          </button>

          <button
            type="button"
            onClick={() => {
              setIsPlaying(true);
              setReplayKey((k) => k + 1);
              showNotice(`Replaying "${selected.name}" animation.`);
            }}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-white border border-[#DDD6FE] text-[#6C3CE9] hover:bg-[#F8F5FF] text-xs font-semibold cursor-pointer"
          >
            <Play className="h-3.5 w-3.5" /> Test Animation
          </button>

          <button
            type="button"
            onClick={() => showNotice('Schedule is automatic and synced with the Chattrix mobile app!')}
            className="inline-flex items-center gap-1.5 px-5 py-2 rounded-xl bg-[#7047EB] hover:bg-[#5633C8] text-white text-xs font-semibold shadow-md shadow-purple-600/25 cursor-pointer"
          >
            <Rocket className="h-3.5 w-3.5" /> Publish Changes
          </button>
        </div>
      </div>
    </div>
  );
}
