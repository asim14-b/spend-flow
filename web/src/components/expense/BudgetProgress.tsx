"use client";

import { BudgetStatus } from "@/lib/types";
import { AmountText } from "../ui/AmountText";

export function BudgetProgress({
  budget,
  showLabels = true,
}: {
  budget: BudgetStatus;
  showLabels?: boolean;
}) {
  const pct = budget.percentUsed;
  const clamped = Math.min(Math.max(pct, 0), 100);

  const fill =
    budget.state === "over"
      ? "linear-gradient(90deg,#dc2626,#b91c1c)"
      : budget.state === "caution"
        ? "linear-gradient(90deg,#f59e0b,#f97316)"
        : "var(--brand-gradient)";

  const labelColor =
    budget.state === "over"
      ? "var(--danger)"
      : budget.state === "caution"
        ? "var(--warning)"
        : "var(--text-muted)";

  return (
    <div className="font-body">
      {showLabels && (
        <div className="mb-2 flex items-baseline justify-between">
          <span className="text-[13px] font-semibold" style={{ color: labelColor }}>
            {budget.state === "over" ? "Over budget" : `${pct}% of budget used`}
          </span>
          {budget.threshold != null && (
            <span className="text-[13px] text-fg-muted">
              <AmountText
                value={budget.spent}
                size={13}
                weight={700}
                tone={budget.state === "over" ? "danger" : "normal"}
              />
              {" / "}
              <AmountText value={budget.threshold} size={13} weight={600} tone="muted" />
            </span>
          )}
        </div>
      )}
      <div className="h-3 overflow-hidden rounded-pill bg-slate-200">
        <div
          className="h-full rounded-pill transition-[width] duration-500"
          style={{ width: `${clamped}%`, background: fill }}
        />
      </div>
    </div>
  );
}
