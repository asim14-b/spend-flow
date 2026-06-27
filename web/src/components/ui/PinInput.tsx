"use client";

import { useRef } from "react";

export function PinInput({
  value,
  onChange,
  length = 6,
  error = false,
}: {
  value: string;
  onChange: (v: string) => void;
  length?: number;
  error?: boolean;
}) {
  const ref = useRef<HTMLInputElement>(null);
  const active = value.length;

  return (
    <div
      className="relative flex justify-center gap-[10px]"
      onClick={() => ref.current?.focus()}
    >
      {Array.from({ length }).map((_, i) => {
        const filled = i < value.length;
        const isActive = i === active;
        const borderColor = error
          ? "var(--danger)"
          : isActive
            ? "var(--accent)"
            : filled
              ? "var(--brand-200)"
              : "var(--border-subtle)";
        return (
          <div
            key={i}
            className="tabular flex h-14 w-[46px] items-center justify-center rounded-md text-2xl font-bold text-fg-strong"
            style={{
              background: filled ? "var(--brand-50)" : "var(--surface-card)",
              border: `2px solid ${borderColor}`,
              boxShadow: isActive ? "0 0 0 4px var(--focus-ring)" : "none",
              transition: "all .15s ease",
            }}
          >
            {filled ? value[i] : ""}
          </div>
        );
      })}
      <input
        ref={ref}
        value={value}
        onChange={(e) => onChange(e.target.value.replace(/\D/g, "").slice(0, length))}
        inputMode="numeric"
        autoComplete="one-time-code"
        maxLength={length}
        aria-label="PIN"
        className="absolute h-px w-px opacity-0"
      />
    </div>
  );
}
