"use client";

import { useEffect, useMemo, useState } from "react";
import { api, ApiError } from "@/lib/api";
import { Category } from "@/lib/types";
import { Button } from "../ui/Button";
import { Icon } from "../ui/Icon";
import { Input } from "../ui/Input";
import { CategoryChip } from "./Category";

function toLocalInput(d: Date): string {
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(
    d.getHours()
  )}:${pad(d.getMinutes())}`;
}

export function AddExpenseModal({
  open,
  onClose,
  onSaved,
}: {
  open: boolean;
  onClose: () => void;
  onSaved: () => void;
}) {
  const [categories, setCategories] = useState<Category[]>([]);
  const [amount, setAmount] = useState("");
  const [name, setName] = useState("");
  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [when, setWhen] = useState(() => toLocalInput(new Date()));
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!open) return;
    // Reset and load categories each time the modal opens.
    setAmount("");
    setName("");
    setCategoryId(null);
    setWhen(toLocalInput(new Date()));
    setError(null);
    api
      .categories()
      .then((c) => setCategories(c))
      .catch(() => setError("Could not load categories."));
  }, [open]);

  // Close on Escape.
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open, onClose]);

  const amountNum = useMemo(() => Number(amount.replace(/,/g, "")) || 0, [amount]);
  const ready = amountNum > 0 && name.trim().length > 0 && categoryId != null;

  async function save() {
    if (!ready || saving) return;
    setSaving(true);
    setError(null);
    try {
      await api.createExpense({
        name: name.trim(),
        amount: amountNum,
        categoryId: categoryId!,
        spentAt: new Date(when).toISOString(),
      });
      onSaved();
      onClose();
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Could not save. Please try again.");
      setSaving(false);
    }
  }

  if (!open) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center sm:items-center">
      {/* Scrim */}
      <div
        className="absolute inset-0 bg-[rgba(15,23,42,0.45)] backdrop-blur-[2px]"
        onClick={onClose}
        aria-hidden
      />
      {/* Panel */}
      <div
        role="dialog"
        aria-modal="true"
        aria-label="Add expense"
        className="relative z-10 max-h-[92vh] w-full overflow-y-auto bg-app p-5 shadow-lg scroll-thin
                   rounded-t-2xl sm:m-4 sm:max-w-[460px] sm:rounded-2xl"
      >
        <div className="mb-4 flex items-center justify-between">
          <h2 className="font-display text-[20px] font-bold text-fg-strong">Add expense</h2>
          <button
            onClick={onClose}
            aria-label="Close"
            className="flex h-9 w-9 items-center justify-center rounded-full bg-slate-100 text-fg-muted hover:bg-slate-200"
          >
            <Icon name="close" size={20} />
          </button>
        </div>

        {/* Amount */}
        <div className="mb-4 flex items-center justify-center rounded-lg border border-slate-100 bg-card py-5">
          <span className="tabular mr-1 text-2xl font-semibold text-fg-faint">Rs</span>
          <input
            value={amount}
            onChange={(e) => setAmount(e.target.value.replace(/[^0-9.]/g, ""))}
            inputMode="decimal"
            placeholder="0"
            aria-label="Amount"
            className="tabular w-[60%] border-none bg-transparent text-center text-[40px] font-bold text-fg-strong outline-none placeholder:text-fg-faint"
          />
        </div>

        <div className="space-y-4">
          <Input
            label="What was it for?"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g. Lunch at Kolachi"
          />

          <div>
            <span className="mb-[10px] block text-[14px] font-semibold text-fg-strong">
              Category
            </span>
            <div className="flex flex-wrap gap-2">
              {categories.map((c) => (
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
          </div>

          <div>
            <span className="mb-[7px] block text-[14px] font-semibold text-fg-strong">When</span>
            <input
              type="datetime-local"
              value={when}
              max={toLocalInput(new Date())}
              onChange={(e) => setWhen(e.target.value)}
              className="h-[52px] w-full rounded-md border-[1.5px] border-line-subtle bg-card px-4 text-[15px] text-fg-strong outline-none focus:border-accent"
            />
          </div>

          {error && <p className="text-center text-[13px] text-danger">{error}</p>}

          <Button
            size="lg"
            fullWidth
            loading={saving}
            leadingIcon="check"
            disabled={!ready}
            onClick={save}
          >
            Save expense
          </Button>
        </div>
      </div>
    </div>
  );
}
