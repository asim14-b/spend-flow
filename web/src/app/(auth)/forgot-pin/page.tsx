"use client";

import { useState } from "react";
import Link from "next/link";
import { api, ApiError } from "@/lib/api";
import { Button } from "@/components/ui/Button";
import { Input } from "@/components/ui/Input";
import { Icon } from "@/components/ui/Icon";

export default function ForgotPinPage() {
  const [email, setEmail] = useState("");
  const [loading, setLoading] = useState(false);
  const [sent, setSent] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function submit() {
    if (!email.includes("@") || loading) return;
    setLoading(true);
    setError(null);
    try {
      const msg = await api.forgotPin(email.trim());
      setSent(msg);
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Something went wrong. Please try again.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="rounded-2xl bg-card p-7 shadow-md">
      <h1 className="font-display text-[22px] font-bold text-fg-strong">Forgot your PIN?</h1>
      <p className="mt-1 text-[14px] leading-[1.4] text-fg-muted">
        Enter your email and we&apos;ll send a fresh 6-digit PIN.
      </p>

      <div className="mt-6 space-y-5">
        <Input
          label="Email"
          type="email"
          leadingIcon="mail"
          placeholder="you@example.com"
          autoComplete="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />

        {sent && (
          <div className="flex items-start gap-[10px] rounded-md bg-success-soft p-[14px]">
            <Icon name="check_circle" size={20} color="var(--success)" />
            <span className="text-[13px] leading-[1.4] text-[#14532d]">{sent}</span>
          </div>
        )}
        {error && <p className="text-[13px] text-danger">{error}</p>}

        {sent ? (
          <Link href="/login">
            <Button size="lg" fullWidth>
              Back to log in
            </Button>
          </Link>
        ) : (
          <Button
            size="lg"
            fullWidth
            loading={loading}
            disabled={!email.includes("@")}
            onClick={submit}
          >
            Send fresh PIN
          </Button>
        )}

        <p className="text-center text-[14px] text-fg-muted">
          <Link href="/login" className="font-semibold text-accent">
            Back to log in
          </Link>
        </p>
      </div>
    </div>
  );
}
