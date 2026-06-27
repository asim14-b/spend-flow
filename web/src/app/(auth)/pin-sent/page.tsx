"use client";

import { Suspense } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Button } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";

function PinSentContent() {
  const params = useSearchParams();
  const email = params.get("email") ?? "your email";

  return (
    <div className="rounded-2xl bg-card p-7 text-center shadow-md">
      <div className="mx-auto flex h-[88px] w-[88px] items-center justify-center rounded-full bg-brand-gradient shadow-brand">
        <Icon name="mark_email_read" size={40} color="#fff" />
      </div>
      <h1 className="mt-7 font-display text-[24px] font-bold text-fg-strong">
        Check your email
      </h1>
      <p className="mt-[10px] text-[15px] leading-[1.45] text-fg-muted">
        We sent a 6-digit PIN to <span className="font-semibold text-fg-body">{email}</span>. Use
        it with your email to log in.
      </p>
      <p className="mt-2 text-[12px] leading-[1.4] text-fg-faint">
        Tip: in dev, the PIN is printed to the backend console.
      </p>
      <div className="mt-7">
        <Link href="/login">
          <Button size="lg" fullWidth>
            Continue to log in
          </Button>
        </Link>
      </div>
    </div>
  );
}

export default function PinSentPage() {
  return (
    <Suspense fallback={null}>
      <PinSentContent />
    </Suspense>
  );
}
