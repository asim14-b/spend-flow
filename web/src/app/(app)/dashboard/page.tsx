"use client";

import { api } from "@/lib/api";
import { useAsync } from "@/lib/use-async";
import { catColor, moneyLabel } from "@/lib/format";
import { Dashboard } from "@/lib/types";
import { useAuth } from "@/context/auth-context";
import { useRefresh } from "@/context/refresh-context";
import { Card } from "@/components/ui/Card";
import { AmountText } from "@/components/ui/AmountText";
import { AlertBanner } from "@/components/ui/Feedback";
import { Icon } from "@/components/ui/Icon";
import { DonutChart } from "@/components/charts/DonutChart";
import { ExpenseRow } from "@/components/expense/ExpenseRow";

export default function DashboardPage() {
  const { user } = useAuth();
  const { key } = useRefresh();
  const { data, error, loading, reload } = useAsync<Dashboard>(() => api.dashboard(), [key]);

  const firstName = user?.fullName.split(" ")[0] ?? "there";
  const hour = new Date().getHours();
  const greeting = hour < 12 ? "Good morning" : hour < 17 ? "Good afternoon" : "Good evening";

  if (loading && !data) return <CenterSpinner />;
  if (error && !data)
    return <ErrorState message={error} onRetry={reload} />;
  if (!data) return null;

  const b = data.budget;

  return (
    <div className="space-y-5">
      <header className="pt-1">
        <p className="text-[13px] text-fg-muted">{greeting},</p>
        <h1 className="font-display text-[24px] font-bold text-fg-strong">{firstName}</h1>
      </header>

      {b.state === "caution" && (
        <AlertBanner
          tone="caution"
          title="Almost at your limit"
          message={`You've used ${b.percentUsed}% of your ${data.monthLabel} budget.${
            b.remaining != null ? ` ${moneyLabel(b.remaining)} to go.` : ""
          }`}
        />
      )}
      {b.state === "over" && (
        <AlertBanner
          tone="danger"
          title="Over budget"
          message={
            b.remaining != null
              ? `You're ${moneyLabel(Math.abs(b.remaining))} over your ${data.monthLabel} limit.`
              : `You're over your ${data.monthLabel} limit.`
          }
        />
      )}

      <div className="grid gap-5 lg:grid-cols-12">
        <div className="space-y-5 lg:col-span-7">
          <HeroCard dash={data} />
          <CategoryCard dash={data} />
        </div>
        <div className="lg:col-span-5">
          <RecentCard dash={data} />
        </div>
      </div>
    </div>
  );
}

function HeroCard({ dash }: { dash: Dashboard }) {
  const b = dash.budget;
  const pct = Math.min(Math.max(b.percentUsed, 0), 100);
  return (
    <Card tone="brand" className="!p-6">
      <div className="text-[13px] font-semibold text-white/85">
        Spent this month · {dash.monthLabel}
      </div>
      <div className="mt-2">
        <AmountText value={dash.total} size={44} tone="onBrand" />
      </div>

      {b.threshold != null ? (
        <div className="mt-[18px]">
          <div className="h-[10px] overflow-hidden rounded-pill bg-white/[0.18]">
            <div
              className="h-full rounded-pill bg-white transition-[width] duration-500"
              style={{ width: `${pct}%` }}
            />
          </div>
          <div className="mt-[10px] flex justify-between text-[12.5px] text-white/90">
            <span>
              {b.percentUsed}% of {moneyLabel(b.threshold)}
            </span>
            <span>
              {b.remaining != null && b.remaining >= 0
                ? `${moneyLabel(b.remaining)} left`
                : `${moneyLabel(Math.abs(b.remaining ?? 0))} over`}
            </span>
          </div>
        </div>
      ) : (
        <p className="mt-[18px] text-[12.5px] text-white/85">
          Set a monthly budget in Settings to track your limit.
        </p>
      )}
    </Card>
  );
}

function CategoryCard({ dash }: { dash: Dashboard }) {
  if (dash.byCategory.length === 0) {
    return (
      <Card>
        <EmptyHint icon="donut_large" text="No spending yet this month. Add your first expense to see the breakdown." />
      </Card>
    );
  }
  return (
    <Card>
      <h2 className="font-display text-[17px] font-semibold text-fg-strong">By category</h2>
      <div className="mt-[14px] flex flex-col items-center gap-5 sm:flex-row sm:items-center">
        <DonutChart data={dash.byCategory} size={168} thickness={26} />
        <div className="w-full flex-1 space-y-[10px]">
          {dash.byCategory.slice(0, 6).map((s) => (
            <div key={s.categoryId} className="flex items-center gap-2">
              <span
                className="h-[10px] w-[10px] shrink-0 rounded-[3px]"
                style={{ background: catColor(s.color) }}
              />
              <span className="flex-1 truncate text-[13px] text-fg-body">{s.label}</span>
              <AmountText value={s.value} size={13} weight={600} tone="muted" />
            </div>
          ))}
        </div>
      </div>
    </Card>
  );
}

function RecentCard({ dash }: { dash: Dashboard }) {
  return (
    <Card className="!p-4 lg:sticky lg:top-6">
      <div className="flex items-center justify-between px-1 pb-1">
        <h2 className="font-display text-[17px] font-semibold text-fg-strong">Recent</h2>
      </div>
      {dash.recent.length === 0 ? (
        <div className="px-1 py-3">
          <EmptyHint icon="receipt_long" text="No expenses logged yet today." />
        </div>
      ) : (
        dash.recent.map((e, i) => (
          <div key={e.id} className={i ? "border-t border-slate-100" : ""}>
            <ExpenseRow expense={e} />
          </div>
        ))
      )}
    </Card>
  );
}

function EmptyHint({ icon, text }: { icon: string; text: string }) {
  return (
    <div className="flex items-center gap-3">
      <Icon name={icon} size={22} color="var(--text-faint)" />
      <p className="text-[14px] leading-[1.4] text-fg-muted">{text}</p>
    </div>
  );
}

function CenterSpinner() {
  return (
    <div className="flex h-[50vh] items-center justify-center">
      <span className="h-7 w-7 animate-spin rounded-full border-[3px] border-brand-200 border-t-brand-500" />
    </div>
  );
}

function ErrorState({ message, onRetry }: { message: string; onRetry: () => void }) {
  return (
    <div className="flex h-[50vh] flex-col items-center justify-center gap-3 text-center">
      <Icon name="cloud_off" size={40} color="var(--text-faint)" />
      <p className="max-w-[320px] text-fg-muted">{message}</p>
      <button onClick={onRetry} className="font-semibold text-accent">
        Try again
      </button>
    </div>
  );
}
