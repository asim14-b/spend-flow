import { CSSProperties, ReactNode } from "react";

type Tone = "plain" | "sunken" | "brand";

const toneCls: Record<Tone, string> = {
  plain: "bg-card border border-slate-100 shadow-sm text-fg-body",
  sunken: "bg-sunken border border-slate-200 text-fg-body",
  brand: "bg-brand-gradient shadow-brand text-white",
};

export function Card({
  children,
  tone = "plain",
  className = "",
  style,
  onClick,
}: {
  children: ReactNode;
  tone?: Tone;
  className?: string;
  style?: CSSProperties;
  onClick?: () => void;
}) {
  return (
    <div
      onClick={onClick}
      style={style}
      className={`rounded-xl p-5 ${toneCls[tone]} ${onClick ? "cursor-pointer" : ""} ${className}`}
    >
      {children}
    </div>
  );
}
