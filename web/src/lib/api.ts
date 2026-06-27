import { tokenStore } from "./token-store";
import { moneyToApi } from "./format";
import {
  AppUser,
  Category,
  Dashboard,
  Expense,
  MonthlyTrend,
  toCategory,
  toDashboard,
  toExpense,
  toTrend,
  toUser,
} from "./types";

const BASE_URL =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:8000/api/v1";

const NO_AUTH = new Set([
  "/auth/login",
  "/auth/signup",
  "/auth/refresh",
  "/auth/forgot-pin",
]);

export class ApiError extends Error {
  status?: number;
  constructor(message: string, status?: number) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

/** Invoked when the session is unrecoverable (refresh failed). */
let onSessionExpired: (() => void) | null = null;
export function setOnSessionExpired(cb: (() => void) | null) {
  onSessionExpired = cb;
}

function messageFromBody(body: unknown, status: number): string {
  if (body && typeof body === "object" && "detail" in body) {
    const detail = (body as { detail: unknown }).detail;
    if (typeof detail === "string") return detail;
    if (Array.isArray(detail) && detail.length && detail[0]?.msg) {
      return String(detail[0].msg);
    }
  }
  if (status >= 500) return "Something went wrong on our end. Please try again.";
  return "Something went wrong. Please try again.";
}

interface RequestOpts {
  method?: string;
  body?: unknown;
  query?: Record<string, string | number | undefined>;
  auth?: boolean;
  _retried?: boolean;
}

async function tryRefresh(): Promise<boolean> {
  const refresh = tokenStore.refresh;
  if (!refresh) return false;
  try {
    const res = await fetch(`${BASE_URL}/auth/refresh`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ refresh_token: refresh }),
    });
    if (!res.ok) return false;
    const data = await res.json();
    if (!data.access_token) return false;
    tokenStore.setAccess(data.access_token);
    return true;
  } catch {
    return false;
  }
}

async function request<T>(path: string, opts: RequestOpts = {}): Promise<T> {
  const { method = "GET", body, query, auth = true, _retried = false } = opts;

  let url = `${BASE_URL}${path}`;
  if (query) {
    const qs = new URLSearchParams();
    for (const [k, v] of Object.entries(query)) {
      if (v !== undefined && v !== "") qs.set(k, String(v));
    }
    const s = qs.toString();
    if (s) url += `?${s}`;
  }

  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (auth && !NO_AUTH.has(path) && tokenStore.access) {
    headers["Authorization"] = `Bearer ${tokenStore.access}`;
  }

  let res: Response;
  try {
    res = await fetch(url, {
      method,
      headers,
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError("Can't reach SpendFlow. Check your connection and try again.");
  }

  if (res.status === 401 && !NO_AUTH.has(path) && !_retried) {
    const ok = await tryRefresh();
    if (ok) return request<T>(path, { ...opts, _retried: true });
    onSessionExpired?.();
    throw new ApiError("Your session has expired. Please log in again.", 401);
  }

  if (res.status === 204) return undefined as T;

  let data: unknown = null;
  const text = await res.text();
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = null;
    }
  }

  if (!res.ok) throw new ApiError(messageFromBody(data, res.status), res.status);
  return data as T;
}

// ---- typed endpoints --------------------------------------------------------

export const api = {
  // auth
  async signup(input: { fullName: string; email: string; mobile?: string }) {
    const r = await request<{ message: string }>("/auth/signup", {
      method: "POST",
      auth: false,
      body: {
        full_name: input.fullName,
        email: input.email,
        ...(input.mobile ? { mobile: input.mobile } : {}),
      },
    });
    return r.message;
  },

  async login(email: string, pin: string) {
    const r = await request<{ access_token: string; refresh_token: string }>(
      "/auth/login",
      { method: "POST", auth: false, body: { email, pin } }
    );
    tokenStore.save(r.access_token, r.refresh_token);
  },

  async forgotPin(email: string) {
    const r = await request<{ message: string }>("/auth/forgot-pin", {
      method: "POST",
      auth: false,
      body: { email },
    });
    return r.message;
  },

  async changePin(currentPin: string, newPin: string) {
    const r = await request<{ message: string }>("/auth/change-pin", {
      method: "POST",
      body: { current_pin: currentPin, new_pin: newPin },
    });
    return r.message;
  },

  async me(): Promise<AppUser> {
    return toUser(await request("/me"));
  },

  async updateMe(input: {
    fullName?: string;
    mobile?: string;
    monthlyThreshold?: number;
    currency?: string;
  }): Promise<AppUser> {
    const body: Record<string, unknown> = {};
    if (input.fullName !== undefined) body.full_name = input.fullName;
    if (input.mobile !== undefined) body.mobile = input.mobile;
    if (input.monthlyThreshold !== undefined)
      body.monthly_threshold = moneyToApi(input.monthlyThreshold);
    if (input.currency !== undefined) body.currency = input.currency;
    return toUser(await request("/me", { method: "PATCH", body }));
  },

  // categories
  async categories(): Promise<Category[]> {
    const list = await request<Record<string, unknown>[]>("/categories");
    return list.map(toCategory);
  },

  // expenses
  async createExpense(input: {
    name: string;
    amount: number;
    categoryId: number;
    spentAt?: string;
    note?: string;
  }): Promise<Expense> {
    return toExpense(
      await request("/expenses", {
        method: "POST",
        body: {
          name: input.name,
          amount: moneyToApi(input.amount),
          category_id: input.categoryId,
          ...(input.spentAt ? { spent_at: input.spentAt } : {}),
          ...(input.note ? { note: input.note } : {}),
        },
      })
    );
  },

  async listExpenses(input: {
    q?: string;
    categoryId?: number;
    limit?: number;
    offset?: number;
  } = {}): Promise<Expense[]> {
    const list = await request<Record<string, unknown>[]>("/expenses", {
      query: {
        q: input.q,
        category_id: input.categoryId,
        limit: input.limit ?? 100,
        offset: input.offset ?? 0,
      },
    });
    return list.map(toExpense);
  },

  async deleteExpense(id: number): Promise<void> {
    await request(`/expenses/${id}`, { method: "DELETE" });
  },

  // dashboard / history
  async dashboard(): Promise<Dashboard> {
    return toDashboard(await request("/dashboard"));
  },

  async monthlyTrend(months = 6): Promise<MonthlyTrend> {
    return toTrend(await request("/history/monthly", { query: { months } }));
  },
};
