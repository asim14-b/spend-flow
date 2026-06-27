"use client";

import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import { useAsync } from "@/lib/use-async";
import { Category, Expense, MonthlyTrend } from "@/lib/types";
import { useRefresh } from "@/context/refresh-context";
import { Card } from "@/components/ui/Card";
import { Badge } from "@/components/ui/Feedback";
import { Icon } from "@/components/ui/Icon";
import { AmountText } from "@/components/ui/AmountText";
import { CategoryChip } from "@/components/expense/Category";
import { ExpenseRow } from "@/components/expense/ExpenseRow";
import { TrendBars } from "@/components/charts/TrendBars";

export default function HistoryPage() {
  const { key, refresh } = useRefresh();
  const [query, setQuery] = useState("");
  const [debounced, setDebounced] = useState("");
  const [categoryId, setCategoryId] = useState<number | null>(null);

  useEffect(() => {
    const t = setTimeout(() => setDebounced(query), 300);
    return () => clearTimeout(t);
  }, [query]);

  const categories = useAsync<Category[]>(() => api.categories(), []);
  const trend = useAsync<MonthlyTrend>(() => api.monthlyTrend(6), [key]);
  const results = useAsync<Expense[]>(
    () => api.listExpenses({ q: debounced, categoryId: categoryId ?? undefined }),
    [debounced, categoryId, key]
  );

  async function onDelete(id: number) {
    try {
      await api.deleteExpense(id);
      results.reload();
      refresh();
    } catch {
      // surface inline; keep it quiet otherwise
    }
  }

  const items = results.data ?? [];
  const total = items.reduce((s, e) => s + e.amount, 0);

  return (
    <div className="space-y-5">
      <h1 className="pt-1 font-display text-[26px] font-bold text-fg-strong">History</h1>

      <div className="grid gap-5 lg:grid-cols-12">
        {/* Results */}
        <section className="order-2 space-y-4 lg:order-1 lg:col-span-7">
          <div className="flex h-[46px] items-center gap-[10px] rounded-md border-[1.5px] border-line-subtle bg-card px-[14px]">
            <Icon name="search" size={20} color="var(--text-faint)" />
            <input
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search expenses"
              className="min-w-0 flex-1 bg-transparent text-[15px] text-fg-strong outline-none placeholder:text-fg-faint"
            />
          </div>

          <div className="-mx-1 flex gap-2 overflow-x-auto px-1 pb-1 scroll-thin">
            <CategoryChip
              label="All"
              selected={categoryId === null}
              onClick={() => setCategoryId(null)}
            />
            {(categories.data ?? []).map((c) => (
              <CategoryChip
                key={c.id}
                label={c.name}
                icon={c.icon}
                colorToken={c.color}
                selected={categoryId === c.id}
                onClick={() => setCategoryId(c.id)}
              />
            ))}
          </div>

          <Card className="!p-4">
            <div className="flex items-center justify-between px-1 pb-2">
              <span className="text-[13px] text-fg-muted">
                {items.length} expense{items.length === 1 ? "" : "s"}
              </span>
              {items.length > 0 && (
                <AmountText value={total} size={14} weight={700} tone="muted" />
              )}
            </div>

            {results.loading && !results.data ? (
              <div className="flex justify-center py-12">
                <span className="h-6 w-6 animate-spin rounded-full border-[3px] border-brand-200 border-t-brand-500" />
              </div>
            ) : items.length === 0 ? (
              <div className="flex flex-col items-center gap-3 py-12 text-center">
                <Icon name="receipt_long" size={40} color="var(--text-faint)" />
                <p className="text-fg-muted">No expenses match your filters.</p>
              </div>
            ) : (
              items.map((e, i) => (
                <div key={e.id} className={i ? "border-t border-slate-100" : ""}>
                  <ExpenseRow expense={e} onDelete={onDelete} />
                </div>
              ))
            )}
          </Card>
        </section>

        {/* Trend */}
        <aside className="order-1 lg:order-2 lg:col-span-5">
          <Card className="lg:sticky lg:top-6">
            <div className="flex items-center justify-between">
              <h2 className="font-display text-[17px] font-semibold text-fg-strong">
                Monthly trend
              </h2>
              {trend.data?.changePct != null && (
                <Badge tone={trend.data.changePct > 0 ? "danger" : "success"}>
                  {trend.data.changePct > 0 ? "↑" : "↓"} {Math.abs(trend.data.changePct)}%
                </Badge>
              )}
            </div>
            <div className="mt-[18px]">
              {trend.data && trend.data.points.length > 0 ? (
                <TrendBars points={trend.data.points} height={140} />
              ) : (
                <p className="py-8 text-center text-[13px] text-fg-muted">
                  Trend appears once you have a few months of history.
                </p>
              )}
            </div>
          </Card>
        </aside>
      </div>
    </div>
  );
}
