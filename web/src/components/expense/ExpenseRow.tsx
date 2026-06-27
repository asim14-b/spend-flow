"use client";

import { Expense } from "@/lib/types";
import { relativeDate } from "@/lib/format";
import { AmountText } from "../ui/AmountText";
import { Icon } from "../ui/Icon";
import { CategoryAvatar } from "./Category";

export function ExpenseRow({
  expense,
  onDelete,
}: {
  expense: Expense;
  onDelete?: (id: number) => void;
}) {
  return (
    <div className="group flex items-center gap-[14px] px-1 py-3">
      <CategoryAvatar icon={expense.category.icon} colorToken={expense.category.color} />
      <div className="min-w-0 flex-1">
        <div className="truncate text-[15px] font-semibold text-fg-strong">
          {expense.name}
        </div>
        <div className="mt-[2px] text-[13px] text-fg-muted">
          {expense.category.name} · {relativeDate(expense.spentAt)}
        </div>
      </div>
      <AmountText value={-Math.abs(expense.amount)} size={16} weight={600} />
      {onDelete && (
        <button
          onClick={() => onDelete(expense.id)}
          aria-label={`Delete ${expense.name}`}
          className="ml-1 rounded-full p-1 text-fg-faint opacity-0 transition-opacity hover:bg-danger-soft hover:text-danger focus-visible:opacity-100 group-hover:opacity-100"
        >
          <Icon name="delete" size={20} />
        </button>
      )}
    </div>
  );
}
