"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/context/auth-context";

export default function AuthLayout({ children }: { children: React.ReactNode }) {
  const { status } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (status === "authenticated") router.replace("/dashboard");
  }, [status, router]);

  return (
    <div className="flex min-h-screen flex-col items-center justify-center bg-app px-4 py-8 md:py-12">
      <div className="w-full max-w-[440px]">{children}</div>
    </div>
  );
}
