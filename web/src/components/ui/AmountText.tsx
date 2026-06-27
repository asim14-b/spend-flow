import { CSSProperties } from "react";
import { moneyNumber } from "@/lib/format";

type Tone = "normal" | "muted" | "onBrand" | "success" | "danger";

const toneColor: Record<Tone, string> = {
  normal: "var(--text-strong)",
  muted: "var(--text-muted)",
  onBrand: "#ffffff",
  success: "var(--success)",
  danger: "var(--danger)",
};

export function AmountText({
  value,
  size = 20,
  weight = 700,
  tone = "normal",
  currency = "Rs",
  showSign = false,
  className,
}: {
  value: number;
  size?: number;
  weight?: number;
  tone?: Tone;
  currency?: string;
  showSign?: boolean;
  className?: string;
}) {
  const sign = showSign ? (value < 0 ? "−" : "+") : value < 0 ? "−" : "";
  const color = toneColor[tone];
  const style: CSSProperties = {
    fontFamily: "var(--font-amount)",
    fontVariantNumeric: "tabular-nums",
    letterSpacing: "-0.02em",
    fontSize: size,
    fontWeight: weight,
    color,
    whiteSpace: "nowrap",
  };
  return (
    <span className={className} style={style}>
      {sign}
      <span
        style={{
          fontSize: "0.66em",
          fontWeight: 600,
          opacity: 0.7,
          marginRight: 3,
        }}
      >
        {currency}
      </span>
      {moneyNumber(value)}
    </span>
  );
}
