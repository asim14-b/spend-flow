"use client";

import { useState } from "react";
import Link from "next/link";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/context/auth-context";
import { Button } from "@/components/ui/Button";
import { Input } from "@/components/ui/Input";
import { PinInput } from "@/components/ui/PinInput";
import { LogoMark } from "@/components/shell/LogoMark";

export default function LoginPage() {
  const { login } = useAuth();
  const [email, setEmail] = useState("");
  const [pin, setPin] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const ready = pin.length === 6 && email.includes("@");

  async function submit() {
    if (!ready || loading) return;
    setLoading(true);
    setError(null);
    try {
      await login(email.trim(), pin);
      // Auth layout redirects to /dashboard on success.
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Something went wrong. Please try again.");
      setPin("");
      setLoading(false);
    }
  }

  return (
    <div className="overflow-hidden rounded-2xl bg-card shadow-md">
      <div className="bg-brand-gradient px-7 pb-9 pt-8 text-white">
        <div className="flex items-center gap-3">
          <LogoMark size={40} onBrand />
          <span className="font-display text-2xl font-bold">SpendFlow</span>
        </div>
        <h1 className="mt-7 font-display text-[26px] font-bold tracking-[-0.02em]">
          Welcome back
        </h1>
        <p className="mt-1 text-[14px] text-white/85">
          Log in with your email and 6-digit PIN.
        </p>
      </div>

      <div className="space-y-5 px-6 py-7">
        <Input
          label="Email"
          type="email"
          leadingIcon="mail"
          placeholder="you@example.com"
          value={email}
          autoComplete="email"
          onChange={(e) => setEmail(e.target.value)}
        />

        <div>
          <span className="mb-3 block text-[14px] font-semibold text-fg-strong">
            Enter your PIN
          </span>
          <PinInput value={pin} onChange={setPin} error={!!error} />
        </div>

        {error && <p className="text-center text-[13px] text-danger">{error}</p>}

        <Button size="lg" fullWidth loading={loading} disabled={!ready} onClick={submit}>
          Log in
        </Button>

        <div className="flex flex-col items-center gap-2">
          <Link href="/forgot-pin" className="text-[14px] font-semibold text-accent">
            Forgot PIN?
          </Link>
          <p className="text-[14px] text-fg-muted">
            New to SpendFlow?{" "}
            <Link href="/signup" className="font-semibold text-accent">
              Create an account
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
