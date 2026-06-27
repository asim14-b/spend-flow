"use client";

import { catColor } from "@/lib/format";
import { Icon } from "../ui/Icon";

export function CategoryAvatar({
  icon,
  colorToken,
  size = 44,
  filled = false,
}: {
  icon: string;
  colorToken: string;
  size?: number;
  filled?: boolean;
}) {
  const color = catColor(colorToken);
  return (
    <div
      className="flex shrink-0 items-center justify-center rounded-full"
      style={{
        width: size,
        height: size,
        background: filled ? color : `color-mix(in srgb, ${color} 16%, white)`,
      }}
    >
      <Icon name={icon} size={Math.round(size * 0.5)} color={filled ? "#fff" : color} />
    </div>
  );
}

export function CategoryChip({
  label,
  icon,
  colorToken,
  selected = false,
  onClick,
}: {
  label: string;
  icon?: string;
  colorToken?: string;
  selected?: boolean;
  onClick?: () => void;
}) {
  const color = colorToken ? catColor(colorToken) : "var(--brand-500)";
  return (
    <button
      type="button"
      onClick={onClick}
      className="inline-flex h-10 shrink-0 items-center gap-[7px] rounded-pill pl-3 pr-[14px] text-[14px] font-semibold font-body transition-all duration-150"
      style={{
        background: selected ? color : "var(--surface-card)",
        color: selected ? "#fff" : "var(--text-body)",
        border: `1.5px solid ${selected ? color : "var(--border-subtle)"}`,
        boxShadow: selected ? "var(--shadow-sm)" : "none",
      }}
    >
      {icon && <Icon name={icon} size={19} color={selected ? "#fff" : color} />}
      {label}
    </button>
  );
}
