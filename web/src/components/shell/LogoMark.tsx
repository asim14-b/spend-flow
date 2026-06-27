export function LogoMark({ size = 40, onBrand = false }: { size?: number; onBrand?: boolean }) {
  return (
    <svg width={size} height={size} viewBox="0 0 96 96" fill="none" aria-hidden>
      <defs>
        <linearGradient id="sf-logo" x1="0" y1="0" x2="96" y2="96" gradientUnits="userSpaceOnUse">
          <stop stopColor="#7C3AED" />
          <stop offset="0.45" stopColor="#4F46E5" />
          <stop offset="1" stopColor="#2563EB" />
        </linearGradient>
      </defs>
      <rect
        width="96"
        height="96"
        rx="26"
        fill={onBrand ? "rgba(255,255,255,.18)" : "url(#sf-logo)"}
      />
      <path
        d="M24 60c6 0 9-6 16-6s10 6 16 6 12-8 12-8"
        stroke="#fff"
        strokeWidth="7"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      <path
        d="M24 44c6 0 9-10 16-10s10 10 16 10"
        stroke="#fff"
        strokeWidth="7"
        strokeLinecap="round"
        strokeLinejoin="round"
        opacity=".6"
      />
      <circle cx="64" cy="34" r="6.5" fill="#fff" />
    </svg>
  );
}
