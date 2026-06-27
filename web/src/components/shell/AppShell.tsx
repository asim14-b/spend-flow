"use client";

import { useEffect, useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import Link from "next/link";
import { useAuth } from "@/context/auth-context";
import { RefreshProvider, useRefresh } from "@/context/refresh-context";
import { AddExpenseModal } from "@/components/expense/AddExpenseModal";
import { Button } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { LogoMark } from "./LogoMark";

const NAV = [
  { href: "/dashboard", label: "Home", icon: "home" },
  { href: "/history", label: "History", icon: "bar_chart" },
  { href: "/settings", label: "Settings", icon: "settings" },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const { status } = useAuth();
  const router = useRouter();

  // Client-side auth guard.
  useEffect(() => {
    if (status === "unauthenticated") router.replace("/login");
  }, [status, router]);

  if (status !== "authenticated") {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <span className="h-7 w-7 animate-spin rounded-full border-[3px] border-brand-200 border-t-brand-500" />
      </div>
    );
  }

  return (
    <RefreshProvider>
      <ShellChrome>{children}</ShellChrome>
    </RefreshProvider>
  );
}

function ShellChrome({ children }: { children: React.ReactNode }) {
  const [addOpen, setAddOpen] = useState(false);
  const { refresh } = useRefresh();

  return (
    <div className="min-h-screen md:flex">
      <Sidebar onAdd={() => setAddOpen(true)} />

      <div className="flex min-h-screen flex-1 flex-col">
        <MobileTopBar />
        <main className="mx-auto w-full max-w-content flex-1 px-4 pb-28 pt-2 md:px-8 md:pb-10 md:pt-6">
          {children}
        </main>
      </div>

      <BottomNav onAdd={() => setAddOpen(true)} />

      <AddExpenseModal open={addOpen} onClose={() => setAddOpen(false)} onSaved={refresh} />
    </div>
  );
}

function Sidebar({ onAdd }: { onAdd: () => void }) {
  const pathname = usePathname();
  const { user, logout } = useAuth();

  return (
    <aside className="sticky top-0 hidden h-screen w-[256px] shrink-0 flex-col border-r border-line-subtle bg-card px-4 py-6 md:flex">
      <Link href="/dashboard" className="mb-8 flex items-center gap-[10px] px-2">
        <LogoMark size={36} />
        <span className="font-display text-[20px] font-bold text-fg-strong">SpendFlow</span>
      </Link>

      <nav className="flex flex-col gap-1">
        {NAV.map((n) => {
          const active = pathname === n.href;
          return (
            <Link
              key={n.href}
              href={n.href}
              className={`flex items-center gap-3 rounded-md px-3 py-[11px] text-[15px] font-semibold transition-colors ${
                active
                  ? "bg-brand-50 text-brand-600"
                  : "text-fg-muted hover:bg-slate-50 hover:text-fg-body"
              }`}
            >
              <Icon name={n.icon} size={22} fill={active} />
              {n.label === "Home" ? "Dashboard" : n.label}
            </Link>
          );
        })}
      </nav>

      <div className="mt-6">
        <Button fullWidth leadingIcon="add" onClick={onAdd}>
          Add expense
        </Button>
      </div>

      <div className="mt-auto flex items-center gap-3 border-t border-line-subtle pt-4">
        <div className="flex h-10 w-10 items-center justify-center rounded-full bg-brand-gradient text-[15px] font-bold text-white">
          {user ? initials(user.fullName) : "?"}
        </div>
        <div className="min-w-0 flex-1">
          <div className="truncate text-[14px] font-semibold text-fg-strong">
            {user?.fullName}
          </div>
          <div className="truncate text-[12px] text-fg-muted">{user?.email}</div>
        </div>
        <button
          onClick={logout}
          aria-label="Log out"
          className="rounded-md p-2 text-fg-faint hover:bg-danger-soft hover:text-danger"
        >
          <Icon name="logout" size={20} />
        </button>
      </div>
    </aside>
  );
}

function MobileTopBar() {
  return (
    <header className="sticky top-0 z-30 flex items-center gap-[10px] border-b border-line-subtle bg-app/80 px-4 py-3 backdrop-blur md:hidden">
      <LogoMark size={28} />
      <span className="font-display text-[18px] font-bold text-fg-strong">SpendFlow</span>
    </header>
  );
}

function BottomNav({ onAdd }: { onAdd: () => void }) {
  const pathname = usePathname();
  const left = NAV.slice(0, 2);
  const right = NAV.slice(2);

  return (
    <nav className="fixed inset-x-0 bottom-0 z-30 flex h-[68px] items-center justify-between border-t border-line-subtle bg-card px-2 md:hidden">
      <div className="flex flex-1 justify-around">
        {left.map((n) => (
          <NavTab key={n.href} {...n} active={pathname === n.href} />
        ))}
      </div>

      <button
        onClick={onAdd}
        aria-label="Add expense"
        className="-mt-7 flex h-[60px] w-[60px] shrink-0 items-center justify-center rounded-full bg-brand-gradient text-white shadow-fab"
      >
        <Icon name="add" size={30} />
      </button>

      <div className="flex flex-1 justify-around">
        {right.map((n) => (
          <NavTab key={n.href} {...n} active={pathname === n.href} />
        ))}
      </div>
    </nav>
  );
}

function NavTab({
  href,
  label,
  icon,
  active,
}: {
  href: string;
  label: string;
  icon: string;
  active: boolean;
}) {
  return (
    <Link
      href={href}
      className="flex flex-col items-center gap-[2px] px-3 py-1"
      style={{ color: active ? "var(--brand-600)" : "var(--text-faint)" }}
    >
      <Icon name={icon} size={24} fill={active} />
      <span className="text-[11px]" style={{ fontWeight: active ? 700 : 500 }}>
        {label}
      </span>
    </Link>
  );
}

function initials(name: string): string {
  const parts = name.trim().split(/\s+/);
  if (!parts[0]) return "?";
  if (parts.length === 1) return parts[0][0].toUpperCase();
  return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
}
