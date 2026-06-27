"use client";

import { CategorySlice } from "@/lib/types";
import { catColor } from "@/lib/format";
import { AmountText } from "../ui/AmountText";

/** Pure-SVG donut of spend-by-category, with the total in the center. */
export function DonutChart({
  data,
  size = 180,
  thickness = 26,
  centerLabel = "Spent",
}: {
  data: CategorySlice[];
  size?: number;
  thickness?: number;
  centerLabel?: string;
}) {
  const total = data.reduce((s, d) => s + d.value, 0) || 1;
  const r = (size - thickness) / 2;
  const c = 2 * Math.PI * r;
  const gap = data.length > 1 ? 2 : 0;

  let offset = 0;
  const arcs = data.map((d, i) => {
    const len = (d.value / total) * c;
    const dash = `${Math.max(len - gap, 0)} ${c - Math.max(len - gap, 0)}`;
    const node = (
      <circle
        key={i}
        cx={size / 2}
        cy={size / 2}
        r={r}
        fill="none"
        stroke={catColor(d.color)}
        strokeWidth={thickness}
        strokeDasharray={dash}
        strokeDashoffset={-offset}
        strokeLinecap="round"
      />
    );
    offset += len;
    return node;
  });

  return (
    <div className="relative" style={{ width: size, height: size }}>
      <svg
        width={size}
        height={size}
        viewBox={`0 0 ${size} ${size}`}
        style={{ transform: "rotate(-90deg)" }}
      >
        <circle
          cx={size / 2}
          cy={size / 2}
          r={r}
          fill="none"
          stroke="var(--slate-100)"
          strokeWidth={thickness}
        />
        {arcs}
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center gap-[2px]">
        <span className="text-[12px] font-semibold text-fg-muted">{centerLabel}</span>
        <AmountText value={total} size={22} weight={700} />
      </div>
    </div>
  );
}
