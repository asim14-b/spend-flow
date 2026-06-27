// PKR money formatting. The `Rs` prefix is rendered smaller/dimmed by the
// AmountText component; here we produce the grouped number string.

const whole = new Intl.NumberFormat("en-US", { maximumFractionDigits: 0 });
const withDecimals = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export function moneyNumber(value: number): string {
  const v = Math.abs(value);
  return v % 1 === 0 ? whole.format(v) : withDecimals.format(v);
}

export function moneyLabel(value: number, currency = "Rs"): string {
  return `${currency} ${moneyNumber(value)}`;
}

/** 2dp string for sending to the API (avoids float drift). */
export function moneyToApi(value: number): string {
  return value.toFixed(2);
}

// ---- dates ------------------------------------------------------------------

const time = new Intl.DateTimeFormat("en-US", { hour: "numeric", minute: "2-digit" });
const dayMonth = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short" });
const fullFmt = new Intl.DateTimeFormat("en-GB", {
  day: "numeric",
  month: "short",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
});

export function relativeDate(iso: string): string {
  const d = new Date(iso);
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const that = new Date(d.getFullYear(), d.getMonth(), d.getDate());
  const diff = Math.round((today.getTime() - that.getTime()) / 86_400_000);

  if (diff <= 0) return time.format(d);
  if (diff === 1) return "Yesterday";
  if (diff < 7) return new Intl.DateTimeFormat("en-US", { weekday: "short" }).format(d);
  return dayMonth.format(d);
}

export function fullDate(iso: string): string {
  return fullFmt.format(new Date(iso));
}

// ---- category ---------------------------------------------------------------

/** Resolve a category color token ("--cat-food") to a usable CSS value. */
export function catColor(token: string): string {
  return `var(${token})`;
}
