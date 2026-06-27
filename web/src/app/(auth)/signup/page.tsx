"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { api, ApiError } from "@/lib/api";
import { Button } from "@/components/ui/Button";
import { Input } from "@/components/ui/Input";
import { LogoMark } from "@/components/shell/LogoMark";

export default function SignupPage() {
  const router = useRouter();
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [mobile, setMobile] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const ready = fullName.trim().length > 0 && email.includes("@");

  async function submit() {
    if (!ready || loading) return;
    setLoading(true);
    setError(null);
    try {
      const message = await api.signup({
        fullName: fullName.trim(),
        email: email.trim(),
        mobile: mobile.trim() || undefined,
      });
      const params = new URLSearchParams({ email: email.trim(), message });
      router.replace(`/pin-sent?${params.toString()}`);
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "Something went wrong. Please try again.");
      setLoading(false);
    }
  }

  return (
    <div className="rounded-2xl bg-card p-7 shadow-md">
      <div className="mb-6 flex items-center gap-3">
        <LogoMark size={36} />
        <span className="font-display text-[20px] font-bold text-fg-strong">SpendFlow</span>
      </div>

      <h1 className="font-display text-[22px] font-bold text-fg-strong">Create your account</h1>
      <p className="mt-1 text-[14px] leading-[1.4] text-fg-muted">
        Tell us a little about you. We&apos;ll email a 6-digit PIN to log in with.
      </p>

      <div className="mt-6 space-y-[18px]">
        <Input
          label="Full name"
          leadingIcon="person"
          placeholder="Asim Raza"
          autoComplete="name"
          value={fullName}
          onChange={(e) => setFullName(e.target.value)}
        />
        <Input
          label="Email"
          type="email"
          leadingIcon="mail"
          placeholder="you@example.com"
          autoComplete="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        <Input
          label="Mobile (optional)"
          leadingIcon="phone_iphone"
          placeholder="+92 300 1234567"
          autoComplete="tel"
          helper="We capture this for later — PINs are emailed in v1."
          value={mobile}
          onChange={(e) => setMobile(e.target.value)}
        />

        {error && <p className="text-[13px] text-danger">{error}</p>}

        <Button size="lg" fullWidth loading={loading} disabled={!ready} onClick={submit}>
          Create account
        </Button>

        <p className="text-center text-[14px] text-fg-muted">
          Already have an account?{" "}
          <Link href="/login" className="font-semibold text-accent">
            Log in
          </Link>
        </p>
      </div>
    </div>
  );
}
