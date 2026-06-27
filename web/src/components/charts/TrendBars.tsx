"use client";

import { MonthlyPoint } from "@/lib/types";
import { moneyLabel } from "@/lib/format";

export function TrendBars({ points, height = 120 }: { points: MonthlyPoint[]; height?: number }) {
  const max = points.reduce((m, p) => Math.max(m, p.total), 0) || 1;

  return (
    <div className="flex items-end justify-between gap-2" style={{ height }}>
      {points.map((p, i) => {
        const last = i === points.length - 1;
        const h = Math.max((p.total / max) * (height - 20), 4);
        return (
          <div key={`${p.month}-${p.year}`} className="flex flex-1 flex-col items-center gap-[7px]">
            <div
              title={`${p.month}: ${moneyLabel(p.total)}`}
              className="w-full max-w-[26px] rounded-[8px] transition-[height] duration-500"
              style={{
                height: h,
                background: last ? "var(--brand-gradient)" : "var(--brand-100)",
              }}
            />
            <span
              className="text-[11px]"
              style={{
                color: last ? "var(--accent)" : "var(--text-faint)",
                fontWeight: last ? 700 : 500,
              }}
            >
              {p.month}
            </span>
          </div>
        );
      })}
    </div>
  );
}
