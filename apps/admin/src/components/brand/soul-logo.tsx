import { useId } from 'react';

/** SOUL mark: an original sound-wave orb (see docs/design-system/brand). */
export function SoulMark({ size = 36, className }: { size?: number; className?: string }) {
  // Unique gradient ids: several marks can be on one page (and some hidden via CSS).
  const uid = useId().replace(/:/g, '');
  const orb = `soul-orb-${uid}`;
  const gold = `soul-gold-${uid}`;
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 64 64"
      role="img"
      aria-label="SOUL"
      className={className}
    >
      <defs>
        <linearGradient id={orb} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#6B4FA8" />
          <stop offset="1" stopColor="#302052" />
        </linearGradient>
        <linearGradient id={gold} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#F3DDA2" />
          <stop offset="1" stopColor="#B8934A" />
        </linearGradient>
      </defs>
      <rect width="64" height="64" rx="16" fill={`url(#${orb})`} />
      <circle
        cx="32"
        cy="32"
        r="21"
        fill="none"
        stroke="#E6C77A"
        strokeOpacity="0.35"
        strokeWidth="1.5"
      />
      <g fill={`url(#${gold})`}>
        <rect x="17" y="27" width="4" height="10" rx="2" />
        <rect x="24" y="21" width="4" height="22" rx="2" />
        <rect x="31" y="15" width="4" height="34" rx="2" />
        <rect x="38" y="21" width="4" height="22" rx="2" />
        <rect x="45" y="27" width="4" height="10" rx="2" />
      </g>
    </svg>
  );
}

export function SoulWordmark({ tagline }: { tagline?: string }) {
  return (
    <div className="flex items-center gap-3" dir="ltr">
      <SoulMark />
      <div className="leading-tight">
        <div className="soul-gold-text text-lg font-bold tracking-[0.3em]">SOUL</div>
        {tagline ? <div className="text-xs text-soul-muted">{tagline}</div> : null}
      </div>
    </div>
  );
}
