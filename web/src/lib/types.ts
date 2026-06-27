// Domain models for the SpendFlow web client. The API returns money as
// 2-decimal strings; we parse to numbers at this boundary so components stay simple.

export type BudgetState = "healthy" | "caution" | "over" | "no_budget";

export interface AppUser {
  id: number;
  fullName: string;
  email: string;
  mobile: string | null;
  monthlyThreshold: number | null;
  currency: string;
  createdAt: string;
}

export interface Category {
  id: number;
  name: string;
  icon: string; // material symbols ligature, e.g. "restaurant"
  color: string; // token name, e.g. "--cat-food"
  isDefault: boolean;
}

export interface Expense {
  id: number;
  name: string;
  amount: number;
  spentAt: string;
  note: string | null;
  category: Category;
}

export interface BudgetStatus {
  threshold: number | null;
  spent: number;
  remaining: number | null;
  percentUsed: number;
  state: BudgetState;
}

export interface CategorySlice {
  categoryId: number;
  label: string;
  icon: string;
  color: string;
  value: number;
}

export interface Dashboard {
  monthLabel: string;
  total: number;
  budget: BudgetStatus;
  byCategory: CategorySlice[];
  recent: Expense[];
}

export interface MonthlyPoint {
  month: string;
  year: number;
  total: number;
}

export interface MonthlyTrend {
  points: MonthlyPoint[];
  changePct: number | null;
}

// ---- mappers ----------------------------------------------------------------

const num = (v: unknown): number => {
  if (v === null || v === undefined) return 0;
  if (typeof v === "number") return v;
  const n = Number(v);
  return Number.isNaN(n) ? 0 : n;
};

export function toUser(j: Record<string, unknown>): AppUser {
  return {
    id: j.id as number,
    fullName: j.full_name as string,
    email: j.email as string,
    mobile: (j.mobile as string) ?? null,
    monthlyThreshold: j.monthly_threshold == null ? null : num(j.monthly_threshold),
    currency: (j.currency as string) ?? "PKR",
    createdAt: j.created_at as string,
  };
}

export function toCategory(j: Record<string, unknown>): Category {
  return {
    id: j.id as number,
    name: j.name as string,
    icon: (j.icon as string) ?? "category",
    color: (j.color as string) ?? "--cat-misc",
    isDefault: (j.is_default as boolean) ?? false,
  };
}

export function toExpense(j: Record<string, unknown>): Expense {
  return {
    id: j.id as number,
    name: j.name as string,
    amount: num(j.amount),
    spentAt: j.spent_at as string,
    note: (j.note as string) ?? null,
    category: toCategory(j.category as Record<string, unknown>),
  };
}

export function toBudget(j: Record<string, unknown>): BudgetStatus {
  return {
    threshold: j.threshold == null ? null : num(j.threshold),
    spent: num(j.spent),
    remaining: j.remaining == null ? null : num(j.remaining),
    percentUsed: (j.percent_used as number) ?? 0,
    state: (j.state as BudgetState) ?? "no_budget",
  };
}

export function toDashboard(j: Record<string, unknown>): Dashboard {
  return {
    monthLabel: j.month_label as string,
    total: num(j.total),
    budget: toBudget(j.budget as Record<string, unknown>),
    byCategory: (j.by_category as Record<string, unknown>[]).map((s) => ({
      categoryId: s.category_id as number,
      label: s.label as string,
      icon: (s.icon as string) ?? "category",
      color: (s.color as string) ?? "--cat-misc",
      value: num(s.value),
    })),
    recent: (j.recent as Record<string, unknown>[]).map(toExpense),
  };
}

export function toTrend(j: Record<string, unknown>): MonthlyTrend {
  return {
    points: (j.points as Record<string, unknown>[]).map((p) => ({
      month: p.month as string,
      year: p.year as number,
      total: num(p.total),
    })),
    changePct: (j.change_pct as number) ?? null,
  };
}
