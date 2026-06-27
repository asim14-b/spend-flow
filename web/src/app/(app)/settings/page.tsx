"use client";

import { useState } from "react";
import { api, ApiError } from "@/lib/api";
import { useAuth } from "@/context/auth-context";
import { useRefresh } from "@/context/refresh-context";
import { moneyNumber } from "@/lib/format";
import { Card } from "@/components/ui/Card";
import { Button } from "@/components/ui/Button";
import { Input } from "@/components/ui/Input";
import { Icon } from "@/components/ui/Icon";
import { PinInput } from "@/components/ui/PinInput";
import { AlertBanner } from "@/components/ui/Feedback";

export default function SettingsPage() {
  const { user, setUser, logout } = useAuth();
  const { refresh } = useRefresh();

  if (!user) return null;

  return (
    <div className="space-y-5">
      <h1 className="pt-1 font-display text-[26px] font-bold text-fg-strong">Settings</h1>

      <div className="grid gap-5 lg:grid-cols-2">
        <ProfileCard
          name={user.fullName}
          email={user.email}
          mobile={user.mobile}
          createdAt={user.createdAt}
        />
        <BudgetCard
          current={user.monthlyThreshold}
          currency={user.currency}
          onSaved={(u) => {
            setUser(u);
            refresh();
          }}
        />
        <ChangePinCard />
        <Card className="flex items-center justify-between">
          <div>
            <div className="text-[15px] font-semibold text-fg-strong">Log out</div>
            <div className="text-[13px] text-fg-muted">End your session on this device.</div>
          </div>
          <Button variant="secondary" leadingIcon="logout" onClick={logout}>
            Log out
          </Button>
        </Card>
      </div>
    </div>
  );
}

function ProfileCard({
  name,
  email,
  mobile,
  createdAt,
}: {
  name: string;
  email: string;
  mobile: string | null;
  createdAt: string;
}) {
  const since = new Date(createdAt).toLocaleDateString("en-GB", {
    month: "long",
    year: "numeric",
  });
  return (
    <Card>
      <div className="flex items-center gap-4">
        <div className="flex h-14 w-14 items-center justify-center rounded-full bg-brand-gradient text-[20px] font-bold text-white">
          {initials(name)}
        </div>
        <div className="min-w-0">
          <div className="truncate font-display text-[18px] font-bold text-fg-strong">
            {name}
          </div>
          <div className="truncate text-[13px] text-fg-muted">{email}</div>
        </div>
      </div>
      <div className="mt-5 space-y-3 border-t border-slate-100 pt-4 text-[14px]">
        <Row icon="phone_iphone" label="Mobile" value={mobile || "Not added"} />
        <Row icon="calendar_today" label="Member since" value={since} />
      </div>
    </Card>
  );
}

function Row({ icon, label, value }: { icon: string; label: string; value: string }) {
  return (
    <div className="flex items-center gap-3">
      <Icon name={icon} size={20} color="var(--text-faint)" />
      <span className="text-fg-muted">{label}</span>
      <span className="ml-auto font-semibold text-fg-body">{value}</span>
    </div>
  );
}

function BudgetCard({
  current,
  currency,
  onSaved,
}: {
  current: number | null;
  currency: string;
  onSaved: (u: import("@/lib/types").AppUser) => void;
}) {
  const [value, setValue] = useState(current != null ? moneyNumber(current) : "");
  const [saving, setSaving] = useState(false);
  const [done, setDone] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const parsed = Number(value.replace(/,/g, "")) || 0;
  const dirty = parsed !== (current ?? 0) && parsed > 0;

  async function save() {
    if (!dirty || saving) return;
    setSaving(true);
    setError(null);
    setDone(false);
    try {
      const u = await api.updateMe({ monthlyThreshold: parsed });
      onSaved(u);
      setDone(true);
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Could not save. Please try again.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card>
      <h2 className="font-display text-[17px] font-semibold text-fg-strong">Monthly budget</h2>
      <p className="mt-1 text-[13px] leading-[1.4] text-fg-muted">
        We&apos;ll warn you as you approach this limit each month.
      </p>
      <div className="mt-4 flex items-center gap-2">
        <div className="flex h-[52px] flex-1 items-center gap-2 rounded-md border-[1.5px] border-line-subtle bg-card px-4 focus-within:border-accent">
          <span className="tabular text-[16px] font-semibold text-fg-faint">{currency}</span>
          <input
            value={value}
            onChange={(e) => {
              setValue(e.target.value.replace(/[^0-9.]/g, ""));
              setDone(false);
            }}
            inputMode="decimal"
            placeholder="40,000"
            aria-label="Monthly budget"
            className="tabular min-w-0 flex-1 bg-transparent text-[18px] font-semibold text-fg-strong outline-none placeholder:text-fg-faint"
          />
        </div>
        <Button onClick={save} loading={saving} disabled={!dirty}>
          Save
        </Button>
      </div>
      {done && (
        <p className="mt-3 flex items-center gap-1 text-[13px] font-semibold text-success">
          <Icon name="check_circle" size={16} color="var(--success)" /> Budget updated
        </p>
      )}
      {error && <p className="mt-3 text-[13px] text-danger">{error}</p>}
    </Card>
  );
}

function ChangePinCard() {
  const [current, setCurrent] = useState("");
  const [next, setNext] = useState("");
  const [saving, setSaving] = useState(false);
  const [banner, setBanner] = useState<{ tone: "success" | "danger"; msg: string } | null>(null);

  const ready = current.length === 6 && next.length === 6;

  async function save() {
    if (!ready || saving) return;
    setSaving(true);
    setBanner(null);
    try {
      await api.changePin(current, next);
      setBanner({ tone: "success", msg: "Your PIN has been updated." });
      setCurrent("");
      setNext("");
    } catch (e) {
      setBanner({
        tone: "danger",
        msg: e instanceof ApiError ? e.message : "Could not change PIN.",
      });
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card>
      <h2 className="font-display text-[17px] font-semibold text-fg-strong">Change PIN</h2>
      <p className="mt-1 text-[13px] leading-[1.4] text-fg-muted">
        Enter your current PIN, then choose a new 6-digit PIN.
      </p>

      <div className="mt-4 space-y-4">
        <Input
          label="Current PIN"
          type="password"
          inputMode="numeric"
          maxLength={6}
          leadingIcon="lock"
          placeholder="••••••"
          value={current}
          onChange={(e) => setCurrent(e.target.value.replace(/\D/g, "").slice(0, 6))}
        />
        <div>
          <span className="mb-2 block text-[14px] font-semibold text-fg-strong">New PIN</span>
          <PinInput value={next} onChange={setNext} />
        </div>

        {banner && <AlertBanner tone={banner.tone} message={banner.msg} />}

        <Button fullWidth loading={saving} disabled={!ready} onClick={save}>
          Update PIN
        </Button>
      </div>
    </Card>
  );
}

function initials(name: string): string {
  const parts = name.trim().split(/\s+/);
  if (!parts[0]) return "?";
  if (parts.length === 1) return parts[0][0].toUpperCase();
  return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
}
