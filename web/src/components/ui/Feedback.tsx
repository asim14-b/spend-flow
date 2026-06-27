import { ReactNode } from "react";
import { Icon } from "./Icon";

type BadgeTone = "neutral" | "brand" | "success" | "warning" | "danger";

const badgeCls: Record<BadgeTone, string> = {
  neutral: "bg-slate-100 text-slate-600",
  brand: "bg-brand-50 text-brand-600",
  success: "bg-success-soft text-success",
  warning: "bg-warning-soft text-[#b45309]",
  danger: "bg-danger-soft text-danger",
};

export function Badge({
  children,
  tone = "neutral",
  icon,
}: {
  children: ReactNode;
  tone?: BadgeTone;
  icon?: string;
}) {
  return (
    <span
      className={`inline-flex h-6 items-center gap-1 rounded-pill px-[10px] text-[12px] font-semibold font-body ${badgeCls[tone]}`}
    >
      {icon && <Icon name={icon} size={15} />}
      {children}
    </span>
  );
}

type BannerTone = "info" | "success" | "caution" | "danger";

const bannerStyle: Record<
  BannerTone,
  { bg: string; accent: string; fg: string; icon: string }
> = {
  info: { bg: "var(--info-soft)", accent: "var(--info)", fg: "#1e3a8a", icon: "info" },
  success: {
    bg: "var(--success-soft)",
    accent: "var(--success)",
    fg: "#14532d",
    icon: "check_circle",
  },
  caution: {
    bg: "var(--warning-soft)",
    accent: "var(--warning)",
    fg: "#7c2d12",
    icon: "warning",
  },
  danger: { bg: "var(--danger-soft)", accent: "var(--danger)", fg: "#7f1d1d", icon: "error" },
};

export function AlertBanner({
  tone = "caution",
  title,
  message,
  onDismiss,
}: {
  tone?: BannerTone;
  title?: string;
  message: string;
  onDismiss?: () => void;
}) {
  const s = bannerStyle[tone];
  return (
    <div
      role="alert"
      className="flex items-start gap-3 rounded-lg px-4 py-[14px] font-body"
      style={{ background: s.bg, borderLeft: `4px solid ${s.accent}` }}
    >
      <Icon name={s.icon} size={22} color={s.accent} />
      <div className="min-w-0 flex-1">
        {title && (
          <div className="text-[14px] font-bold" style={{ color: s.fg }}>
            {title}
          </div>
        )}
        {message && (
          <div
            className="text-[13px] leading-[1.4]"
            style={{ color: s.fg, opacity: 0.85, marginTop: title ? 2 : 0 }}
          >
            {message}
          </div>
        )}
      </div>
      {onDismiss && (
        <button onClick={onDismiss} aria-label="Dismiss" className="p-[2px]">
          <Icon name="close" size={20} color={s.accent} />
        </button>
      )}
    </div>
  );
}
